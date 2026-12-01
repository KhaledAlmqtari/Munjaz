// ============================================================
// project_plan_page.dart
// صفحة عرض خطة المشروع والمراحل والمهام
// تستخدم PlanPhaseModel المُعرَّف في planning_controller.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/munjiz_bottom_nav_bar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/planning_controller.dart';

/// صفحة خطة المشروع التفصيلية مع المراحل والمهام
class ProjectPlanPage extends GetView<ProjectPlanController> {
  const ProjectPlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('خطة المشروع والمراحل (Project Plan)'),
      ),
      bottomNavigationBar: const MunjizBottomNavBar(),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingView(message: 'جاري تحميل مراحل ومهام الخطة...');
          }

          if (controller.phases.isEmpty) {
            return const Center(child: Text('لا توجد مراحل في هذا المشروع حالياً.'));
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'خطة التنفيذ التفصيلية',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${controller.phases.length} مراحل',
                      style: TextStyle(fontWeight: FontWeight.w700, color: primaryCopper),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Expanded(
                  child: ListView.separated(
                    itemCount: controller.phases.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (ctx, idx) {
                      // ✅ استخدام PlanPhaseModel مباشرة (وليس Map)
                      final phase = controller.phases[idx];

                      return AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // رأس المرحلة
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: phase.isCompleted ? AppColors.successGreen : primaryCopper,
                                  child: phase.isCompleted
                                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                                      : Text(
                                          '${idx + 1}',
                                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    phase.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                    ),
                                  ),
                                ),
                                StatusChip(
                                  label: '${phase.durationDays} أيام',
                                  type: phase.isCompleted ? StatusChipType.success : StatusChipType.olive,
                                ),
                              ],
                            ),
                            const Divider(height: 24),

                            // قائمة المهام
                            ...phase.tasks.map((task) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    task.status == 'COMPLETED'
                                        ? Icons.check_circle
                                        : task.status == 'IN_PROGRESS'
                                            ? Icons.play_circle_outline
                                            : Icons.radio_button_unchecked,
                                    size: 16,
                                    color: task.status == 'COMPLETED'
                                        ? AppColors.successGreen
                                        : task.status == 'IN_PROGRESS'
                                            ? primaryCopper
                                            : Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          task.title,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                          ),
                                        ),
                                        Text(
                                          'الأولوية: ${task.priority}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${task.estimatedHours}h',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 14),
                AppButton(
                  text: 'الانتقال إلى تقديرات التكلفة والمدة',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: controller.proceedToEstimation,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
