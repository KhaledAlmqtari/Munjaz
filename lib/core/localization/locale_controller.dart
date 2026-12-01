import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../storage/local_preferences.dart';

class LocaleController extends GetxController {
  final isArabic = true.obs;

  Locale get currentLocale => isArabic.value ? const Locale('ar', 'SA') : const Locale('en', 'US');

  @override
  void onInit() {
    super.onInit();
    final saved = LocalPreferences.getString('app_locale');
    if (saved == 'en') {
      isArabic.value = false;
    } else {
      isArabic.value = true;
    }
  }

  void setLocale(String langCode) {
    isArabic.value = (langCode == 'ar');
    LocalPreferences.setString('app_locale', langCode);
    Get.updateLocale(currentLocale);
  }

  void toggleLocale() {
    setLocale(isArabic.value ? 'en' : 'ar');
  }
}
