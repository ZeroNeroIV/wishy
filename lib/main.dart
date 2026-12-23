import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/wishy_strings.dart';
import 'screens/onboarding_screen.dart';
import 'screens/wishy_shell.dart';
import 'services/wishy_controller.dart';
import 'theme/wishy_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  final controller = WishyController();
  await controller.initialize();
  runApp(WishyApp(controller: controller));
}

class WishyApp extends StatelessWidget {
  const WishyApp({super.key, required this.controller});
  final WishyController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final effectiveLocale =
            controller.locale ?? PlatformDispatcher.instance.locale;
        final isArabic = effectiveLocale.languageCode == 'ar';

        return MaterialApp(
          onGenerateTitle: (ctx) => ctx.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          locale: controller.locale,
          supportedLocales: WishyStrings.supportedLocales,
          localizationsDelegates: const [
            WishyStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: WishyTheme.light(isArabic: isArabic),
          darkTheme: WishyTheme.dark(isArabic: isArabic),
          themeMode: controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: controller.onboardingCompleted
                ? WishyShell(
                    key: const ValueKey('wishy_shell'),
                    controller: controller,
                  )
                : OnboardingScreen(
                    key: const ValueKey('wishy_onboarding'),
                    controller: controller,
                  ),
          ),
        );
      },
    );
  }
}
