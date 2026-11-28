import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../storage/local_preferences.dart';

class ThemeController extends GetxController {
  final isDarkMode = false.obs;

  ThemeMode get themeMode => isDarkMode.value ? ThemeMode.dark : ThemeMode.light;

  @override
  void onInit() {
    super.onInit();
    final saved = LocalPreferences.getBool('is_dark_mode');
    if (saved != null) {
      isDarkMode.value = saved;
    }
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    LocalPreferences.setBool('is_dark_mode', isDarkMode.value);
  }
}
