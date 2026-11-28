import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/status_chip.dart';

class AgentMonitoringController extends GetxController {
  final agentRuns = <Map<String, dynamic>>[
    {
      'agent': 'RequirementsAgent',
      'role': 'استخراج وتحليل المتطلبات وتوليد الأسئلة',
      'last_run': 'منذ دقيقتين',
      'status': 'SUCCESS',
      'duration_ms': 420,
      'verdict': 'VALIDATED',
    },
    {
      'agent': 'PlanningAgent',
      'role': 'توليد المراحل والمهام الهندسية ومخطط WBS',
      'last_run': 'منذ 5 دقائق',
      'status': 'SUCCESS',
      'duration_ms': 580,
      'verdict': 'GENERATED',
    },
    {
      'agent': 'EstimationAgent',
      'role': 'حساب التكلفة والساعات بدقة رياضية حتمية',
      'last_run': 'منذ 10 دقائق',
      'status': 'SUCCESS',
      'duration_ms': 110,
      'verdict': 'CALCULATED',
    },
    {
      'agent': 'MatchingAgent',
      'role': 'مطابقة وترشيح المستقلين بنسبة 40/20/15/15/10',
      'last_run': 'منذ 15 دقيقة',
      'status': 'SUCCESS',
      'duration_ms': 330,
      'verdict': 'RANKED',
    },
    {
      'agent': 'QualityAgent',
      'role': 'فحص المخرجات والتحقق من التغطية (>80%)',
      'last_run': 'منذ 20 دقيقة',
      'status': 'SUCCESS',
      'duration_ms': 620,
      'verdict': 'PASS (94%)',
    },
  ].obs;

  void rerunAgent(String agentName) {
    Get.snackbar('إعادة التشغيل', 'جاري إعادة تشغيل الوكيل $agentName وتحليل البيانات...');
  }
}

class AgentMonitoringBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AgentMonitoringController>(() => AgentMonitoringController());
  }
}

class AgentMonitoringPage extends GetView<AgentMonitoringController> {
  const AgentMonitoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'مراقبة أداء وكلاء الـ AI',
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            glow: true,
            child: Row(
              children: [
                const Icon(Icons.hub_outlined, color: AppColors.aiPurple, size: 28),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI Multi-Agent Pipeline', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        'مراقبة لحظية لخط إنتاج وكلاء مُنجز الخمسة مع زمن الاستجابة ونسب النجاح والتحقق الرياضي.',
                        style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          const Text('حالة الوكلاء وسجل التشغيل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: AppSpacing.sm),

          ...controller.agentRuns.map((run) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_awesome, size: 16, color: AppColors.aiPurple),
                            const SizedBox(width: AppSpacing.xs),
                            Text(run['agent'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ],
                        ),
                        StatusChip(
                          label: run['status'],
                          backgroundColor: AppColors.successGreen.withAlpha(25),
                          textColor: AppColors.successGreen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(run['role'], style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xs + 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: AppRadii.xs,
                        border: Border.all(color: Colors.grey.withAlpha(30)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('النتيجة: ${run['verdict']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryCopper)),
                          Text('زمن المعالجة: ${run['duration_ms']} ms', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(run['last_run'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.refresh, size: 14),
                        label: const Text('إعادة التشغيل اليدوي', style: TextStyle(fontSize: 11)),
                        onPressed: () => controller.rerunAgent(run['agent']),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
