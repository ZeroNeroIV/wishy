import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/budget_config.dart';
import '../models/wish_item.dart';

class WishyPersistedData {
  const WishyPersistedData({
    required this.wishes,
    required this.budget,
    required this.themeModeName,
    required this.localeCode,
    required this.onboardingCompleted,
    required this.mcpPort,
    required this.mcpAutoStart,
    this.mcpAuthToken,
  });

  final List<WishItem> wishes;
  final BudgetConfig budget;
  final String themeModeName;
  final String? localeCode;
  final bool onboardingCompleted;
  final int mcpPort;
  final bool mcpAutoStart;
  final String? mcpAuthToken;
}

class WishyStorage {
  static const _wishesKey = 'wishy_wishes_v1';
  static const _budgetKey = 'wishy_budget_v1';
  static const _themeKey = 'wishy_theme_v1';
  static const _localeKey = 'wishy_locale_v1';
  static const _onboardingKey = 'wishy_onboarding_done_v1';
  static const _mcpPortKey = 'wishy_mcp_port_v1';
  static const _mcpAutoStartKey = 'wishy_mcp_autostart_v1';
  static const _mcpTokenKey = 'wishy_mcp_token_v1';

  Future<WishyPersistedData?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawWishes = prefs.getString(_wishesKey);
    final rawBudget = prefs.getString(_budgetKey);
    if (rawWishes == null && rawBudget == null) {
      return null;
    }

    final wishes = <WishItem>[];
    if (rawWishes != null) {
      final decoded = jsonDecode(rawWishes);
      if (decoded is List) {
        for (final entry in decoded) {
          if (entry is Map<String, dynamic>) {
            wishes.add(WishItem.fromJson(entry));
          } else if (entry is Map) {
            wishes.add(WishItem.fromJson(Map<String, dynamic>.from(entry)));
          }
        }
      }
    }

    var budget = const BudgetConfig();
    if (rawBudget != null) {
      final decoded = jsonDecode(rawBudget);
      if (decoded is Map) {
        budget = BudgetConfig.fromJson(Map<String, dynamic>.from(decoded));
      }
    }

    return WishyPersistedData(
      wishes: wishes,
      budget: budget,
      themeModeName: prefs.getString(_themeKey) ?? 'system',
      localeCode: prefs.getString(_localeKey),
      // Existing users who already had saved data skip onboarding automatically.
      onboardingCompleted: prefs.getBool(_onboardingKey) ?? true,
      mcpPort: prefs.getInt(_mcpPortKey) ?? 8765,
      mcpAutoStart: prefs.getBool(_mcpAutoStartKey) ?? true,
      mcpAuthToken: prefs.getString(_mcpTokenKey),
    );
  }

  Future<void> save({
    required List<WishItem> wishes,
    required BudgetConfig budget,
    required String themeModeName,
    String? localeCode,
    required bool onboardingCompleted,
    required int mcpPort,
    required bool mcpAutoStart,
    String? mcpAuthToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _wishesKey,
      jsonEncode(wishes.map((w) => w.toJson()).toList()),
    );
    await prefs.setString(_budgetKey, jsonEncode(budget.toJson()));
    await prefs.setString(_themeKey, themeModeName);
    await prefs.setBool(_onboardingKey, onboardingCompleted);
    if (localeCode == null || localeCode.isEmpty) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, localeCode);
    }
    await prefs.setInt(_mcpPortKey, mcpPort);
    await prefs.setBool(_mcpAutoStartKey, mcpAutoStart);
    if (mcpAuthToken == null || mcpAuthToken.isEmpty) {
      await prefs.remove(_mcpTokenKey);
    } else {
      await prefs.setString(_mcpTokenKey, mcpAuthToken);
    }
  }
}
