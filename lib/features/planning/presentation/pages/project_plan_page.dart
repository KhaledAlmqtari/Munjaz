import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/planning_controller.dart';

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
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingView(message: 'جاري تحميل مراحل ومهام الخطة...');
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'خطة التنفيذ التفصيلية',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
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
                      final phase = controller.phases[idx];
                      final tasks = (phase['tasks'] as List<dynamic>?) ?? [];

                      return AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: primaryCopper,
                                  child: Text('${phase['order']}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    phase['title'] ?? '',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                                  ),
                                ),
                                StatusChip(label: '${phase['estimated_days']} أيام', type: StatusChipType.olive),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              phase['description'] ?? '',
                              style: TextStyle(fontSize: 12.5, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                            ),
                            const Divider(height: 24),
                            // Tasks
                            ...tasks.map((t) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.check_circle_outline, size: 16, color: primaryCopper),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(t['title'] ?? '', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                                        if (t['deliverable'] != null)
                                          Text('المخرج: ${t['deliverable']}', style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                                      ],
                                    ),
                                  ),
                                  Text('${t['estimated_hours']}h', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey)),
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
