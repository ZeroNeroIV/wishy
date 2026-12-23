import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
        return MaterialApp(
          title: 'Wishy',
          debugShowCheckedModeBanner: false,
          theme: WishyTheme.light(),
          darkTheme: WishyTheme.dark(),
          themeMode: controller.themeMode,
          home: WishyShell(controller: controller),
        );
      },
    );
  }
}
