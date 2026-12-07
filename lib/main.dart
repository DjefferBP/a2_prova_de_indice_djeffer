import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'controllers/app_controller.dart';
import 'controllers/app_scope.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(SmartCityTrafficApp(controller: AppController()));
}

class SmartCityTrafficApp extends StatelessWidget {
  final AppController controller;

  const SmartCityTrafficApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: 'Smart City Traffic',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}
