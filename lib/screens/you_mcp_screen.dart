import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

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
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $label to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final budget = controller.budget;
    final mcp = controller.mcpStatus;
    final logs = controller.mcpLogs;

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
                  Text('You & MCP', style: context.textStyles.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    'Budget rhythm, appearance & built-in AI agent server.',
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
        Text('Budget rhythm', style: context.textStyles.titleMedium),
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
                      '${formatCoins(budget.amountPerPeriod)} ${budget.unitLabel} / ${budget.cadenceSubtitle}',
                      style: context.textStyles.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Strategy: ${budget.strategy.label} · Tap to customize',
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                Symbols.chevron_right_rounded,
                color: context.colors.onSurfaceVariant,
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Appearance (M3 Light / Dark / System)
        Text('Appearance', style: context.textStyles.titleMedium),
        const SizedBox(height: 8),
        TactileSurface(
          borderRadius: WishyShapes.card,
          padding: const EdgeInsets.all(10),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Symbols.brightness_auto_rounded, size: 18),
                  label: Text('Auto'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Symbols.light_mode_rounded, size: 18),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Symbols.dark_mode_rounded, size: 18),
                  label: Text('Dark'),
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
            Text('Built-in MCP Server', style: context.textStyles.titleMedium),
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
                    mcp.isRunning ? 'Live' : 'Stopped',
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
                          'Connect Antigravity, Codex, Gemini, Claude',
                          style: context.textStyles.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          mcp.isRunning
                              ? mcp.mcpEndpointUrl
                              : 'Enable to accept MCP JSON-RPC 2.0 tool calls',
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
                        'MCP endpoint URL',
                      ),
                      icon: const Icon(Symbols.link_rounded, size: 17),
                      label: const Text('Copy URL'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _copy(
                        context,
                        controller.buildMcpClientConfigJson(),
                        'MCP JSON config',
                      ),
                      icon: const Icon(Symbols.content_copy_rounded, size: 17),
                      label: const Text('Copy JSON'),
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
                          'Require Bearer token',
                          style: context.textStyles.labelLarge,
                        ),
                        Text(
                          mcp.authToken != null
                              ? 'Token: ${mcp.authToken}'
                              : 'Recommended on shared Wi-Fi networks',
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
                'Exposed tools: add_wish · list_wishes · update_wish · delete_wish · get_budget_plan · update_budget',
                style: context.textStyles.labelSmall,
              ),
            ],
          ),
        ),

        if (logs.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Agent activity log', style: context.textStyles.titleMedium),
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
