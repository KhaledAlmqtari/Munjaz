import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/estimation_controller.dart';

class EstimationPage extends GetView<EstimationController> {
  const EstimationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'تقدير التكلفة والمدة الذكي',
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري حساب التقديرات الهندسية والمالية...');
        }
        if (controller.hasError.value) {
          return AppErrorView(
            message: controller.errorMessage.value,
            onRetry: controller.fetchEstimates,
          );
        }

        final est = controller.estimate.value;
        if (est == null) {
          return const AppEmptyView(title: 'لا يوجد تقدير', message: 'لم يتم إنشاء تقديرات لهذا المشروع بعد');
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall summary card
              AppCard(
                glow: true,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text('التقدير الإجمالي للمشروع', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(
                          label: 'دقة عالية 92%',
                          backgroundColor: AppColors.primaryCopper.withAlpha(30),
                          textColor: AppColors.primaryCopper,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryBox(
                            title: 'التكلفة الإجمالية',
                            value: '${est.totalCost.toStringAsFixed(0)} \$',
                            subtitle: 'حد أدنى: ${est.minCost.toStringAsFixed(0)} \$',
                            icon: Icons.account_balance_wallet_outlined,
                            accentColor: AppColors.primaryCopper,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _SummaryBox(
                            title: 'المدة المقدرة',
                            value: '${est.totalHours} ساعة',
                            subtitle: '${est.totalDays} يوم عمل تقريباً',
                            icon: Icons.timer_outlined,
                            accentColor: AppColors.infoBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.warningAmber.withAlpha(25),
                        borderRadius: AppRadii.sm,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shield_outlined, size: 20, color: AppColors.warningAmber),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              'نسبة المخاطر واحتياطي الطوارئ: ${est.contingencyPercent}% مشمولة ضمن التقدير',
                              style: const TextStyle(fontSize: 12, color: AppColors.warningAmber),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Cost Breakdown
              const Text('تفاصيل التكلفة وساعات العمل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  children: [
                    _BreakdownRow(
                      title: 'تطوير الواجهات والـ Frontend',
                      hours: '${(est.totalHours * 0.45).round()} ساعة',
                      cost: '${(est.totalCost * 0.45).toStringAsFixed(0)} \$',
                      color: AppColors.primaryCopper,
                    ),
                    const Divider(height: 16),
                    _BreakdownRow(
                      title: 'تطوير الخوادم وقواعد البيانات Backend',
                      hours: '${(est.totalHours * 0.35).round()} ساعة',
                      cost: '${(est.totalCost * 0.35).toStringAsFixed(0)} \$',
                      color: AppColors.infoBlue,
                    ),
                    const Divider(height: 16),
                    _BreakdownRow(
                      title: 'فحص الجودة واختبارات الأمان QA',
                      hours: '${(est.totalHours * 0.20).round()} ساعة',
                      cost: '${(est.totalCost * 0.20).toStringAsFixed(0)} \$',
                      color: AppColors.oliveGreen,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Recommendations by AI
              const Text('ملاحظات وكيل التقدير الذكي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.auto_awesome, color: AppColors.aiPurple, size: 18),
                        SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text('تحليل الميزانية وجدوى المشروع', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'تم اعتماد خوارزمية التقدير الحسابية الدقيقة بناءً على حجم المتطلبات وعدد الشاشات والواجهات البرمجية. نوصي بتقسيم الميزانية على 3 مراحل تسليم رئيسية لضمان مراقبة الجودة قبل اعتماد كل دفعة.',
                      style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Navigation action
              AppButton(
                text: 'الموافقة والانتقال إلى مطابقة المستقلين',
                icon: Icons.person_search_outlined,
                onPressed: () {
                  controller.goToMatching();
                },
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      }),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const _SummaryBox({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accentColor.withAlpha(20),
        borderRadius: AppRadii.md,
        border: Border.all(color: accentColor.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor, size: 22),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: accentColor)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String title;
  final String hours;
  final String cost;
  final Color color;

  const _BreakdownRow({
    required this.title,
    required this.hours,
    required this.cost,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ),
        Text(hours, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(width: AppSpacing.md),
        Text(cost, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
