import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/munjiz_bottom_nav_bar.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/analysis_report_controller.dart';

class AnalysisReportPage extends GetView<AnalysisReportController> {
  const AnalysisReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('تقرير تحليل المتطلبات'),
      ),
      bottomNavigationBar: const MunjizBottomNavBar(),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingView(message: 'جاري استرجاع المتطلبات المحللة...');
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
                        'المتطلبات المستخرجة بالذكاء الاصطناعي',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(label: 'نسخة معتمدة', type: StatusChipType.copper),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'راجع المتطلبات المستخرجة قبل اعتمادها للبدء في خطة التنفيذ والتقدير المالي.',
                  style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: ListView.separated(
                    itemCount: controller.requirements.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, idx) {
                      final req = controller.requirements[idx];
                      final isCritical = req['is_critical'] == true;

                      return AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      req['code'] ?? 'REQ',
                                      style: TextStyle(fontWeight: FontWeight.w900, color: primaryCopper, fontSize: 13),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusChip(
                                      label: req['type'] == 'functional' ? 'وظيفي' : 'غير وظيفي',
                                      type: req['type'] == 'functional' ? StatusChipType.blue : StatusChipType.olive,
                                    ),
                                  ],
                                ),
                                if (isCritical)
                                  const StatusChip(label: 'حرج', type: StatusChipType.error),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              req['title'] ?? '',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              req['description'] ?? '',
                              style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, height: 1.4),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),
                Obx(() => AppButton(
                  text: 'اعتماد المتطلبات وبدء التخطيط والتقدير',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: controller.isApproving.value,
                  onPressed: controller.approveAndProceed,
                )),
              ],
            ),
          );
        }),
      ),
    );
  }
}
