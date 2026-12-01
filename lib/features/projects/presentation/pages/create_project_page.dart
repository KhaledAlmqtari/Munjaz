import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/munjiz_bottom_nav_bar.dart';
import '../controllers/projects_controller.dart';

class CreateProjectPage extends GetView<CreateProjectController> {
  const CreateProjectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('إنشاء وتحديد فكرة المشروع'),
      ),
      bottomNavigationBar: const MunjizBottomNavBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Obx(() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Step Indicator (1 to 3)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _stepCircle(1, 'البيانات', controller.currentStep.value >= 1, primaryCopper, isDark),
                    _stepLine(controller.currentStep.value >= 2, primaryCopper, isDark),
                    _stepCircle(2, 'النطاق', controller.currentStep.value >= 2, primaryCopper, isDark),
                    _stepLine(controller.currentStep.value >= 3, primaryCopper, isDark),
                    _stepCircle(3, 'الميزانية والمدة', controller.currentStep.value >= 3, primaryCopper, isDark),
                  ],
                ),
                const SizedBox(height: 24),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (controller.currentStep.value == 1) ...[
                          Text('الخطوة 1: الفكرة والوصف الأولي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                          const SizedBox(height: 6),
                          Text('اكتب فكرة مشروعك باللغة الطبيعية دون قلق حول الصياغة التقنية.', style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: 'اسم أو عنوان المشروع',
                            hint: 'مثال: تطبيق إدارة عيادة طبية وحجز مواعيد',
                            controller: controller.titleController,
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: 'وصف الفكرة بالتفصيل',
                            hint: 'اشرح ما تريده من التطبيق، المشكلة التي يعالجها، والمستخدمين المستهدفين...',
                            controller: controller.descriptionController,
                            maxLines: 6,
                          ),
                        ] else if (controller.currentStep.value == 2) ...[
                          Text('الخطوة 2: المجال والنوع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                          const SizedBox(height: 16),
                          Text('مجال المشروع', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: controller.categories.map((cat) {
                              final isSelected = controller.selectedCategory.value == cat;
                              return ChoiceChip(
                                label: Text(cat),
                                selected: isSelected,
                                selectedColor: primaryCopper,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                                onSelected: (_) => controller.selectedCategory.value = cat,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                          Text('نوع المنصة والتنفيذ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: controller.projectTypes.map((type) {
                              final isSelected = controller.selectedProjectType.value == type;
                              return ChoiceChip(
                                label: Text(type),
                                selected: isSelected,
                                selectedColor: primaryCopper,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                                onSelected: (_) => controller.selectedProjectType.value = type,
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                          AppTextField(
                            label: 'ملاحظات أو قيود خاصة',
                            hint: 'أي شروط تفضلها (مثل استخدام Flutter, Clean Architecture)...',
                            controller: controller.notesController,
                            maxLines: 3,
                          ),
                        ] else ...[
                          Text('الخطوة 3: التقديرات والموعد المستهدف', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                          const SizedBox(height: 6),
                          Text('أدخل نطاق ميزانيتك المقترحة للمقارنة مع تقديرات وكيل التقدير.', style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                          const SizedBox(height: 24),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: AppTextField(
                                  label: 'الحد الأدنى للميزانية',
                                  hint: '3000',
                                  controller: controller.budgetMinController,
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: AppTextField(
                                  label: 'الحد الأقصى للميزانية',
                                  hint: '5000',
                                  controller: controller.budgetMaxController,
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: 'الموعد المستهدف للتسليم',
                            hint: 'YYYY-MM-DD',
                            controller: controller.deadlineController,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 14, bottom: 4),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (controller.currentStep.value > 1) ...[
                        Expanded(
                          child: AppButton(
                            text: 'السابق',
                            type: AppButtonType.secondary,
                            onPressed: controller.previousStep,
                          ),
                        ),
                        const SizedBox(width: 16),
                      ],
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          text: controller.currentStep.value == 3 ? 'تحليل بالذكاء الاصطناعي' : 'متابعة',
                          icon: controller.currentStep.value == 3 ? Icons.auto_awesome : null,
                          isLoading: controller.isLoading.value,
                          onPressed: controller.nextStep,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _stepCircle(int step, String title, bool active, Color color, bool isDark) {
    return Column(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: active ? color : (isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface),
          child: Text('$step', style: TextStyle(color: active ? Colors.white : Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 4),
        Text(title, style: TextStyle(fontSize: 10, color: active ? color : Colors.grey)),
      ],
    );
  }

  Widget _stepLine(bool active, Color color, bool isDark) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16, left: 4, right: 4),
        color: active ? color : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
    );
  }
}
