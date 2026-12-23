import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/budget_config.dart';
import '../models/mcp_event.dart';
import '../models/plan_schedule.dart';
import '../models/wish_item.dart';

/// Callbacks bridging the built-in MCP server to the live Wishy app store.
class McpBridge {
  const McpBridge({
    required this.getWishes,
    required this.getBudget,
    required this.getSchedule,
    required this.addWish,
    required this.updateWish,
    required this.deleteWish,
    required this.updateBudget,
    required this.onLog,
  });

  final List<WishItem> Function() getWishes;
  final BudgetConfig Function() getBudget;
  final PlanSchedule Function() getSchedule;
  final WishItem Function({
    required String title,
    required String description,
    required double price,
    required WishPriority priority,
    required WishCategory category,
    String? addedByAgent,
  }) addWish;
  final WishItem? Function({
    required String id,
    String? title,
    String? description,
    double? price,
    WishPriority? priority,
    WishCategory? category,
    bool? isAcquired,
  }) updateWish;
  final bool Function(String id) deleteWish;
  final BudgetConfig Function({
    double? amountPerPeriod,
    BudgetCadence? cadence,
    int? customPeriodDays,
    String? unitLabel,
    PlanningStrategy? strategy,
  }) updateBudget;
  final void Function(McpLogEntry entry) onLog;
}

/// Built-in local Model Context Protocol (MCP) server inside Wishy.
///
/// Supports:
/// - Streamable HTTP MCP endpoint: `POST /mcp` (JSON-RPC 2.0)
/// - Classic SSE MCP transport: `GET /sse` + `POST /messages?sessionId=<id>`
/// - Discovery & health endpoint: `GET /` and `GET /health`
class WishyMcpServer {
  WishyMcpServer(this.bridge);

  final McpBridge bridge;
  HttpServer? _server;
  String? _authToken;
  final Map<String, HttpResponse> _sseSessions = {};
  int _sessionCounter = 0;

  bool get isRunning => _server != null;
  int get port => _server?.port ?? 0;

  Future<({int port, String displayIp})> start({
    int port = 8765,
    bool bindAnyAddress = true,
    String? authToken,
  }) async {
    await stop();
    _authToken = (authToken != null && authToken.trim().isNotEmpty)
        ? authToken.trim()
        : null;

    final address =
        bindAnyAddress ? InternetAddress.anyIPv4 : InternetAddress.loopbackIPv4;
    _server = await HttpServer.bind(address, port, shared: true);
    _server!.listen(_handleRequest);

    final ip = bindAnyAddress ? await _detectLanIp() : '127.0.0.1';
    bridge.onLog(
      McpLogEntry(
        timestamp: DateTime.now(),
        method: 'server.start',
        summary: 'MCP listening on http://$ip:${_server!.port}/mcp',
      ),
    );
    return (port: _server!.port, displayIp: ip);
  }

  Future<void> stop() async {
    for (final res in _sseSessions.values) {
      try {
        await res.close();
      } catch (_) {}
    }
    _sseSessions.clear();
    if (_server != null) {
      await _server!.close(force: true);
      _server = null;
      bridge.onLog(
        McpLogEntry(
          timestamp: DateTime.now(),
          method: 'server.stop',
          summary: 'MCP server stopped',
        ),
      );
    }
  }

  Future<String> _detectLanIp() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (!addr.isLoopback && !addr.isLinkLocal) {
            return addr.address;
          }
        }
      }
    } catch (_) {}
    return '127.0.0.1';
  }

  Future<void> _handleRequest(HttpRequest request) async {
    _addCorsHeaders(request.response);

    if (request.method == 'OPTIONS') {
      request.response.statusCode = HttpStatus.noContent;
      await request.response.close();
      return;
    }

    final path = request.uri.path;

    // Health / discovery endpoint (no auth required so agents/users can verify reachability)
    if (request.method == 'GET' && (path == '/' || path == '/health')) {
      _sendJson(request.response, HttpStatus.ok, {
        'name': 'wishy-mcp',
        'version': '1.0.0',
        'protocol': 'MCP JSON-RPC 2.0 (Streamable HTTP & SSE)',
        'endpoints': {
          'streamableHttp': '/mcp',
          'sse': '/sse',
          'messages': '/messages',
        },
        'authRequired': _authToken != null,
        'tools': _toolDefinitions().map((t) => t['name']).toList(),
      });
      return;
    }

    // Check optional bearer token
    if (_authToken != null) {
      final authHeader = request.headers.value(HttpHeaders.authorizationHeader);
      final queryToken = request.uri.queryParameters['token'];
      final ok =
          authHeader == 'Bearer $_authToken' || queryToken == _authToken;
      if (!ok) {
        bridge.onLog(
          McpLogEntry(
            timestamp: DateTime.now(),
            method: 'auth.denied',
            summary: 'Unauthorized request to $path',
            isError: true,
          ),
        );
        _sendJson(request.response, HttpStatus.unauthorized, {
          'error': 'Missing or invalid Bearer token',
        });
        return;
      }
    }

    // Legacy MCP SSE endpoint
    if (request.method == 'GET' && path == '/sse') {
      final sessionId = 's_${++_sessionCounter}_${DateTime.now().millisecondsSinceEpoch}';
      final res = request.response;
      res.statusCode = HttpStatus.ok;
      res.headers.set(HttpHeaders.contentTypeHeader, 'text/event-stream');
      res.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
      res.headers.set(HttpHeaders.connectionHeader, 'keep-alive');
      res.bufferOutput = false;
      _sseSessions[sessionId] = res;

      res.write('event: endpoint\n');
      res.write('data: /messages?sessionId=$sessionId\n\n');
      await res.flush();

      bridge.onLog(
        McpLogEntry(
          timestamp: DateTime.now(),
          method: 'sse.connect',
          summary: 'SSE client connected ($sessionId)',
        ),
      );

      res.done.whenComplete(() => _sseSessions.remove(sessionId));
      return;
    }

    // Streamable HTTP (`POST /mcp`) or SSE message post (`POST /messages`)
    if (request.method == 'POST' && (path == '/mcp' || path == '/messages')) {
      try {
        final body = await utf8.decoder.bind(request).join();
        final decoded = jsonDecode(body);

        if (decoded is! Map) {
          _sendJson(request.response, HttpStatus.badRequest, {
            'jsonrpc': '2.0',
            'id': null,
            'error': {'code': -32600, 'message': 'Invalid Request'},
          });
          return;
        }

        final payload = Map<String, dynamic>.from(decoded);
        final responseMap = _handleJsonRpc(payload);

        // If this was a notification (no id), acknowledge with 202 Accepted
        if (responseMap == null) {
          request.response.statusCode = HttpStatus.accepted;
          await request.response.close();
          return;
        }

        if (path == '/messages') {
          final sessionId = request.uri.queryParameters['sessionId'];
          final sse = sessionId != null ? _sseSessions[sessionId] : null;
          if (sse != null) {
            sse.write('event: message\n');
            sse.write('data: ${jsonEncode(responseMap)}\n\n');
            await sse.flush();
            request.response.statusCode = HttpStatus.accepted;
            await request.response.close();
            return;
          }
        }

        _sendJson(request.response, HttpStatus.ok, responseMap);
      } catch (e) {
        bridge.onLog(
          McpLogEntry(
            timestamp: DateTime.now(),
            method: 'rpc.error',
            summary: 'Failed to process MCP message: $e',
            isError: true,
          ),
        );
        _sendJson(request.response, HttpStatus.badRequest, {
          'jsonrpc': '2.0',
          'id': null,
          'error': {'code': -32700, 'message': 'Parse error: $e'},
        });
      }
      return;
    }

    _sendJson(request.response, HttpStatus.notFound, {
      'error': 'Unknown route: $path. Use POST /mcp or GET /sse.',
    });
  }

  Map<String, dynamic>? _handleJsonRpc(Map<String, dynamic> req) {
    final id = req['id'];
    final method = req['method'] as String? ?? '';
    final params = req['params'] is Map
        ? Map<String, dynamic>.from(req['params'] as Map)
        : <String, dynamic>{};

    // Notifications do not receive a JSON-RPC response body
    if (method.startsWith('notifications/') || (id == null && method == 'initialized')) {
      bridge.onLog(
        McpLogEntry(
          timestamp: DateTime.now(),
          method: method,
          summary: 'Agent handshake completed',
        ),
      );
      return null;
    }

    switch (method) {
      case 'initialize':
        final clientInfo = params['clientInfo'] is Map
            ? Map<String, dynamic>.from(params['clientInfo'] as Map)
            : const <String, dynamic>{};
        final clientName = clientInfo['name']?.toString() ?? 'AI Agent';
        bridge.onLog(
          McpLogEntry(
            timestamp: DateTime.now(),
            method: 'initialize',
            agentName: clientName,
            summary: '$clientName connected to Wishy MCP',
          ),
        );
        return _ok(id, {
          'protocolVersion': '2024-11-05',
          'capabilities': {
            'tools': {'listChanged': false},
            'resources': {'subscribe': false, 'listChanged': false},
          },
          'serverInfo': {
            'name': 'wishy-mcp',
            'version': '1.0.0',
          },
        });

      case 'ping':
        return _ok(id, const <String, dynamic>{});

      case 'tools/list':
        bridge.onLog(
          McpLogEntry(
            timestamp: DateTime.now(),
            method: 'tools/list',
            summary: 'Returned 6 Wishy tools',
          ),
        );
        return _ok(id, {'tools': _toolDefinitions()});

      case 'tools/call':
        final toolName = params['name'] as String? ?? '';
        final args = params['arguments'] is Map
            ? Map<String, dynamic>.from(params['arguments'] as Map)
            : <String, dynamic>{};
        return _executeTool(id, toolName, args);

      case 'resources/list':
        return _ok(id, {
          'resources': [
            {
              'uri': 'wishy://wishlist',
              'name': 'Wishy Wishlist',
              'description': 'All current wishlist items with priorities and prices',
              'mimeType': 'application/json',
            },
            {
              'uri': 'wishy://plan',
              'name': 'Wishy Budget Plan',
              'description': 'Period-by-period budget schedule and explanations',
              'mimeType': 'application/json',
            },
          ],
        });

      case 'resources/read':
        final uri = params['uri'] as String? ?? '';
        if (uri == 'wishy://wishlist') {
          final data = bridge.getWishes().map((w) => w.toJson()).toList();
          return _ok(id, {
            'contents': [
              {
                'uri': uri,
                'mimeType': 'application/json',
                'text': const JsonEncoder.withIndent('  ').convert(data),
              },
            ],
          });
        }
        if (uri == 'wishy://plan') {
          final schedule = bridge.getSchedule().toJson();
          return _ok(id, {
            'contents': [
              {
                'uri': uri,
                'mimeType': 'application/json',
                'text': const JsonEncoder.withIndent('  ').convert(schedule),
              },
            ],
          });
        }
        return _err(id, -32602, 'Unknown resource URI: $uri');

      default:
        return _err(id, -32601, 'Method not found: $method');
    }
  }

  Map<String, dynamic> _executeTool(
    dynamic id,
    String name,
    Map<String, dynamic> args,
  ) {
    try {
      switch (name) {
        case 'add_wish':
          final title = (args['title'] as String? ?? '').trim();
          if (title.isEmpty) {
            return _toolError(id, 'Missing required argument: title');
          }
          final price = (args['price'] as num?)?.toDouble();
          if (price == null || price < 0) {
            return _toolError(id, 'Argument "price" must be a non-negative number');
          }
          final description = (args['description'] as String? ?? '').trim();
          final priority = WishPriority.fromString(args['priority']?.toString());
          final category = WishCategory.fromString(args['category']?.toString());
          final agent = (args['agent_name'] as String?)?.trim().isNotEmpty == true
              ? (args['agent_name'] as String).trim()
              : 'MCP Agent';

          final created = bridge.addWish(
            title: title,
            description: description,
            price: price,
            priority: priority,
            category: category,
            addedByAgent: agent,
          );
          final schedule = bridge.getSchedule();
          final slot = schedule.scheduleForWish(created.id);

          bridge.onLog(
            McpLogEntry(
              timestamp: DateTime.now(),
              method: 'tools/call:add_wish',
              agentName: agent,
              summary: 'Added "${created.title}" (${created.price} ${bridge.getBudget().unitLabel})',
            ),
          );

          return _toolResult(id, {
            'status': 'added',
            'wish': created.toJson(),
            'scheduled': slot?.toJson(),
          });

        case 'list_wishes':
          final includeAcquired = args['include_acquired'] as bool? ?? false;
          final priorityFilter = args['priority']?.toString();
          var items = bridge.getWishes();
          if (!includeAcquired) {
            items = items.where((w) => !w.isAcquired).toList();
          }
          if (priorityFilter != null && priorityFilter.isNotEmpty) {
            final target = WishPriority.fromString(priorityFilter);
            items = items.where((w) => w.priority == target).toList();
          }
          bridge.onLog(
            McpLogEntry(
              timestamp: DateTime.now(),
              method: 'tools/call:list_wishes',
              summary: 'Listed ${items.length} wishes',
            ),
          );
          return _toolResult(id, {
            'count': items.length,
            'unitLabel': bridge.getBudget().unitLabel,
            'wishes': items.map((w) => w.toJson()).toList(),
          });

        case 'update_wish':
          final wishId = (args['id'] as String? ?? '').trim();
          if (wishId.isEmpty) {
            return _toolError(id, 'Missing required argument: id');
          }
          final updated = bridge.updateWish(
            id: wishId,
            title: args['title'] as String?,
            description: args['description'] as String?,
            price: (args['price'] as num?)?.toDouble(),
            priority: args['priority'] != null
                ? WishPriority.fromString(args['priority'].toString())
                : null,
            category: args['category'] != null
                ? WishCategory.fromString(args['category'].toString())
                : null,
            isAcquired: args['is_acquired'] as bool?,
          );
          if (updated == null) {
            return _toolError(id, 'Wish not found with id: $wishId');
          }
          bridge.onLog(
            McpLogEntry(
              timestamp: DateTime.now(),
              method: 'tools/call:update_wish',
              summary: 'Updated "${updated.title}"',
            ),
          );
          return _toolResult(id, {'status': 'updated', 'wish': updated.toJson()});

        case 'delete_wish':
          final wishId = (args['id'] as String? ?? '').trim();
          if (wishId.isEmpty) {
            return _toolError(id, 'Missing required argument: id');
          }
          final deleted = bridge.deleteWish(wishId);
          if (!deleted) {
            return _toolError(id, 'Wish not found with id: $wishId');
          }
          bridge.onLog(
            McpLogEntry(
              timestamp: DateTime.now(),
              method: 'tools/call:delete_wish',
              summary: 'Deleted wish $wishId',
            ),
          );
          return _toolResult(id, {'status': 'deleted', 'id': wishId});

        case 'get_budget_plan':
          final budget = bridge.getBudget();
          final schedule = bridge.getSchedule();
          bridge.onLog(
            McpLogEntry(
              timestamp: DateTime.now(),
              method: 'tools/call:get_budget_plan',
              summary: 'Read ${schedule.totalPeriodsRequired}-period budget plan',
            ),
          );
          return _toolResult(id, {
            'budget': budget.toJson(),
            'plan': schedule.toJson(),
          });

        case 'update_budget':
          final updated = bridge.updateBudget(
            amountPerPeriod: (args['amount_per_period'] as num?)?.toDouble(),
            cadence: args['cadence'] != null
                ? BudgetCadence.fromString(args['cadence'].toString())
                : null,
            customPeriodDays: (args['custom_period_days'] as num?)?.toInt(),
            unitLabel: args['unit_label'] as String?,
            strategy: args['strategy'] != null
                ? PlanningStrategy.fromString(args['strategy'].toString())
                : null,
          );
          bridge.onLog(
            McpLogEntry(
              timestamp: DateTime.now(),
              method: 'tools/call:update_budget',
              summary: 'Budget set to ${updated.amountPerPeriod} ${updated.unitLabel}/${updated.cadenceShortUnit}',
            ),
          );
          return _toolResult(id, {
            'status': 'updated',
            'budget': updated.toJson(),
            'plan': bridge.getSchedule().toJson(),
          });

        default:
          return _err(id, -32602, 'Unknown tool: $name');
      }
    } catch (e) {
      return _toolError(id, 'Tool execution failed: $e');
    }
  }

  List<Map<String, dynamic>> _toolDefinitions() => [
        {
          'name': 'add_wish',
          'description':
              'Add a new item to the user\'s Wishy wishlist with description, numeric price (in Wishy coins/user unit), priority, and category.',
          'inputSchema': {
            'type': 'object',
            'required': ['title', 'price'],
            'properties': {
              'title': {'type': 'string', 'description': 'Short item name'},
              'description': {'type': 'string', 'description': 'Details, notes, or link'},
              'price': {'type': 'number', 'description': 'Numeric cost in the user\'s personal unit'},
              'priority': {
                'type': 'string',
                'enum': ['high', 'medium', 'low'],
                'description': 'Priority level (defaults to medium)',
              },
              'category': {
                'type': 'string',
                'enum': ['audio', 'home', 'outdoors', 'travel', 'creative', 'smallJoys', 'tech', 'general'],
              },
              'agent_name': {'type': 'string', 'description': 'Optional name of the calling AI agent'},
            },
          },
        },
        {
          'name': 'list_wishes',
          'description': 'List items currently in the user\'s wishlist.',
          'inputSchema': {
            'type': 'object',
            'properties': {
              'include_acquired': {'type': 'boolean'},
              'priority': {'type': 'string', 'enum': ['high', 'medium', 'low']},
            },
          },
        },
        {
          'name': 'update_wish',
          'description': 'Modify an existing wishlist item\'s details, price, priority, category, or acquired status.',
          'inputSchema': {
            'type': 'object',
            'required': ['id'],
            'properties': {
              'id': {'type': 'string'},
              'title': {'type': 'string'},
              'description': {'type': 'string'},
              'price': {'type': 'number'},
              'priority': {'type': 'string', 'enum': ['high', 'medium', 'low']},
              'category': {'type': 'string'},
              'is_acquired': {'type': 'boolean'},
            },
          },
        },
        {
          'name': 'delete_wish',
          'description': 'Delete a wishlist item by its id.',
          'inputSchema': {
            'type': 'object',
            'required': ['id'],
            'properties': {
              'id': {'type': 'string'},
            },
          },
        },
        {
          'name': 'get_budget_plan',
          'description':
              'Return the user\'s budget configuration and the computed period-by-period calendar showing when each wish can be acquired and why.',
          'inputSchema': {
            'type': 'object',
            'properties': {},
          },
        },
        {
          'name': 'update_budget',
          'description':
              'Update the budget amount per period, cadence (daily/weekly/monthly/yearly/custom), custom days, unit label, or planning strategy.',
          'inputSchema': {
            'type': 'object',
            'properties': {
              'amount_per_period': {'type': 'number'},
              'cadence': {'type': 'string', 'enum': ['daily', 'weekly', 'monthly', 'yearly', 'custom']},
              'custom_period_days': {'type': 'integer'},
              'unit_label': {'type': 'string'},
              'strategy': {'type': 'string', 'enum': ['balancedPack', 'priorityFirst', 'quickWins']},
            },
          },
        },
      ];

  Map<String, dynamic> _ok(dynamic id, Map<String, dynamic> result) => {
        'jsonrpc': '2.0',
        'id': id,
        'result': result,
      };

  Map<String, dynamic> _err(dynamic id, int code, String message) => {
        'jsonrpc': '2.0',
        'id': id,
        'error': {'code': code, 'message': message},
      };

  Map<String, dynamic> _toolResult(dynamic id, Map<String, dynamic> payload) =>
      _ok(id, {
        'content': [
          {
            'type': 'text',
            'text': const JsonEncoder.withIndent('  ').convert(payload),
          },
        ],
        'isError': false,
      });

  Map<String, dynamic> _toolError(dynamic id, String message) => _ok(id, {
        'content': [
          {'type': 'text', 'text': message},
        ],
        'isError': true,
      });

  void _addCorsHeaders(HttpResponse response) {
    response.headers.set('Access-Control-Allow-Origin', '*');
    response.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    response.headers.set('Access-Control-Allow-Headers', 'Content-Type, Authorization, Accept');
  }

  void _sendJson(HttpResponse response, int statusCode, Map<String, dynamic> body) {
    response.statusCode = statusCode;
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(body));
    response.close();
  }
}
