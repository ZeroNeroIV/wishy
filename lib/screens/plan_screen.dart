import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/wishy_strings.dart';
import '../models/plan_schedule.dart';
import '../services/wish_planner_service.dart';
import '../services/wishy_controller.dart';
import '../theme/wishy_theme.dart';
import '../widgets/budget_editor_sheet.dart';
import '../widgets/tactile_surface.dart';
import '../widgets/wish_editor_sheet.dart';
import '../widgets/wishy_icons.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, required this.controller});
  final WishyController controller;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  int _selectedPeriodIndex = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;
    final budget = widget.controller.budget;
    final schedule = widget.controller.scheduleForLocale(isArabic: s.isArabic);
    final periods = schedule.periods;
    final safeIndex = periods.isEmpty
        ? 0
        : _selectedPeriodIndex.clamp(0, periods.length - 1);
    final selectedPeriod = periods.isEmpty ? null : periods[safeIndex];
    final displayUnit = s.displayUnitLabel(budget.unitLabel);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
      children: [
        // Header + Tune button
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.yourWishPlanTitle,
                      style: context.textStyles.headlineSmall),
                  const SizedBox(height: 2),
                  Text(
                    s.planSubtitle,
                    style: context.textStyles.bodySmall,
                  ),
                ],
              ),
            ),
            TactileSurface(
              borderRadius: WishyShapes.tile,
              backgroundColor: t.violetContainer,
              borderColor: Colors.transparent,
              lipColor: t.cardHighlightLip,
              lipHeight: 2,
              padding: const EdgeInsets.all(8),
              onTap: () => showBudgetEditorSheet(
                context,
                controller: widget.controller,
              ),
              child: Icon(
                Symbols.tune_rounded,
                size: 20,
                color: t.onVioletContainer,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Selected period title + Budget cadence pill
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                selectedPeriod?.title ?? s.noActiveWishes,
                style: context.textStyles.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            TactileSurface(
              borderRadius: WishyShapes.pill,
              backgroundColor: t.violetContainer,
              borderColor: Colors.transparent,
              lipColor: t.cardHighlightLip,
              lipHeight: 2,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              onTap: () => showBudgetEditorSheet(
                context,
                controller: widget.controller,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${s.cadenceSubtitle(budget)} · ${formatCoins(budget.amountPerPeriod)}',
                    style: context.textStyles.labelMedium?.copyWith(
                      color: t.onVioletContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 4),
                  const WishCoinIcon(size: 14),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Interactive Recessed Period Calendar Strip (Tier 1 full pill)
        if (periods.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: t.trackBg,
              borderRadius: BorderRadius.circular(WishyShapes.pill),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(periods.length, (i) {
                  final p = periods[i];
                  final active = i == safeIndex;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPeriodIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(WishyShapes.pill),
                          gradient: active
                              ? LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [t.heroTop, t.heroBottom],
                                )
                              : null,
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: t.heroLip,
                                    offset: const Offset(0, 2),
                                    blurRadius: 0,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          p.shortLabel,
                          style: context.textStyles.labelMedium?.copyWith(
                            color: active
                                ? Colors.white
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

        const SizedBox(height: 16),

        // Explainable Period-by-Period Vertical Timeline
        ...List.generate(periods.length, (i) {
          final period = periods[i];
          final isHighlighted = i == safeIndex;
          return _PeriodTimelineNode(
            period: period,
            isHighlighted: isHighlighted,
            isLast: i == periods.length - 1,
            unitLabel: displayUnit,
            onTapPeriod: () => setState(() => _selectedPeriodIndex = i),
            onTapWish: (wish) => showWishEditorSheet(
              context,
              controller: widget.controller,
              existing: wish,
            ),
          );
        }),
      ],
    );
  }
}

class _PeriodTimelineNode extends StatelessWidget {
  const _PeriodTimelineNode({
    required this.period,
    required this.isHighlighted,
    required this.isLast,
    required this.unitLabel,
    required this.onTapPeriod,
    required this.onTapWish,
  });

  final PlannedPeriod period;
  final bool isHighlighted;
  final bool isLast;
  final String unitLabel;
  final VoidCallback onTapPeriod;
  final ValueChanged<dynamic> onTapWish;

  @override
  Widget build(BuildContext context) {
    final t = context.wishy;
    final s = context.l10n;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline vertical rail + node dot
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 14),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isHighlighted
                        ? context.colors.primary
                        : t.violetContainer,
                    border: Border.all(
                      color: isHighlighted
                          ? t.violetContainer
                          : context.colors.primary,
                      width: 2.2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: t.violetContainer,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Period Card (Tier 2B: 10px with overhead-lit underside lip)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: TactileSurface(
                borderRadius: WishyShapes.card,
                borderColor:
                    isHighlighted ? context.colors.primary : t.cardBorder,
                lipColor: isHighlighted ? t.cardHighlightLip : t.cardLip,
                lipHeight: 2.5,
                padding: const EdgeInsets.all(12),
                onTap: onTapPeriod,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            s.isArabic
                                ? period.title
                                : period.title.toUpperCase(),
                            style: context.textStyles.labelSmall?.copyWith(
                              color: context.colors.primary,
                              letterSpacing: s.isArabic ? 0.0 : 0.7,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${formatCoins(period.spentInPeriod)} / ${formatCoins(period.availableTotal)} $unitLabel',
                          style: context.textStyles.labelSmall?.copyWith(
                            color: context.colors.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (period.wishes.isEmpty)
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: t.mintContainer,
                              borderRadius:
                                  BorderRadius.circular(WishyShapes.tile),
                            ),
                            child: Icon(
                              Symbols.savings_rounded,
                              size: 20,
                              color: t.onMintContainer,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  period.savingTowardWish != null
                                      ? s.savingFor(
                                          period.savingTowardWish!.title,
                                        )
                                      : s.bufferPeriod,
                                  style: context.textStyles.titleSmall,
                                ),
                                Text(
                                  s.carryingForward(
                                    formatCoins(period.endingBalance),
                                    unitLabel,
                                  ),
                                  style: context.textStyles.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    else
                      ...period.wishes.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final scheduled = entry.value;
                        final wish = scheduled.wish;
                        return Padding(
                          padding: EdgeInsets.only(top: idx == 0 ? 0 : 10),
                          child: InkWell(
                            onTap: () => onTapWish(wish),
                            borderRadius:
                                BorderRadius.circular(WishyShapes.tile),
                            child: Row(
                              children: [
                                WishCategoryTile(
                                  category: wish.category,
                                  size: 38,
                                  iconSize: 24,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        wish.title,
                                        style: context.textStyles.titleSmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        scheduled.reason,
                                        style: context.textStyles.bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      formatCoins(wish.price),
                                      style: context.textStyles.labelLarge
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const WishCoinIcon(size: 14),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    if (period.endingBalance > 0 && period.wishes.isNotEmpty) ...[
                      const SizedBox(height: 9),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: t.chipBg,
                          borderRadius: BorderRadius.circular(WishyShapes.pill),
                        ),
                        child: Text(
                          s.carriesForwardWithTarget(
                            formatCoins(period.endingBalance),
                            unitLabel,
                            period.savingTowardWish?.title,
                          ),
                          style: context.textStyles.labelSmall,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
