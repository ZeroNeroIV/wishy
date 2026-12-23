import 'package:flutter_test/flutter_test.dart';
import 'package:wishy/models/budget_config.dart';
import 'package:wishy/models/wish_item.dart';
import 'package:wishy/services/wish_planner_service.dart';

void main() {
  const planner = WishPlannerService();
  final anchor = DateTime(2026, 7, 1);

  WishItem makeWish({
    required String id,
    required String title,
    required double price,
    WishPriority priority = WishPriority.medium,
  }) {
    return WishItem(
      id: id,
      title: title,
      description: '',
      price: price,
      priority: priority,
      category: WishCategory.general,
      createdAt: anchor,
    );
  }

  group('WishPlannerService', () {
    test('packs 25 + 10 + 5 coin wishes together into one 50-coin month', () {
      final schedule = planner.buildSchedule(
        wishes: [
          makeWish(id: '1', title: 'Item A', price: 25, priority: WishPriority.high),
          makeWish(id: '2', title: 'Item B', price: 10, priority: WishPriority.medium),
          makeWish(id: '3', title: 'Item C', price: 5, priority: WishPriority.low),
        ],
        config: const BudgetConfig(
          amountPerPeriod: 50,
          cadence: BudgetCadence.monthly,
        ),
        anchorDate: anchor,
      );

      expect(schedule.totalPeriodsRequired, 1);
      expect(schedule.periods.first.wishes.length, 3);
      expect(schedule.periods.first.spentInPeriod, 40);
      expect(schedule.periods.first.endingBalance, 10);
    });

    test('schedules a 100-coin wish across 2 months on a 50-coin monthly budget', () {
      final schedule = planner.buildSchedule(
        wishes: [
          makeWish(id: 'big', title: 'Big Wish', price: 100, priority: WishPriority.high),
        ],
        config: const BudgetConfig(
          amountPerPeriod: 50,
          cadence: BudgetCadence.monthly,
        ),
        anchorDate: anchor,
      );

      expect(schedule.totalPeriodsRequired, 2);
      expect(schedule.periods[0].wishes, isEmpty);
      expect(schedule.periods[0].savingTowardWish?.id, 'big');
      expect(schedule.periods[1].wishes.single.wish.id, 'big');
      expect(schedule.periods[1].wishes.single.periodsNeeded, 2);
      expect(schedule.periods[1].wishes.single.isMultiPeriod, isTrue);
    });

    test('schedules a 75-coin wish across 2 months with 25 coins leftover', () {
      final schedule = planner.buildSchedule(
        wishes: [
          makeWish(id: 'w75', title: 'Bike', price: 75, priority: WishPriority.high),
        ],
        config: const BudgetConfig(
          amountPerPeriod: 50,
          cadence: BudgetCadence.monthly,
        ),
        anchorDate: anchor,
      );

      expect(schedule.totalPeriodsRequired, 2);
      expect(schedule.periods[1].wishes.single.wish.id, 'w75');
      expect(schedule.periods[1].endingBalance, 25);
    });

    test('supports daily, weekly, yearly, and custom N-day cadences', () {
      final wish = makeWish(id: 'w1', title: 'Treat', price: 20);
      for (final cadence in BudgetCadence.values) {
        final schedule = planner.buildSchedule(
          wishes: [wish],
          config: BudgetConfig(
            amountPerPeriod: 10,
            cadence: cadence,
            customPeriodDays: 10,
          ),
          anchorDate: anchor,
        );
        expect(schedule.totalPeriodsRequired, 2);
        expect(schedule.periods[0].shortLabel, isNotEmpty);
        expect(schedule.periods[1].shortLabel, isNotEmpty);
      }
    });

    test('ignores already-acquired wishes when scheduling', () {
      final schedule = planner.buildSchedule(
        wishes: [
          makeWish(id: 'done', title: 'Done', price: 50).copyWith(isAcquired: true),
          makeWish(id: 'next', title: 'Next', price: 20),
        ],
        config: const BudgetConfig(amountPerPeriod: 50),
        anchorDate: anchor,
      );

      expect(schedule.allScheduled.length, 1);
      expect(schedule.allScheduled.single.wish.id, 'next');
    });

    test('produces Arabic period titles and plain-language reasons when isArabic is true', () {
      final schedule = planner.buildSchedule(
        wishes: [
          makeWish(id: 'big', title: 'رحلة', price: 100, priority: WishPriority.high),
        ],
        config: const BudgetConfig(
          amountPerPeriod: 50,
          cadence: BudgetCadence.monthly,
        ),
        anchorDate: anchor,
        isArabic: true,
      );

      expect(schedule.periods.first.shortLabel, 'يول');
      expect(schedule.periods.first.title, contains('هذا الشهر'));
      expect(schedule.periods[1].wishes.single.reason, contains('شهرين'));
    });
  });
}
