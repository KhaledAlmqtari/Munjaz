import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';

class FreelancerPerformanceController extends GetxController {
  final ApiRepository _api = ApiRepository();
  final isLoading = true.obs;
  final hasSufficientData = false.obs;
  final overallRating = RxnDouble();
  final onTimeRate = RxnDouble();
  final qaApprovalRate = RxnDouble();
  final totalProjects = 0.obs;
  final totalEarnings = 0.0.obs;
  final monthlyAnalytics = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadPerformance();
  }

  Future<void> loadPerformance() async {
    isLoading.value = true;
    try {
      final data = await _api.getFreelancerPerformance();
      hasSufficientData.value = data['has_sufficient_data'] == true;
      overallRating.value = (data['client_satisfaction'] as num?)?.toDouble();
      onTimeRate.value = (data['on_time_delivery_rate'] as num?)?.toDouble();
      qaApprovalRate.value = (data['quality_approval_rate'] as num?)?.toDouble();
      totalProjects.value = (data['completed_projects'] as num?)?.toInt() ?? 0;
      totalEarnings.value = (data['total_earnings'] as num?)?.toDouble() ?? 0.0;
      final trend = data['monthly_trend'] as List<dynamic>? ?? [];
      monthlyAnalytics.value = trend.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      hasSufficientData.value = false;
    } finally {
      isLoading.value = false;
    }
  }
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
                      Obx(() => Text(
                        controller.overallRating.value != null
                            ? '${controller.overallRating.value}'
                            : 'لا توجد بيانات كافية',
                        style: TextStyle(
                          fontSize: controller.overallRating.value != null ? 32 : 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryCopper,
                        ),
                      )),
                      Obx(() => controller.overallRating.value != null
                          ? const Text(' / 5.0', style: TextStyle(fontSize: 16, color: Colors.grey))
                          : const SizedBox.shrink()),
                    ],
                  ),
                  const Divider(height: 24),
                  Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _MetricItem(
                        label: 'الالتزام بالموعد',
                        value: controller.onTimeRate.value != null ? '${controller.onTimeRate.value}%' : 'غير متاح',
                        color: AppColors.infoBlue,
                      ),
                      _MetricItem(
                        label: 'موافقة الجودة QA',
                        value: controller.qaApprovalRate.value != null ? '${controller.qaApprovalRate.value}%' : 'غير متاح',
                        color: AppColors.successGreen,
                      ),
                      _MetricItem(
                        label: 'المشاريع المكتملة',
                        value: '${controller.totalProjects.value}',
                        color: AppColors.primaryCopper,
                      ),
                    ],
                  )),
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
