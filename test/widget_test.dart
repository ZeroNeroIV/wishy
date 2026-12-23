import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:wishy/main.dart';
import 'package:wishy/services/wishy_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets(
      'Wishy renders Home, navigates all 4 sculpted dock tabs, and opens New Wish sheet',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = WishyController(enableMcpAutoStart: false);
    await controller.initialize();

    await tester.pumpWidget(WishyApp(controller: controller));
    // Home uses an infinitely floating Wish Coin animation, so advance fixed frames
    await tester.pump(const Duration(milliseconds: 450));

    // Home screen renders hero budget and seeded wishes
    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Studio headphones'), findsOneWidget);

    // Switch to Wishes tab via sculpted floating dock
    await tester.tap(find.text('Wishes'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Your wishes'), findsOneWidget);

    // Switch to Plan tab
    await tester.tap(find.text('Plan'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Your wish plan'), findsOneWidget);

    // Switch to You & MCP tab
    await tester.tap(find.text('You'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Built-in MCP Server'), findsOneWidget);

    // Return to Home and tap floating + FAB
    await tester.tap(find.text('Home'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byTooltip('Add a new wish'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('New wish'), findsOneWidget);

    // Verify Dark Theme renders cleanly with zero layout errors
    Navigator.of(tester.element(find.text('New wish'))).pop();
    await tester.pump(const Duration(milliseconds: 350));
    controller.setThemeMode(ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Coming up'), findsOneWidget);

    controller.dispose();
  });
}
