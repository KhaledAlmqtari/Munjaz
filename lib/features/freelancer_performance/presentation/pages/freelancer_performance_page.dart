import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';

class FreelancerPerformanceController extends GetxController {
  final overallRating = 4.9.obs;
  final onTimeRate = 97.obs;
  final qaApprovalRate = 94.obs;
  final totalProjects = 14.obs;
  final totalEarnings = 4850.0.obs;

  final monthlyAnalytics = [
    {'month': 'يناير', 'earnings': 850, 'projects': 2},
    {'month': 'فبراير', 'earnings': 1200, 'projects': 3},
    {'month': 'مارس', 'earnings': 1400, 'projects': 4},
    {'month': 'أبريل', 'earnings': 1400, 'projects': 5},
  ].obs;
}

class FreelancerPerformanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FreelancerPerformanceController>(() => FreelancerPerformanceController());
  }
}

class FreelancerPerformancePage extends GetView<FreelancerPerformanceController> {
  const FreelancerPerformancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'مؤشرات الأداء وجودة العمل',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KPI Overview Card
            AppCard(
              glow: true,
              child: Column(
                children: [
                  const Text('مؤشر التقييم العام للمستقل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: AppColors.warningAmber, size: 28),
                      const SizedBox(width: 6),
                      Text('${controller.overallRating.value}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryCopper)),
                      const Text(' / 5.0', style: TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MetricItem(label: 'الالتزام بالموعد', value: '${controller.onTimeRate.value}%', color: AppColors.infoBlue),
                      _MetricItem(label: 'موافقة الجودة QA', value: '${controller.qaApprovalRate.value}%', color: AppColors.successGreen),
                      _MetricItem(label: 'المشاريع الناجحة', value: '${controller.totalProjects.value}', color: AppColors.primaryCopper),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // AI Quality Agent Feedback
            const Text('تقييم وكيل فحص الجودة الذكي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.psychology, color: AppColors.aiPurple, size: 20),
                      SizedBox(width: AppSpacing.xs),
                      Text('تحليل الكفاءة البرمجية والمعمارية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'أظهرت مخرجاتك الهندسية الأخيرة التزاماً عالياً بمبادئ Clean Architecture وتوثيق الـ APIs، مع معدل تغطية متطلبات بلغ 94%، مما يضعك ضمن أفضل 5% من مطوري المنصة.',
                    style: TextStyle(fontSize: 12, height: 1.5, color: Theme.of(context).textTheme.bodySmall?.color),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Monthly Earnings & Projects
            const Text('العائدات وإحصائيات التسليم', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Column(
                children: controller.monthlyAnalytics.map((m) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Text(m['month'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const Spacer(),
                        Text('${m['projects']} مشاريع', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(width: AppSpacing.lg),
                        Text('${m['earnings']} \$', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryCopper)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
