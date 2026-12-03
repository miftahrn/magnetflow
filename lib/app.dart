import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/settings_controller.dart';
import 'pages/main_shell.dart';

class MagnetFlowApp extends StatelessWidget {
  const MagnetFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    return Obx(
      () => GetMaterialApp(
        title: 'MagnetFlow Lite',
        debugShowCheckedModeBanner: false,
        themeMode: settings.isDark.value ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(useMaterial3: true),
        darkTheme: ThemeData.dark(useMaterial3: true),
        home: const MainShell(),
      ),
    );
  }
}
