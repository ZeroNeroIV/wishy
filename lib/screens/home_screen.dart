import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/wishy_strings.dart';
import '../services/wish_planner_service.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import '../widgets/budget_editor_sheet.dart';
import '../widgets/tactile_surface.dart';
import '../widgets/wish_editor_sheet.dart';
import '../widgets/wishy_icons.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenPlan,
    required this.onOpenWishes,
    required this.onOpenProfile,
  });

  final WishyController controller;
  final VoidCallback onOpenPlan;
  final VoidCallback onOpenWishes;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final budget = controller.budget;
    final schedule = controller.scheduleForLocale(isArabic: s.isArabic);
    final currentPeriod = schedule.currentPeriod;
    final spent = currentPeriod?.spentInPeriod ?? 0;
    final left = (budget.amountPerPeriod - spent).clamp(0.0, double.infinity);
    final fillRatio = budget.amountPerPeriod <= 0
        ? 0.0
        : (spent / budget.amountPerPeriod).clamp(0.0, 1.0);

    final comingUp = schedule.allScheduled.take(3).toList();
    final currentCount = currentPeriod?.wishes.length ?? 0;
    final displayUnit = s.displayUnitLabel(budget.unitLabel);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 168),
      children: [
        // Top greeting header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          s.greetingLine(DateTime.now().hour, budget.userName),
                          style: context.textStyles.headlineSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Symbols.wb_sunny_rounded,
                        size: 20,
                        fill: 1.0,
                        color: context.colors.secondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.homeSubtitle,
                    style: context.textStyles.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onOpenProfile,
              child: const WishyAvatarBadge(size: 42),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Overhead-lit Violet Budget Hero Card (Tier 2A: 14px)
        TactileSurface(
          borderRadius: WishyShapes.hero,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [t.heroTop, t.heroBottom],
          ),
          lipColor: t.heroLip,
          lipHeight: 4,
          shadowColor: t.heroGlow,
          shadowBlur: 24,
          shadowOffsetY: 13,
          padding: const EdgeInsets.all(18),
          onTap: () => showBudgetEditorSheet(context, controller: controller),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.thisPeriodPlanHeader(budget),
                    style: context.textStyles.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.88),
                      letterSpacing: s.isArabic ? 0.0 : 1.0,
                    ),
                  ),
                  Icon(
                    Symbols.more_horiz_rounded,
                    size: 20,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const WishCoinIcon(size: 28, animate: true),
                  const SizedBox(width: 8),
                  Text(
                    formatCoins(budget.amountPerPeriod),
                    style: context.textStyles.displaySmall?.copyWith(
                      color: Colors.white,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '$displayUnit / ${s.cadenceShortUnit(budget)}',
                      style: context.textStyles.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Full-pill linear meter (RTL-aware fill direction)
              ClipRRect(
                borderRadius: BorderRadius.circular(WishyShapes.pill),
                child: Container(
                  height: 7,
                  color: Colors.white.withValues(alpha: 0.25),
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: fillRatio == 0 ? 0.04 : fillRatio,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(WishyShapes.pill),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD69C), Color(0xFFFF9B62)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 9),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.plannedAmount(formatCoins(spent)),
                    style: context.textStyles.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    s.leftAmount(formatCoins(left)),
                    style: context.textStyles.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Coming up header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(s.comingUp, style: context.textStyles.titleMedium),
            InkWell(
              onTap: onOpenPlan,
              borderRadius: BorderRadius.circular(WishyShapes.pill),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.seePlan,
                      style: context.textStyles.labelMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      isRtl
                          ? Symbols.arrow_back_rounded
                          : Symbols.arrow_forward_rounded,
                      size: 16,
                      color: context.colors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (comingUp.isEmpty)
          TactileSurface(
            borderRadius: WishyShapes.card,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Symbols.auto_awesome_rounded,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    s.homeEmptyWishes,
                    style: context.textStyles.bodySmall,
                  ),
                ),
              ],
            ),
          )
        else
          ...comingUp.map((entry) {
            final wish = entry.wish;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TactileSurface(
                borderRadius: WishyShapes.card,
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                onTap: () => showWishEditorSheet(
                  context,
                  controller: controller,
                  existing: wish,
                ),
                child: Row(
                  children: [
                    WishCategoryTile(category: wish.category),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            wish.title,
                            style: context.textStyles.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            entry.reason,
                            style: context.textStyles.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    CoinPillBadge(amountText: formatCoins(wish.price)),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 10),

        // Progress header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(s.yourProgress, style: context.textStyles.titleMedium),
            InkWell(
              onTap: onOpenWishes,
              borderRadius: BorderRadius.circular(WishyShapes.pill),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  s.viewAll,
                  style: context.textStyles.labelMedium?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Mint progress callout card (Tier 2B: 10px with mint bottom lip)
        TactileSurface(
          borderRadius: WishyShapes.card,
          backgroundColor: t.mintContainer,
          borderColor: Colors.transparent,
          lipColor: t.mintLip,
          lipHeight: 2.5,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          onTap: onOpenPlan,
          child: Row(
            children: [
              Icon(
                Symbols.celebration_rounded,
                size: 22,
                fill: 1.0,
                color: t.onMintContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  currentCount > 0
                      ? s.onTrackMessage(
                          count: currentCount,
                          budget: budget,
                          formattedBudget: formatCoins(budget.amountPerPeriod),
                        )
                      : s.buildingMomentumMessage(
                          schedule.currentPeriod?.savingTowardWish?.title,
                        ),
                  style: context.textStyles.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    color: t.onMintContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
