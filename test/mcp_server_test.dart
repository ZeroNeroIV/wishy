import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wishy/models/budget_config.dart';
import 'package:wishy/models/wish_item.dart';
import 'package:wishy/services/wish_planner_service.dart';
import 'package:wishy/services/wishy_mcp_server.dart';

void main() {
  late WishyMcpServer server;
  late List<WishItem> store;
  late BudgetConfig budget;
  late int port;
  const planner = WishPlannerService();

  setUp(() async {
    store = [];
    budget = const BudgetConfig(amountPerPeriod: 50, cadence: BudgetCadence.monthly);
    server = WishyMcpServer(
      McpBridge(
        getWishes: () => List.unmodifiable(store),
        getBudget: () => budget,
        getSchedule: () => planner.buildSchedule(wishes: store, config: budget),
        addWish: ({
          required title,
          required description,
          required price,
          required priority,
          required category,
          addedByAgent,
        }) {
          final item = WishItem(
            id: 'w_${store.length + 1}',
            title: title,
            description: description,
            price: price,
            priority: priority,
            category: category,
            createdAt: DateTime(2026, 7, 1),
            addedByAgent: addedByAgent,
          );
          store.add(item);
          return item;
        },
        updateWish: ({
          required id,
          title,
          description,
          price,
          priority,
          category,
          isAcquired,
        }) {
          final idx = store.indexWhere((w) => w.id == id);
          if (idx == -1) return null;
          store[idx] = store[idx].copyWith(
            title: title,
            description: description,
            price: price,
            priority: priority,
            category: category,
            isAcquired: isAcquired,
          );
          return store[idx];
        },
        deleteWish: (id) {
          final before = store.length;
          store.removeWhere((w) => w.id == id);
          return store.length < before;
        },
        updateBudget: ({
          amountPerPeriod,
          cadence,
          customPeriodDays,
          unitLabel,
          strategy,
        }) {
          budget = budget.copyWith(
            amountPerPeriod: amountPerPeriod,
            cadence: cadence,
            customPeriodDays: customPeriodDays,
            unitLabel: unitLabel,
            strategy: strategy,
          );
          return budget;
        },
        onLog: (_) {},
      ),
    );
    final bound = await server.start(port: 0, bindAnyAddress: false);
    port = bound.port;
  });

  tearDown(() async {
    await server.stop();
  });

  Future<Map<String, dynamic>> postRpc(Map<String, dynamic> body) async {
    final client = HttpClient();
    try {
      final req = await client.postUrl(Uri.parse('http://127.0.0.1:$port/mcp'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(body));
      final res = await req.close();
      expect(res.statusCode, HttpStatus.ok);
      final raw = await utf8.decoder.bind(res).join();
      return jsonDecode(raw) as Map<String, dynamic>;
    } finally {
      client.close(force: true);
    }
  }

  test('handles MCP initialize, tools/list, add_wish, and get_budget_plan', () async {
    final initRes = await postRpc({
      'jsonrpc': '2.0',
      'id': 1,
      'method': 'initialize',
      'params': {
        'protocolVersion': '2024-11-05',
        'clientInfo': {'name': 'Antigravity', 'version': '1.0'},
      },
    });
    expect(initRes['result']['serverInfo']['name'], 'wishy-mcp');

    final toolsRes = await postRpc({
      'jsonrpc': '2.0',
      'id': 2,
      'method': 'tools/list',
    });
    final tools = (toolsRes['result']['tools'] as List)
        .map((t) => (t as Map)['name'])
        .toList();
    expect(tools, containsAll(['add_wish', 'list_wishes', 'get_budget_plan', 'update_budget']));

    final addRes = await postRpc({
      'jsonrpc': '2.0',
      'id': 3,
      'method': 'tools/call',
      'params': {
        'name': 'add_wish',
        'arguments': {
          'title': 'Mechanical keyboard',
          'description': 'Tactile wireless 75% board',
          'price': 40,
          'priority': 'high',
          'category': 'tech',
          'agent_name': 'Codex',
        },
      },
    });
    expect(addRes['result']['isError'], isFalse);
    expect(store.length, 1);
    expect(store.first.title, 'Mechanical keyboard');
    expect(store.first.addedByAgent, 'Codex');

    final planRes = await postRpc({
      'jsonrpc': '2.0',
      'id': 4,
      'method': 'tools/call',
      'params': {
        'name': 'get_budget_plan',
        'arguments': <String, dynamic>{},
      },
    });
    final text = planRes['result']['content'][0]['text'] as String;
    final parsed = jsonDecode(text) as Map<String, dynamic>;
    expect(parsed['plan']['totalPeriodsRequired'], 1);
  });
}
