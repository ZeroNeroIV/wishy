import 'wish_item.dart';

class ScheduledWish {
  const ScheduledWish({
    required this.wish,
    required this.targetPeriodIndex,
    required this.periodsNeeded,
    required this.reason,
    required this.isMultiPeriod,
  });

  final WishItem wish;
  final int targetPeriodIndex;
  final int periodsNeeded;
  final String reason;
  final bool isMultiPeriod;

  Map<String, dynamic> toJson() => {
        'wishId': wish.id,
        'title': wish.title,
        'price': wish.price,
        'priority': wish.priority.name,
        'category': wish.category.name,
        'targetPeriodIndex': targetPeriodIndex,
        'periodsNeeded': periodsNeeded,
        'isMultiPeriod': isMultiPeriod,
        'reason': reason,
      };
}

class PlannedPeriod {
  const PlannedPeriod({
    required this.index,
    required this.startDate,
    required this.endDate,
    required this.shortLabel,
    required this.title,
    required this.budgetCapacity,
    required this.startingBalance,
    required this.spentInPeriod,
    required this.endingBalance,
    required this.wishes,
    this.savingTowardWish,
  });

  final int index;
  final DateTime startDate;
  final DateTime endDate;
  final String shortLabel;
  final String title;
  final double budgetCapacity;
  final double startingBalance;
  final double spentInPeriod;
  final double endingBalance;
  final List<ScheduledWish> wishes;
  final WishItem? savingTowardWish;

  double get availableTotal => startingBalance + budgetCapacity;
  double get utilization => budgetCapacity <= 0
      ? 0
      : (spentInPeriod / availableTotal).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'index': index,
        'shortLabel': shortLabel,
        'title': title,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'budgetCapacity': budgetCapacity,
        'startingBalance': startingBalance,
        'spentInPeriod': spentInPeriod,
        'endingBalance': endingBalance,
        'savingToward': savingTowardWish?.title,
        'wishes': wishes.map((w) => w.toJson()).toList(),
      };
}

class PlanSchedule {
  const PlanSchedule({
    required this.periods,
    required this.allScheduled,
    required this.totalPlannedCost,
    required this.totalPeriodsRequired,
  });

  final List<PlannedPeriod> periods;
  final List<ScheduledWish> allScheduled;
  final double totalPlannedCost;
  final int totalPeriodsRequired;

  PlannedPeriod? get currentPeriod => periods.isEmpty ? null : periods.first;

  ScheduledWish? scheduleForWish(String wishId) {
    for (final item in allScheduled) {
      if (item.wish.id == wishId) return item;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'totalPlannedCost': totalPlannedCost,
        'totalPeriodsRequired': totalPeriodsRequired,
        'periods': periods.map((p) => p.toJson()).toList(),
      };
}
