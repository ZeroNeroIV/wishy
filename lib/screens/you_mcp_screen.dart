import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/wishy_strings.dart';
import '../services/wish_planner_service.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import '../widgets/budget_editor_sheet.dart';
import '../widgets/tactile_surface.dart';
import '../widgets/wishy_icons.dart';

class YouMcpScreen extends StatelessWidget {
  const YouMcpScreen({super.key, required this.controller});
  final WishyController controller;

  void _copy(BuildContext context, String text, String label) {
    final s = context.l10n;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.copiedSnack(label)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final budget = controller.budget;
    final mcp = controller.mcpStatus;
    final logs = controller.mcpLogs;
    final selectedLang = controller.locale?.languageCode ?? 'auto';
    final displayUnit = s.displayUnitLabel(budget.unitLabel);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
      children: [
        // Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.youAndMcpTitle,
                      style: context.textStyles.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    s.youAndMcpSubtitle,
                    style: context.textStyles.bodySmall,
                  ),
                ],
              ),
            ),
            const WishyAvatarBadge(size: 42),
          ],
        ),

        const SizedBox(height: 18),

        // Budget Rhythm Card
        Text(s.budgetRhythm, style: context.textStyles.titleMedium),
        const SizedBox(height: 8),
        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(13),
          onTap: () => showBudgetEditorSheet(context, controller: controller),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: t.peachContainer,
                  borderRadius: BorderRadius.circular(WishyShapes.tile),
                ),
                child: const Center(child: WishCoinIcon(size: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatCoins(budget.amountPerPeriod)} $displayUnit / ${s.cadenceSubtitle(budget)}',
                      style: context.textStyles.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.strategyTapToCustomize(s.strategyLabel(budget.strategy)),
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl
                    ? Symbols.chevron_left_rounded
                    : Symbols.chevron_right_rounded,
                color: context.colors.onSurfaceVariant,
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Language selector (Auto / English / العربية)
        Text(s.language, style: context.textStyles.titleMedium),
        const SizedBox(height: 8),
        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(10),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: 'auto',
                  icon: const Icon(Symbols.translate_rounded, size: 17),
                  label: Text(s.langAuto),
                ),
                const ButtonSegment(
                  value: 'en',
                  label: Text('English'),
                ),
                const ButtonSegment(
                  value: 'ar',
                  label: Text('العربية'),
                ),
              ],
              selected: {selectedLang},
              onSelectionChanged: (set) {
                final code = set.first;
                controller.setLocale(code == 'auto' ? null : Locale(code));
              },
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Appearance (M3 Light / Dark / System)
        Text(s.appearance, style: context.textStyles.titleMedium),
        const SizedBox(height: 8),
        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(10),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Symbols.brightness_auto_rounded, size: 18),
                  label: Text(s.themeAuto),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Symbols.light_mode_rounded, size: 18),
                  label: Text(s.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Symbols.dark_mode_rounded, size: 18),
                  label: Text(s.themeDark),
                ),
              ],
              selected: {controller.themeMode},
              onSelectionChanged: (set) => controller.setThemeMode(set.first),
            ),
          ),
        ),

        const SizedBox(height: 18),

        // Built-in MCP Server Control Center
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(s.builtInMcpServer, style: context.textStyles.titleMedium),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: mcp.isRunning ? t.mintContainer : t.chipBg,
                borderRadius: BorderRadius.circular(WishyShapes.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: mcp.isRunning
                          ? context.colors.tertiary
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    mcp.isRunning ? s.statusLive : s.statusStopped,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: mcp.isRunning
                          ? t.onMintContainer
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: t.violetContainer,
                      borderRadius: BorderRadius.circular(WishyShapes.tile),
                    ),
                    child: Icon(
                      Symbols.hub_rounded,
                      size: 22,
                      color: t.onVioletContainer,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.connectAgentsTitle,
                          style: context.textStyles.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        mcp.isRunning
                            ? Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  mcp.mcpEndpointUrl,
                                  style: context.textStyles.bodySmall,
                                ),
                              )
                            : Text(
                                s.enableMcpHint,
                                style: context.textStyles.bodySmall,
                              ),
                      ],
                    ),
                  ),
                  Switch(
                    value: mcp.isRunning,
                    onChanged: (val) {
                      if (val) {
                        controller.startMcpServer();
                      } else {
                        controller.stopMcpServer();
                      }
                    },
                  ),
                ],
              ),
              if (mcp.errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  mcp.errorMessage!,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copy(
                        context,
                        mcp.mcpEndpointUrl,
                        s.mcpEndpointLabel,
                      ),
                      icon: const Icon(Symbols.link_rounded, size: 17),
                      label: Text(s.copyUrl),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _copy(
                        context,
                        controller.buildMcpClientConfigJson(),
                        s.mcpJsonLabel,
                      ),
                      icon: const Icon(Symbols.content_copy_rounded, size: 17),
                      label: Text(s.copyJson),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.requireBearerToken,
                          style: context.textStyles.labelLarge,
                        ),
                        Text(
                          mcp.authToken != null
                              ? s.tokenValue(mcp.authToken!)
                              : s.sharedWifiHint,
                          style: context.textStyles.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: mcp.authToken != null,
                    onChanged: controller.toggleMcpAuthToken,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                s.exposedToolsNote,
                style: context.textStyles.labelSmall,
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Replay Onboarding Tutorial button
        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(13),
          onTap: controller.reopenOnboarding,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: t.mintContainer,
                  borderRadius: BorderRadius.circular(WishyShapes.tile),
                ),
                child: Icon(
                  Symbols.school_rounded,
                  size: 20,
                  color: t.onMintContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.replaySetupTutorial,
                      style: context.textStyles.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.replaySetupSubtitle,
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl
                    ? Symbols.chevron_left_rounded
                    : Symbols.chevron_right_rounded,
                color: context.colors.onSurfaceVariant,
              ),
            ],
          ),
        ),

        if (logs.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(s.agentActivityLog, style: context.textStyles.titleMedium),
          const SizedBox(height: 8),
          TactileSurface(
            borderRadius: WishyShapes.card,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: logs.take(6).map((entry) {
                final time =
                    '${entry.timestamp.hour.toString().padLeft(2, '0')}:${entry.timestamp.minute.toString().padLeft(2, '0')}';
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        entry.isError
                            ? Symbols.error_rounded
                            : Symbols.bolt_rounded,
                        size: 16,
                        color: entry.isError
                            ? context.colors.error
                            : context.colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.summary,
                              style: context.textStyles.bodySmall?.copyWith(
                                color: context.colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${entry.method} · $time',
                              style: context.textStyles.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}
