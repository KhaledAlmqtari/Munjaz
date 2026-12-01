import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/opportunities_controller.dart';

class OpportunitiesPage extends GetView<OpportunitiesController> {
  const OpportunitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'فرص المشاريع المتاحة',
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري استعراض المشاريع المتطابقة مع مهاراتك...');
        }

        if (controller.opportunities.isEmpty) {
          return const AppEmptyView(
            title: 'لا توجد فرص متاحة حالياً',
            message: 'قم بتحديث مهاراتك في الملف المهني لزيادة فرص الترشيح',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: controller.opportunities.length,
          itemBuilder: (context, index) {
            final opp = controller.opportunities[index];
            final score = (((opp['match_score'] as num?) ?? 0.8) * 100).round();
            final skills = (opp['skills'] as List<dynamic>?) ?? [];

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppCard(
                onTap: () => controller.viewDetails(opp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opp['title'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                opp['client_name'] ?? '',
                                style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.aiPurple.withAlpha(25),
                            borderRadius: AppRadii.full,
                            border: Border.all(color: AppColors.aiPurple.withAlpha(80)),
                          ),
                          child: Text(
                            '$score% توافق',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.aiPurple),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    Text(
                      opp['description'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodyMedium?.color),
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: skills.map((s) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: AppRadii.xs,
                            border: Border.all(color: Colors.grey.withAlpha(40)),
                          ),
                          child: Text(s.toString(), style: const TextStyle(fontSize: 11)),
                        );
                      }).toList(),
                    ),
                    const Divider(height: 20),

                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.attach_money, size: 18, color: AppColors.primaryCopper),
                            Text('${opp['budget']} \$', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryCopper)),
                            const SizedBox(width: 12),
                            const Icon(Icons.timer_outlined, size: 15, color: Colors.grey),
                            const SizedBox(width: 2),
                            Text('${opp['estimated_days']} يوم', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryCopper,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          ),
                          onPressed: () => controller.viewDetails(opp),
                          child: const Text('التفاصيل والتقديم', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
