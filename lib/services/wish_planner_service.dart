import '../models/budget_config.dart';
import '../models/plan_schedule.dart';
import '../models/wish_item.dart';

/// Deterministic, explainable budget-splitting & scheduling engine for Wishy.
///
/// Turns an arbitrary list of currency-free wishes and a configurable budget
/// (daily, weekly, monthly, yearly, or custom N-day periods) into a period-by-period
/// calendar with plain-language explanations for why each item lands where it does.
class WishPlannerService {
  const WishPlannerService();

  static const _monthsShort = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  static const _monthsFull = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const _monthsShortAr = [
    'ينا', 'فبر', 'مار', 'أبر', 'ماي', 'يون',
    'يول', 'أغس', 'سبت', 'أكت', 'نوف', 'ديس',
  ];

  static const _monthsFullAr = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  PlanSchedule buildSchedule({
    required List<WishItem> wishes,
    required BudgetConfig config,
    DateTime? anchorDate,
    bool isArabic = false,
  }) {
    final now = anchorDate ?? DateTime.now();
    final active = wishes.where((w) => !w.isAcquired).toList();
    final budget = config.amountPerPeriod <= 0 ? 1.0 : config.amountPerPeriod;

    if (active.isEmpty) {
      final firstRange = _periodRange(now, config, 0, isArabic: isArabic);
      return PlanSchedule(
        periods: [
          PlannedPeriod(
            index: 0,
            startDate: firstRange.$1,
            endDate: firstRange.$2,
            shortLabel: firstRange.$3,
            title: firstRange.$4,
            budgetCapacity: budget,
            startingBalance: 0,
            spentInPeriod: 0,
            endingBalance: budget,
            wishes: const [],
          ),
        ],
        allScheduled: const [],
        totalPlannedCost: 0,
        totalPeriodsRequired: 0,
      );
    }

    // Order queue according to strategy
    final queue = List<WishItem>.from(active)..sort((a, b) => _compareForStrategy(a, b, config.strategy));

    final periods = <PlannedPeriod>[];
    final scheduled = <ScheduledWish>[];
    var balance = 0.0;
    var periodIdx = 0;

    // Guardrail cap so absurdly huge numbers never loop forever
    const maxPeriods = 120;

    while (queue.isNotEmpty && periodIdx < maxPeriods) {
      final range = _periodRange(now, config, periodIdx, isArabic: isArabic);
      final startingBalance = balance;
      balance += budget;

      final periodWishes = <ScheduledWish>[];
      var spent = 0.0;
      WishItem? savingTarget;

      // Primary pass: try funding the head item(s) if affordable
      var madeProgress = true;
      while (queue.isNotEmpty && madeProgress) {
        madeProgress = false;
        final head = queue.first;

        if (head.price <= balance + 1e-9) {
          queue.removeAt(0);
          balance = (balance - head.price).clamp(0.0, double.infinity);
          spent += head.price;

          final periodsNeeded = head.price <= budget
              ? 1
              : (head.price / budget).ceil();
          final reason = _buildReason(
            wish: head,
            periodIndex: periodIdx,
            periodsNeeded: periodsNeeded,
            wasPackedIntoSpareRoom: false,
            config: config,
            isArabic: isArabic,
          );
          final item = ScheduledWish(
            wish: head,
            targetPeriodIndex: periodIdx,
            periodsNeeded: periodsNeeded,
            reason: reason,
            isMultiPeriod: periodsNeeded > 1,
          );
          periodWishes.add(item);
          scheduled.add(item);
          madeProgress = true;
        } else if (config.strategy == PlanningStrategy.balancedPack) {
          // Smart Pack: if the head item needs saving across periods, check if smaller
          // items fit cleanly inside the remaining budget without delaying too much —
          // specifically pack items that fit within THIS period's unallocated budget
          // when we haven't started accumulating toward a high-priority multi-period goal,
          // OR when an equal/higher priority item fits right now.
          final packCandidateIndex = _findPackCandidate(
            queue: queue,
            remainingBalance: balance,
            budget: budget,
            periodIndex: periodIdx,
            alreadyBoughtCount: periodWishes.length,
          );
          if (packCandidateIndex != -1) {
            final packed = queue.removeAt(packCandidateIndex);
            balance = (balance - packed.price).clamp(0.0, double.infinity);
            spent += packed.price;
            final periodsNeeded = packed.price <= budget
                ? 1
                : (packed.price / budget).ceil();
            final item = ScheduledWish(
              wish: packed,
              targetPeriodIndex: periodIdx,
              periodsNeeded: periodsNeeded,
              reason: _buildReason(
                wish: packed,
                periodIndex: periodIdx,
                periodsNeeded: periodsNeeded,
                wasPackedIntoSpareRoom: true,
                config: config,
                isArabic: isArabic,
              ),
              isMultiPeriod: periodsNeeded > 1,
            );
            periodWishes.add(item);
            scheduled.add(item);
            madeProgress = true;
          } else {
            savingTarget = head;
          }
        } else {
          savingTarget = head;
        }
      }

      if (savingTarget == null && queue.isNotEmpty) {
        savingTarget = queue.first;
      }

      periods.add(
        PlannedPeriod(
          index: periodIdx,
          startDate: range.$1,
          endDate: range.$2,
          shortLabel: range.$3,
          title: range.$4,
          budgetCapacity: budget,
          startingBalance: startingBalance,
          spentInPeriod: spent,
          endingBalance: balance,
          wishes: periodWishes,
          savingTowardWish: savingTarget,
        ),
      );

      periodIdx++;
    }

    final totalCost = active.fold<double>(0, (sum, w) => sum + w.price);

    return PlanSchedule(
      periods: periods,
      allScheduled: scheduled,
      totalPlannedCost: totalCost,
      totalPeriodsRequired: periods.length,
    );
  }

  int _compareForStrategy(WishItem a, WishItem b, PlanningStrategy strategy) {
    switch (strategy) {
      case PlanningStrategy.quickWins:
        final priceCmp = a.price.compareTo(b.price);
        if (priceCmp != 0) return priceCmp;
        final priCmp = b.priority.weight.compareTo(a.priority.weight);
        if (priCmp != 0) return priCmp;
        return a.createdAt.compareTo(b.createdAt);

      case PlanningStrategy.priorityFirst:
        final priCmp = b.priority.weight.compareTo(a.priority.weight);
        if (priCmp != 0) return priCmp;
        final rankCmp = a.sortRank.compareTo(b.sortRank);
        if (rankCmp != 0) return rankCmp;
        return a.price.compareTo(b.price);

      case PlanningStrategy.balancedPack:
        final priCmp = b.priority.weight.compareTo(a.priority.weight);
        if (priCmp != 0) return priCmp;
        // Within same priority, prefer items that fit in a single period first
        final priceCmp = a.price.compareTo(b.price);
        if (priceCmp != 0) return priceCmp;
        return a.createdAt.compareTo(b.createdAt);
    }
  }

  /// In Smart Pack mode: if the head item is too big for the current balance,
  /// check if a smaller wish fits cleanly in the spare room of THIS period
  /// (when we already bought something this period OR when the candidate is <= 60% of one period's budget
  /// and hasn't starved the head item yet).
  int _findPackCandidate({
    required List<WishItem> queue,
    required double remainingBalance,
    required double budget,
    required int periodIndex,
    required int alreadyBoughtCount,
  }) {
    if (queue.length < 2) return -1;
    final head = queue.first;

    // If head is high priority and we already carried savings from a previous period,
    // protect the accumulated balance so the big high-priority wish isn't starved forever.
    if (head.priority == WishPriority.high && remainingBalance > budget + 1e-9) {
      return -1;
    }

    // Look for the highest-priority item that fits in remainingBalance.
    for (var i = 1; i < queue.length; i++) {
      final candidate = queue[i];
      if (candidate.price <= remainingBalance + 1e-9) {
        // Pack if we already bought an item in this period (fill spare room),
        // OR if we're in the first period and the head item costs more than 1 full period
        // and this quick win leaves room or finishes cleanly.
        if (alreadyBoughtCount > 0) {
          return i;
        }
        if (periodIndex == 0 && head.price > budget && candidate.price <= budget * 0.6) {
          return i;
        }
      }
    }
    return -1;
  }

  String _buildReason({
    required WishItem wish,
    required int periodIndex,
    required int periodsNeeded,
    required bool wasPackedIntoSpareRoom,
    required BudgetConfig config,
    required bool isArabic,
  }) {
    if (isArabic) {
      final priLabel = switch (wish.priority) {
        WishPriority.high => 'أولوية عالية',
        WishPriority.medium => 'أولوية متوسطة',
        WishPriority.low => 'أولوية منخفضة',
      };
      final unitPlural = switch (config.cadence) {
        BudgetCadence.daily => periodsNeeded == 2 ? 'يومين' : '$periodsNeeded أيام',
        BudgetCadence.weekly =>
          periodsNeeded == 2 ? 'أسبوعين' : '$periodsNeeded أسابيع',
        BudgetCadence.monthly =>
          periodsNeeded == 2 ? 'شهرين' : '$periodsNeeded أشهر',
        BudgetCadence.yearly =>
          periodsNeeded == 2 ? 'سنتين' : '$periodsNeeded سنوات',
        BudgetCadence.custom =>
          periodsNeeded == 2 ? 'دورتين' : '$periodsNeeded دورات',
      };
      if (wish.isFromMcp && periodIndex == 0 && !wasPackedIntoSpareRoom) {
        return '$priLabel · عبر ${wish.addedByAgent}';
      }
      if (wasPackedIntoSpareRoom) {
        return periodIndex == 0
            ? 'يناسب المساحة المتبقية الآن'
            : 'مدمج في الفترة ${periodIndex + 1}';
      }
      if (periodsNeeded > 1) {
        return '$priLabel · يتطلب ادخار $unitPlural';
      }
      if (periodIndex == 0) {
        return '$priLabel · مناسب الآن';
      }
      return '$priLabel · مجدول لاحقاً';
    }

    final unit = config.cadenceShortUnit;
    if (wish.isFromMcp && periodIndex == 0 && !wasPackedIntoSpareRoom) {
      return '${wish.priority.label} priority · via ${wish.addedByAgent}';
    }
    if (wasPackedIntoSpareRoom) {
      return periodIndex == 0
          ? 'Fits spare room this $unit'
          : 'Grouped in period ${periodIndex + 1}';
    }
    if (periodsNeeded > 1) {
      return '${wish.priority.label} priority · saves over $periodsNeeded ${unit}s';
    }
    if (periodIndex == 0) {
      return '${wish.priority.label} priority · fits now';
    }
    return '${wish.priority.label} priority · queued next';
  }

  /// Returns (startDate, endDate, shortLabel, title) for period [index].
  (DateTime, DateTime, String, String) _periodRange(
    DateTime anchor,
    BudgetConfig config,
    int index, {
    required bool isArabic,
  }) {
    final baseDay = DateTime(anchor.year, anchor.month, anchor.day);

    switch (config.cadence) {
      case BudgetCadence.monthly:
        final totalMonths = (anchor.month - 1) + index;
        final year = anchor.year + (totalMonths ~/ 12);
        final month = (totalMonths % 12) + 1;
        final start = DateTime(year, month, 1);
        final end = DateTime(year, month + 1, 0);
        if (isArabic) {
          final short = _monthsShortAr[month - 1];
          final title = index == 0
              ? 'هذا الشهر · ${_monthsFullAr[month - 1]}'
              : '${_monthsFullAr[month - 1]} $year';
          return (start, end, short, title);
        }
        final short = _monthsShort[month - 1];
        final title = index == 0
            ? 'This month · ${_monthsFull[month - 1]}'
            : '${_monthsFull[month - 1]} $year';
        return (start, end, short, title);

      case BudgetCadence.weekly:
        final start = baseDay.add(Duration(days: index * 7));
        final end = start.add(const Duration(days: 6));
        if (isArabic) {
          final short = 'أ${index + 1}';
          final title = index == 0
              ? 'هذا الأسبوع'
              : 'الأسبوع ${index + 1} · ${start.day} ${_monthsShortAr[start.month - 1]}';
          return (start, end, short, title);
        }
        final short = 'W${index + 1}';
        final title = index == 0
            ? 'This week'
            : 'Week ${index + 1} · ${_monthsShort[start.month - 1]} ${start.day}';
        return (start, end, short, title);

      case BudgetCadence.daily:
        final start = baseDay.add(Duration(days: index));
        if (isArabic) {
          final short = index == 0 ? 'اليوم' : 'ي${index + 1}';
          final title = index == 0
              ? 'اليوم'
              : index == 1
                  ? 'غداً'
                  : '${start.day} ${_monthsShortAr[start.month - 1]}';
          return (start, start, short, title);
        }
        final short = index == 0 ? 'NOW' : 'D${index + 1}';
        final title = index == 0
            ? 'Today'
            : index == 1
                ? 'Tomorrow'
                : '${_monthsShort[start.month - 1]} ${start.day}';
        return (start, start, short, title);

      case BudgetCadence.yearly:
        final year = anchor.year + index;
        final start = DateTime(year, 1, 1);
        final end = DateTime(year, 12, 31);
        final short = '$year';
        final title = isArabic
            ? (index == 0 ? 'هذه السنة · $year' : 'سنة $year')
            : (index == 0 ? 'This year · $year' : 'Year $year');
        return (start, end, short, title);

      case BudgetCadence.custom:
        final step = config.customPeriodDays.clamp(1, 365);
        final start = baseDay.add(Duration(days: index * step));
        final end = start.add(Duration(days: step - 1));
        if (isArabic) {
          final short = 'ف${index + 1}';
          final title = index == 0
              ? 'الفترة الحالية ($step يوم)'
              : 'الفترة ${index + 1} · ${start.day} ${_monthsShortAr[start.month - 1]}';
          return (start, end, short, title);
        }
        final short = 'P${index + 1}';
        final title = index == 0
            ? 'Current ${step}d cycle'
            : 'Cycle ${index + 1} · ${_monthsShort[start.month - 1]} ${start.day}';
        return (start, end, short, title);
    }
  }
}

/// Formats numeric coin amounts cleanly (e.g. `50`, `25.5`, `180`).
String formatCoins(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(value * 10 == (value * 10).roundToDouble() ? 1 : 2);
}
