import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_controller.dart';
import 'routes/app_pages.dart';

class MunjizApp extends StatelessWidget {
  const MunjizApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() {
      return GetMaterialApp(
        title: 'مُنجز MUNJIZ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode,
        locale: const Locale('ar', 'SA'),
        fallbackLocale: const Locale('ar', 'SA'),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
        defaultTransition: Transition.rightToLeftWithFade,
        transitionDuration: const Duration(milliseconds: 320),
        defaultGlobalState: true,
      );
    });
  }
}
