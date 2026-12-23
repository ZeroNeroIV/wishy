import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

import '../models/budget_config.dart';
import '../models/mcp_event.dart';
import '../models/plan_schedule.dart';
import '../models/wish_item.dart';
import 'wish_planner_service.dart';
import 'wishy_mcp_server.dart';
import 'wishy_storage.dart';

class WishyController extends ChangeNotifier {
  WishyController({
    WishPlannerService planner = const WishPlannerService(),
    WishyStorage? storage,
    bool enableMcpAutoStart = true,
  })  : _planner = planner,
        _storage = storage ?? WishyStorage(),
        _enableMcpAutoStart = enableMcpAutoStart {
    _mcpServer = WishyMcpServer(
      McpBridge(
        getWishes: () => List.unmodifiable(_wishes),
        getBudget: () => _budget,
        getSchedule: () => schedule,
        addWish: ({
          required title,
          required description,
          required price,
          required priority,
          required category,
          addedByAgent,
        }) =>
            addWish(
              title: title,
              description: description,
              price: price,
              priority: priority,
              category: category,
              addedByAgent: addedByAgent,
            ),
        updateWish: ({
          required id,
          title,
          description,
          price,
          priority,
          category,
          isAcquired,
        }) =>
            updateWish(
              id: id,
              title: title,
              description: description,
              price: price,
              priority: priority,
              category: category,
              isAcquired: isAcquired,
            ),
        deleteWish: deleteWish,
        updateBudget: ({
          amountPerPeriod,
          cadence,
          customPeriodDays,
          unitLabel,
          strategy,
        }) =>
            updateBudget(
              amountPerPeriod: amountPerPeriod,
              cadence: cadence,
              customPeriodDays: customPeriodDays,
              unitLabel: unitLabel,
              strategy: strategy,
            ),
        onLog: _appendMcpLog,
      ),
    );
  }

  final WishPlannerService _planner;
  final WishyStorage _storage;
  final bool _enableMcpAutoStart;
  late final WishyMcpServer _mcpServer;

  List<WishItem> _wishes = [];
  BudgetConfig _budget = const BudgetConfig();
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;
  WishSortMode _sortMode = WishSortMode.priority;
  String _searchQuery = '';
  bool _showAcquired = false;
  McpServerStatus _mcpStatus = const McpServerStatus();
  final List<McpLogEntry> _mcpLogs = [];
  bool _isInitialized = false;
  PlanSchedule? _cachedSchedule;
  bool? _cachedScheduleArabic;
  int _idCounter = 0;

  bool get isInitialized => _isInitialized;
  List<WishItem> get allWishes => List.unmodifiable(_wishes);
  List<WishItem> get activeWishes =>
      _wishes.where((w) => !w.isAcquired).toList(growable: false);
  List<WishItem> get acquiredWishes =>
      _wishes.where((w) => w.isAcquired).toList(growable: false);
  BudgetConfig get budget => _budget;
  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;
  WishSortMode get sortMode => _sortMode;
  String get searchQuery => _searchQuery;
  bool get showAcquired => _showAcquired;
  McpServerStatus get mcpStatus => _mcpStatus;
  List<McpLogEntry> get mcpLogs => List.unmodifiable(_mcpLogs);

  PlanSchedule get schedule => scheduleForLocale(
        isArabic: _locale?.languageCode == 'ar',
      );

  PlanSchedule scheduleForLocale({required bool isArabic}) {
    if (_cachedSchedule != null && _cachedScheduleArabic == isArabic) {
      return _cachedSchedule!;
    }
    _cachedScheduleArabic = isArabic;
    return _cachedSchedule = _planner.buildSchedule(
      wishes: _wishes,
      config: _budget,
      isArabic: isArabic,
    );
  }

  List<WishItem> get filteredAndSortedWishes {
    Iterable<WishItem> list = _showAcquired ? _wishes : activeWishes;

    if (_sortMode == WishSortMode.mcpAdded) {
      list = list.where((w) => w.isFromMcp);
    }

    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where(
        (w) =>
            w.title.toLowerCase().contains(q) ||
            w.description.toLowerCase().contains(q) ||
            w.category.label.toLowerCase().contains(q),
      );
    }

    final result = list.toList();
    result.sort((a, b) {
      // Keep acquired items below active items when both are shown
      if (a.isAcquired != b.isAcquired) {
        return a.isAcquired ? 1 : -1;
      }
      switch (_sortMode) {
        case WishSortMode.priority:
          final p = b.priority.weight.compareTo(a.priority.weight);
          if (p != 0) return p;
          return a.price.compareTo(b.price);
        case WishSortMode.easiest:
          final costCmp = a.price.compareTo(b.price);
          if (costCmp != 0) return costCmp;
          return b.priority.weight.compareTo(a.priority.weight);
        case WishSortMode.priceLow:
          return a.price.compareTo(b.price);
        case WishSortMode.priceHigh:
          return b.price.compareTo(a.price);
        case WishSortMode.mcpAdded:
          return b.createdAt.compareTo(a.createdAt);
      }
    });
    return result;
  }

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      final persisted = await _storage.load();
      if (persisted != null) {
        _wishes = persisted.wishes;
        _budget = persisted.budget;
        _themeMode = _parseThemeMode(persisted.themeModeName);
        _locale = (persisted.localeCode != null &&
                persisted.localeCode!.isNotEmpty)
            ? Locale(persisted.localeCode!)
            : null;
        _mcpStatus = _mcpStatus.copyWith(
          port: persisted.mcpPort,
          authToken: persisted.mcpAuthToken,
        );
        if (_enableMcpAutoStart && persisted.mcpAutoStart) {
          unawaited(startMcpServer(port: persisted.mcpPort));
        }
      } else {
        _wishes = _defaultSeedWishes();
        _budget = const BudgetConfig();
        await _persist();
        if (_enableMcpAutoStart) {
          unawaited(startMcpServer(port: _mcpStatus.port));
        }
      }
    } catch (_) {
      _wishes = _defaultSeedWishes();
    }
    _cachedSchedule = null;
    _isInitialized = true;
    notifyListeners();
  }

  /// Seed clean, relatable starter wishes matching the Wishy design preview.
  List<WishItem> _defaultSeedWishes() {
    final now = DateTime.now();
    return [
      WishItem(
        id: 'w_headphones',
        title: 'Studio headphones',
        description: 'Warm wireless over-ear headphones for focused work and music.',
        price: 25,
        priority: WishPriority.high,
        category: WishCategory.audio,
        createdAt: now.subtract(const Duration(days: 3)),
        addedByAgent: 'Antigravity',
      ),
      WishItem(
        id: 'w_plant',
        title: 'Plant corner',
        description: 'Monstera & ceramic pot to brighten up the desk corner.',
        price: 10,
        priority: WishPriority.medium,
        category: WishCategory.home,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      WishItem(
        id: 'w_coffee',
        title: 'Espresso ritual',
        description: 'Artisan roast beans & ceramic cup for morning energy.',
        price: 5,
        priority: WishPriority.low,
        category: WishCategory.smallJoys,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      WishItem(
        id: 'w_bike',
        title: 'Weekend bike',
        description: 'Lightweight city cruiser for sunny weekend rides.',
        price: 75,
        priority: WishPriority.medium,
        category: WishCategory.outdoors,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      WishItem(
        id: 'w_adventure',
        title: 'Big adventure',
        description: 'Weekend getaway fund — flexible multi-period wish.',
        price: 100,
        priority: WishPriority.low,
        category: WishCategory.travel,
        createdAt: now,
      ),
    ];
  }

  WishItem addWish({
    required String title,
    required String description,
    required double price,
    required WishPriority priority,
    required WishCategory category,
    String? addedByAgent,
  }) {
    final item = WishItem(
      id: 'w_${DateTime.now().microsecondsSinceEpoch}_${++_idCounter}',
      title: title.trim(),
      description: description.trim(),
      price: price < 0 ? 0 : price,
      priority: priority,
      category: category,
      createdAt: DateTime.now(),
      addedByAgent: addedByAgent,
    );
    _wishes = [item, ..._wishes];
    _invalidateAndSave();
    return item;
  }

  WishItem? updateWish({
    required String id,
    String? title,
    String? description,
    double? price,
    WishPriority? priority,
    WishCategory? category,
    bool? isAcquired,
  }) {
    final idx = _wishes.indexWhere((w) => w.id == id);
    if (idx == -1) return null;
    final current = _wishes[idx];
    final nextAcquired = isAcquired ?? current.isAcquired;
    final updated = current.copyWith(
      title: title?.trim(),
      description: description?.trim(),
      price: price != null ? (price < 0 ? 0 : price) : null,
      priority: priority,
      category: category,
      isAcquired: nextAcquired,
      acquiredAt: nextAcquired && !current.isAcquired ? DateTime.now() : null,
      clearAcquiredAt: !nextAcquired,
    );
    final nextList = List<WishItem>.from(_wishes);
    nextList[idx] = updated;
    _wishes = nextList;
    _invalidateAndSave();
    return updated;
  }

  bool deleteWish(String id) {
    final before = _wishes.length;
    _wishes = _wishes.where((w) => w.id != id).toList();
    if (_wishes.length == before) return false;
    _invalidateAndSave();
    return true;
  }

  void toggleAcquired(String id) {
    final item = _wishes.where((w) => w.id == id).firstOrNull;
    if (item == null) return;
    updateWish(id: id, isAcquired: !item.isAcquired);
  }

  void cyclePriority(String id) {
    final item = _wishes.where((w) => w.id == id).firstOrNull;
    if (item == null) return;
    final next = switch (item.priority) {
      WishPriority.high => WishPriority.medium,
      WishPriority.medium => WishPriority.low,
      WishPriority.low => WishPriority.high,
    };
    updateWish(id: id, priority: next);
  }

  BudgetConfig updateBudget({
    double? amountPerPeriod,
    BudgetCadence? cadence,
    int? customPeriodDays,
    String? unitLabel,
    PlanningStrategy? strategy,
    String? userName,
  }) {
    _budget = _budget.copyWith(
      amountPerPeriod: amountPerPeriod != null && amountPerPeriod > 0
          ? amountPerPeriod
          : null,
      cadence: cadence,
      customPeriodDays: customPeriodDays != null && customPeriodDays > 0
          ? customPeriodDays
          : null,
      unitLabel: unitLabel != null && unitLabel.trim().isNotEmpty
          ? unitLabel.trim()
          : null,
      strategy: strategy,
      userName: userName != null && userName.trim().isNotEmpty
          ? userName.trim()
          : null,
    );
    _invalidateAndSave();
    return _budget;
  }

  void setSortMode(WishSortMode mode) {
    if (_sortMode == mode) return;
    _sortMode = mode;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setShowAcquired(bool value) {
    if (_showAcquired == value) return;
    _showAcquired = value;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    unawaited(_persist());
  }

  void setLocale(Locale? locale) {
    if (_locale?.languageCode == locale?.languageCode) return;
    _locale = locale;
    _cachedSchedule = null;
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> startMcpServer({int? port}) async {
    final targetPort = port ?? _mcpStatus.port;
    try {
      final bound = await _mcpServer.start(
        port: targetPort,
        bindAnyAddress: true,
        authToken: _mcpStatus.authToken,
      );
      _mcpStatus = _mcpStatus.copyWith(
        isRunning: true,
        port: bound.port,
        displayIp: bound.displayIp,
        clearError: true,
      );
    } catch (e) {
      _mcpStatus = _mcpStatus.copyWith(
        isRunning: false,
        errorMessage: 'Could not bind port $targetPort: $e',
      );
    }
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> stopMcpServer() async {
    await _mcpServer.stop();
    _mcpStatus = _mcpStatus.copyWith(isRunning: false, clearError: true);
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> toggleMcpAuthToken(bool enabled) async {
    if (enabled) {
      final token = _generateToken();
      _mcpStatus = _mcpStatus.copyWith(authToken: token);
    } else {
      _mcpStatus = _mcpStatus.copyWith(clearAuthToken: true);
    }
    if (_mcpStatus.isRunning) {
      await startMcpServer(port: _mcpStatus.port);
    } else {
      notifyListeners();
      unawaited(_persist());
    }
  }

  String buildMcpClientConfigJson() {
    final headers = _mcpStatus.authToken != null
        ? ',\n      "headers": {\n        "Authorization": "Bearer ${_mcpStatus.authToken}"\n      }'
        : '';
    return '''{
  "mcpServers": {
    "wishy": {
      "url": "${_mcpStatus.mcpEndpointUrl}"$headers
    }
  }
}''';
  }

  void _appendMcpLog(McpLogEntry entry) {
    _mcpLogs.insert(0, entry);
    if (_mcpLogs.length > 30) {
      _mcpLogs.removeRange(30, _mcpLogs.length);
    }
    _mcpStatus = _mcpStatus.copyWith(requestCount: _mcpStatus.requestCount + 1);
    notifyListeners();
  }

  void _invalidateAndSave() {
    _cachedSchedule = null;
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    try {
      await _storage.save(
        wishes: _wishes,
        budget: _budget,
        themeModeName: _themeMode.name,
        localeCode: _locale?.languageCode,
        mcpPort: _mcpStatus.port,
        mcpAutoStart: _mcpStatus.isRunning,
        mcpAuthToken: _mcpStatus.authToken,
      );
    } catch (_) {}
  }

  String _generateToken() {
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final rand = Random.secure();
    return 'wishy_${List.generate(16, (_) => chars[rand.nextInt(chars.length)]).join()}';
  }

  ThemeMode _parseThemeMode(String name) {
    return switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  void dispose() {
    unawaited(_mcpServer.stop());
    super.dispose();
  }
}
