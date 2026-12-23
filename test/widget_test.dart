import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wishy/main.dart';
import 'package:wishy/models/budget_config.dart';
import 'package:wishy/models/wish_item.dart';
import 'package:wishy/services/wishy_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Future<void> pumpTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
  }

  testWidgets(
      'Fresh install starts with 4-step guided onboarding (no demo data) and builds user account',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = WishyController(enableMcpAutoStart: false);
    await controller.initialize();

    expect(controller.onboardingCompleted, isFalse);
    expect(controller.allWishes, isEmpty);

    await tester.pumpWidget(WishyApp(controller: controller));
    await pumpTransition(tester);

    // Step 1: Welcome & Profile
    expect(find.text('Build your Wishy space'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Alameen');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await pumpTransition(tester);

    // Step 2: Budget rhythm
    expect(find.text('Set your budget rhythm'), findsOneWidget);
    expect(find.text('Step 2 of 4'), findsOneWidget);
    await tester.tap(find.text('100'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await pumpTransition(tester);

    // Step 3: Add first real wish
    expect(find.text('Add your first wish'), findsOneWidget);
    final step3Fields = find.byType(TextField);
    await tester.enterText(step3Fields.at(0), 'Mechanical keyboard');
    await tester.enterText(step3Fields.at(1), '40');
    await tester.pump();
    expect(find.textContaining('Fits right now!'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await pumpTransition(tester);

    // Step 4: MCP overview & Finish
    expect(find.text('Connect AI agents via MCP'), findsOneWidget);
    expect(find.text('Alameen'), findsOneWidget);
    await tester.tap(find.text('Start planning with Wishy'));
    await pumpTransition(tester);

    // Lands directly in Home with the user's real account and wish
    expect(controller.onboardingCompleted, isTrue);
    expect(controller.budget.userName, 'Alameen');
    expect(controller.budget.amountPerPeriod, 100);
    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Mechanical keyboard'), findsOneWidget);

    controller.dispose();
  });

  testWidgets(
      'Completed user navigates all 4 sculpted dock tabs, opens New Wish sheet, and toggles Dark theme',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = WishyController(enableMcpAutoStart: false);
    await controller.initialize();
    await controller.completeOnboarding(
      userName: 'Alameen',
      budgetConfig: const BudgetConfig(amountPerPeriod: 50, userName: 'Alameen'),
      initialWishes: [
        WishItem(
          id: 'w_1',
          title: 'Studio headphones',
          description: 'Wireless over-ear',
          price: 25,
          priority: WishPriority.high,
          category: WishCategory.audio,
          createdAt: DateTime(2026, 7, 1),
        ),
      ],
      enableMcp: false,
    );

    await tester.pumpWidget(WishyApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Studio headphones'), findsOneWidget);

    await tester.tap(find.text('Wishes'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Your wishes'), findsOneWidget);

    await tester.tap(find.text('Plan'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Your wish plan'), findsOneWidget);

    await tester.tap(find.text('You'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Built-in MCP Server'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byTooltip('Add a new wish'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('New wish'), findsOneWidget);

    Navigator.of(tester.element(find.text('New wish'))).pop();
    await tester.pump(const Duration(milliseconds: 350));
    controller.setThemeMode(ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Coming up'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('Wishy switches cleanly to Arabic RTL across onboarding and all 4 tabs',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = WishyController(enableMcpAutoStart: false);
    await controller.initialize();

    await tester.pumpWidget(WishyApp(controller: controller));
    await pumpTransition(tester);

    // Toggle Arabic directly from onboarding Step 1
    await tester.tap(find.text('العربية'));
    await pumpTransition(tester);
    expect(
      Directionality.of(tester.element(find.text('لنبنِ مساحة أمنياتك'))),
      TextDirection.rtl,
    );

    // Complete onboarding programmatically and inspect RTL shell
    await controller.completeOnboarding(
      userName: 'أمين',
      budgetConfig: const BudgetConfig(amountPerPeriod: 50, userName: 'أمين'),
      enableMcp: false,
    );
    await pumpTransition(tester);

    expect(Directionality.of(tester.element(find.text('القادم قريباً'))),
        TextDirection.rtl);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الأمنيات'), findsOneWidget);
    expect(find.text('الخطة'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);

    await tester.tap(find.text('الأمنيات'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('أمنياتك'), findsOneWidget);

    await tester.tap(find.text('الخطة'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('خطة أمنياتك'), findsOneWidget);

    await tester.tap(find.text('حسابي'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('خادم MCP المدمج'), findsOneWidget);

    await tester.tap(find.text('الرئيسية'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byTooltip('إضافة أمنية جديدة'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('أمنية جديدة'), findsOneWidget);

    controller.dispose();
  });
}
