import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../models/wish_item.dart';
import '../services/wish_planner_service.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import '../widgets/tactile_surface.dart';
import '../widgets/wish_editor_sheet.dart';
import '../widgets/wishy_icons.dart';

class WishesScreen extends StatelessWidget {
  const WishesScreen({super.key, required this.controller});
  final WishyController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final wishes = controller.filteredAndSortedWishes;
    final schedule = controller.schedule;
    final acquiredCount = controller.acquiredWishes.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 168),
      children: [
        // Top title + show-acquired toggle
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your wishes', style: context.textStyles.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    '${controller.activeWishes.length} active · Rank by priority, ease, or cost',
                    style: context.textStyles.bodySmall,
                  ),
                ],
              ),
            ),
            TactileSurface(
              borderRadius: WishyShapes.tile,
              backgroundColor:
                  controller.showAcquired ? t.mintContainer : t.violetContainer,
              borderColor: Colors.transparent,
              lipColor: controller.showAcquired ? t.mintLip : t.cardHighlightLip,
              lipHeight: 2,
              padding: const EdgeInsets.all(8),
              onTap: () => controller.setShowAcquired(!controller.showAcquired),
              child: Icon(
                controller.showAcquired
                    ? Symbols.check_circle_rounded
                    : Symbols.inventory_2_rounded,
                size: 20,
                fill: controller.showAcquired ? 1.0 : 0.0,
                color: controller.showAcquired
                    ? t.onMintContainer
                    : t.onVioletContainer,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Search bar (Tier 1 full pill input)
        TactileSurface(
          borderRadius: WishyShapes.pill,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          lipHeight: 2,
          child: TextField(
            onChanged: controller.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search wishes or categories...',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              prefixIcon: Icon(
                Symbols.search_rounded,
                size: 20,
                color: context.colors.onSurfaceVariant,
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 32),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Ranking / Sort Chips (Tier 1 full pills with overhead-lit lips)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: WishSortMode.values.map((mode) {
              final selected = controller.sortMode == mode;
              return Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 4),
                child: TactileSurface(
                  borderRadius: WishyShapes.pill,
                  backgroundColor: selected ? null : t.cardBg,
                  gradient: selected
                      ? LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [t.heroTop, t.heroBottom],
                        )
                      : null,
                  lipColor: selected ? t.heroLip : t.chipLip,
                  lipHeight: 2,
                  shadowBlur: 8,
                  shadowOffsetY: 4,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                  onTap: () => controller.setSortMode(mode),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (mode == WishSortMode.mcpAdded) ...[
                        Icon(
                          Symbols.hub_rounded,
                          size: 14,
                          color: selected
                              ? Colors.white
                              : context.colors.primary,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        mode.label,
                        style: context.textStyles.labelMedium?.copyWith(
                          color: selected
                              ? Colors.white
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 10),

        if (wishes.isEmpty)
          TactileSurface(
            borderRadius: WishyShapes.card,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  Symbols.favorite_rounded,
                  size: 32,
                  color: context.colors.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  'No matching wishes yet',
                  style: context.textStyles.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap + to add your own wish, or connect an AI agent via the built-in MCP server.',
                  style: context.textStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...wishes.map((wish) {
            final slot = schedule.scheduleForWish(wish.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _WishListCard(
                wish: wish,
                slotLabel: wish.isAcquired
                    ? 'Acquired'
                    : (slot?.reason ?? '${wish.priority.label} priority'),
                onTap: () => showWishEditorSheet(
                  context,
                  controller: controller,
                  existing: wish,
                ),
                onToggleAcquired: () {
                  controller.toggleAcquired(wish.id);
                  if (!wish.isAcquired) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Wish fulfilled: "${wish.title}"!'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                onCyclePriority: () => controller.cyclePriority(wish.id),
              ),
            );
          }),

        if (acquiredCount > 0 && !controller.showAcquired)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Center(
              child: TextButton.icon(
                onPressed: () => controller.setShowAcquired(true),
                icon: const Icon(Symbols.check_circle_rounded, size: 18),
                label: Text('Show $acquiredCount completed ${acquiredCount == 1 ? 'wish' : 'wishes'}'),
              ),
            ),
          ),
      ],
    );
  }
}

class _WishListCard extends StatelessWidget {
  const _WishListCard({
    required this.wish,
    required this.slotLabel,
    required this.onTap,
    required this.onToggleAcquired,
    required this.onCyclePriority,
  });

  final WishItem wish;
  final String slotLabel;
  final VoidCallback onTap;
  final VoidCallback onToggleAcquired;
  final VoidCallback onCyclePriority;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final priorityBg = switch (wish.priority) {
      WishPriority.high => t.violetContainer,
      WishPriority.medium => t.peachContainer,
      WishPriority.low => t.chipBg,
    };
    final priorityFg = switch (wish.priority) {
      WishPriority.high => t.onVioletContainer,
      WishPriority.medium => t.onPeachContainer,
      WishPriority.low => context.colors.onSurfaceVariant,
    };

    return Opacity(
      opacity: wish.isAcquired ? 0.68 : 1.0,
      child: TactileSurface(
        borderRadius: WishyShapes.card,
        padding: const EdgeInsets.all(11),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                WishCategoryTile(category: wish.category),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wish.title,
                        style: context.textStyles.titleSmall?.copyWith(
                          decoration: wish.isAcquired
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        wish.description.isNotEmpty ? wish.description : slotLabel,
                        style: context.textStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CoinPillBadge(amountText: formatCoins(wish.price)),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                // Quick-cycle priority pill
                GestureDetector(
                  onTap: onCyclePriority,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: priorityBg,
                      borderRadius: BorderRadius.circular(WishyShapes.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Symbols.flag_rounded,
                          size: 13,
                          fill: 1.0,
                          color: priorityFg,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${wish.priority.label} priority',
                          style: context.textStyles.labelSmall?.copyWith(
                            color: priorityFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (wish.isFromMcp) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.mintContainer,
                      borderRadius: BorderRadius.circular(WishyShapes.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Symbols.hub_rounded,
                          size: 12,
                          color: t.onMintContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          wish.addedByAgent!,
                          style: context.textStyles.labelSmall?.copyWith(
                            color: t.onMintContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                InkWell(
                  onTap: onToggleAcquired,
                  borderRadius: BorderRadius.circular(WishyShapes.pill),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          wish.isAcquired
                              ? Symbols.undo_rounded
                              : Symbols.check_circle_rounded,
                          size: 16,
                          fill: wish.isAcquired ? 0.0 : 1.0,
                          color: context.colors.tertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          wish.isAcquired ? 'Restore' : 'Got it',
                          style: context.textStyles.labelMedium?.copyWith(
                            color: context.colors.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
