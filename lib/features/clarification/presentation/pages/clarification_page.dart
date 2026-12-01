import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/munjiz_bottom_nav_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/clarification_controller.dart';

class ClarificationPage extends GetView<ClarificationController> {
  const ClarificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('استيضاح متطلبات المشروع'),
      ),
      bottomNavigationBar: const MunjizBottomNavBar(),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingView(message: 'جاري استخراج الأسئلة التوضيحية...');
          }

          if (controller.questions.isEmpty) {
            return EmptyStateView(
              title: 'لا توجد أسئلة معلقة',
              message: 'فكرة المشروع مكتملة بشكل كافٍ للانتقال إلى مساحة الوكلاء.',
              buttonText: 'الانتقال إلى الوكلاء',
              onButtonPressed: controller.submitAnswers,
            );
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.help_outline_rounded, color: isDark ? AppColors.warningDark : AppColors.warningLight),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'أسئلة وكيل المتطلبات لسد الفجوات',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'أجب عن الأسئلة التالية لمساعدة وكيل التخطيط في تقسيم المهام والتقدير بدقة.',
                  style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                ),
                const SizedBox(height: 18),

                Expanded(
                  child: ListView.separated(
                    itemCount: controller.questions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (ctx, idx) {
                      final q = controller.questions[idx];
                      final qId = q['id'];
                      final options = (q['options'] as List<dynamic>?) ?? [];

                      return AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: primaryCopper.withValues(alpha: 0.15),
                                  child: Text('${idx + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryCopper)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    q['question'] ?? '',
                                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Options
                            Obx(() {
                              final currentAns = controller.answers[qId];
                              return Column(
                                children: options.map((opt) {
                                  final isOpt = currentAns == opt.toString();
                                  return GestureDetector(
                                    onTap: () => controller.setAnswer(qId, opt.toString()),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: isOpt ? primaryCopper : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                          width: isOpt ? 2 : 1,
                                        ),
                                        color: isOpt ? primaryCopper.withValues(alpha: 0.1) : Colors.transparent,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isOpt ? Icons.radio_button_checked : Icons.radio_button_off,
                                            color: isOpt ? primaryCopper : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(child: Text(opt.toString(), style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary))),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),
                AppButton(
                  text: 'حفظ ومتابعة إلى مساحة الوكلاء',
                  icon: Icons.check_rounded,
                  onPressed: controller.submitAnswers,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
