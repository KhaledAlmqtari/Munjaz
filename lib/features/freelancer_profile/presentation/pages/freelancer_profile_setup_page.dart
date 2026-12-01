import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_scaffold.dart';

class FreelancerProfileSetupController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final titleController = TextEditingController();
  final bioController = TextEditingController();
  final hourlyRateController = TextEditingController();
  final yearsExpController = TextEditingController();

  final isAvailable = true.obs;
  final isLoading = false.obs;

  final allSkills = ['Flutter', 'Dart', 'FastAPI', 'PostgreSQL', 'GetX', 'Clean Architecture', 'AI Integration', 'Docker', 'Git', 'UI/UX'];
  final selectedSkills = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  void _loadLocalProfile() {
    titleController.text = LocalPreferences.getString('fl_headline') ?? 'مطور تطبيقات Flutter أول';
    bioController.text = LocalPreferences.getString('fl_bio') ?? 'خبرة في بناء تطبيقات الجوال والواجهات التفاعلية وتكامل الـ APIs.';
    hourlyRateController.text = LocalPreferences.getString('fl_rate') ?? '30';
    yearsExpController.text = LocalPreferences.getString('fl_years') ?? '4';
    isAvailable.value = LocalPreferences.getBool('fl_available') ?? true;
    final rawSkills = LocalPreferences.getString('fl_skills');
    if (rawSkills != null && rawSkills.isNotEmpty) {
      try {
        selectedSkills.value = List<String>.from(jsonDecode(rawSkills) as List);
      } catch (_) {}
    }
    if (selectedSkills.isEmpty) {
      selectedSkills.value = ['Flutter', 'Dart', 'GetX'];
    }
  }

  Future<void> loadProfile() async {
    isLoading.value = false;
    _loadLocalProfile();
    try {
      final data = await _api.getFreelancerProfile();
      if (data.isNotEmpty) {
        titleController.text = data['headline']?.toString() ?? titleController.text;
        bioController.text = data['bio']?.toString() ?? bioController.text;
        hourlyRateController.text = (data['rate_min'] ?? hourlyRateController.text).toString();
        yearsExpController.text = (data['experience_years'] ?? yearsExpController.text).toString();
        final avail = data['availability']?.toString() ?? 'متاح الآن';
        isAvailable.value = avail.contains('متاح') && !avail.contains('غير');
        final rawSkills = data['skills'] as List<dynamic>? ?? [];
        if (rawSkills.isNotEmpty) {
          selectedSkills.value = rawSkills.map((s) => s.toString()).toList();
        }
      }
    } catch (_) {
      // البيانات المحلية معروضة مسبقاً
    }
  }

  void toggleSkill(String skill) {
    if (selectedSkills.contains(skill)) {
      selectedSkills.remove(skill);
    } else {
      selectedSkills.add(skill);
    }
  }

  Future<void> saveProfile() async {
    if (titleController.text.trim().isEmpty || bioController.text.trim().isEmpty || selectedSkills.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال المسمى المهني والنبذة واختيار مهارة واحدة على الأقل');
      return;
    }
    isLoading.value = true;
    await LocalPreferences.setString('fl_headline', titleController.text.trim());
    await LocalPreferences.setString('fl_bio', bioController.text.trim());
    await LocalPreferences.setString('fl_rate', hourlyRateController.text.trim());
    await LocalPreferences.setString('fl_years', yearsExpController.text.trim());
    await LocalPreferences.setBool('fl_available', isAvailable.value);
    await LocalPreferences.setString('fl_skills', jsonEncode(selectedSkills.toList()));

    try {
      final rate = double.tryParse(hourlyRateController.text.trim()) ?? 25.0;
      await _api.updateFreelancerProfile({
        'headline': titleController.text.trim(),
        'bio': bioController.text.trim(),
        'rate_min': rate,
        'rate_max': rate + 15,
        'experience_years': double.tryParse(yearsExpController.text.trim()) ?? 3.0,
        'availability': isAvailable.value ? 'متاح الآن' : 'غير متاح حالياً',
        'skills': selectedSkills.toList(),
      });
    } catch (_) {
      // تم الحفظ محلياً بنجاح
    } finally {
      isLoading.value = false;
    }
    Get.snackbar('تم الحفظ ✓', 'تم تحديث الملف المهني بنجاح لتعزيز نتائج المطابقة');
  }
}

class FreelancerProfileSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FreelancerProfileSetupController>(() => FreelancerProfileSetupController());
  }
}

class FreelancerProfileSetupPage extends GetView<FreelancerProfileSetupController> {
  const FreelancerProfileSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'إعداد الملف المهني للمستقل',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              glow: true,
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.aiPurple, size: 28),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'الملف المهني المكتمل يزيد فرصة ترشيحك بالمشاريع بنسبة 40% وفق خوارزمية وكيل المطابقة الذكي.',
                      style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            AppTextField(
              controller: controller.titleController,
              label: 'المسمى الوظيفي والاحتراف',
              prefixIcon: Icons.badge_outlined,
            ),
            const SizedBox(height: AppSpacing.md),

            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: controller.hourlyRateController,
                    label: 'سعر الساعة (\$)',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.monetization_on_outlined,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    controller: controller.yearsExpController,
                    label: 'سنوات الخبرة',
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.history,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            AppTextField(
              controller: controller.bioController,
              label: 'النبذة التعريفية وسابقة الأعمال',
              maxLines: 4,
            ),
            const SizedBox(height: AppSpacing.md),

            Obx(() => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('جاهز ومتاح لاستقبال مشاريع فورية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: const Text('إيقاف الخيار يعني أنك مشغول حالياً ولن تظهر في نتائج التوصية الجديدة', style: TextStyle(fontSize: 11, color: Colors.grey)),
              value: controller.isAvailable.value,
              activeThumbColor: AppColors.primaryCopper,
              onChanged: (val) => controller.isAvailable.value = val,
            )),
            const SizedBox(height: AppSpacing.lg),

            const Text('المهارات والتقنيات (انقر للاختيار)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: AppSpacing.sm),
            Obx(() => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.allSkills.map((skill) {
                final isSelected = controller.selectedSkills.contains(skill);
                return FilterChip(
                  label: Text(skill),
                  selected: isSelected,
                  selectedColor: AppColors.primaryCopper.withAlpha(40),
                  checkmarkColor: AppColors.primaryCopper,
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.primaryCopper : null,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (_) => controller.toggleSkill(skill),
                );
              }).toList(),
            )),
            const SizedBox(height: AppSpacing.xl),

            Obx(() => AppButton(
              text: 'حفظ الملف المهني',
              isLoading: controller.isLoading.value,
              onPressed: controller.saveProfile,
            )),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
