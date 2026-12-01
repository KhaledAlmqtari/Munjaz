import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/opportunities_controller.dart';

class OpportunityDetailsPage extends GetView<OpportunitiesController> {
  const OpportunityDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final opp = (Get.arguments as Map<String, dynamic>?) ?? controller.selectedOpportunity.value ?? {};
    final score = ((opp['match_score'] ?? 0.85) * 100).round();
    final phases = (opp['phases'] as List<dynamic>?) ?? [];

    return ResponsiveScaffold(
      title: 'تفاصيل الفرصة وخطة العمل',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            AppCard(
              glow: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(opp['title'] ?? 'تفاصيل المشروع', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                      StatusChip(
                        label: '$score% تطابق ذكي',
                        backgroundColor: AppColors.aiPurple.withAlpha(25),
                        textColor: AppColors.aiPurple,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('العميل: ${opp['client_name'] ?? 'مكتوم للخصوصية'}', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _DetailItem(label: 'الميزانية المعتمدة', value: '${opp['budget'] ?? 0} \$'),
                      _DetailItem(label: 'المدة التقديرية', value: '${opp['estimated_days'] ?? 0} يوم'),
                      _DetailItem(label: 'طريقة الدفع', value: 'دفعات مرحلية'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Description
            const Text('نطاق العمل المطلوب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Text(
                opp['description'] ?? '',
                style: TextStyle(fontSize: 13, height: 1.5, color: Theme.of(context).textTheme.bodyMedium?.color),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Phases & Deliverables
            const Text('مراحل ومخرجات التسليم', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            ...phases.map((p) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.primaryCopper.withAlpha(20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, size: 16, color: AppColors.primaryCopper),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            Text('المدة: ${p['duration']} • ${p['tasks']} مهام هندسية', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.xl),

            // Action
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'الاعتذار',
                    icon: Icons.close_rounded,
                    type: ButtonType.secondary,
                    onPressed: () => controller.declineOpportunity(opp),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    text: 'قبول والالتزام بالخطة',
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: () => controller.applyForOpportunity(opp),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;

  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.primaryCopper)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
