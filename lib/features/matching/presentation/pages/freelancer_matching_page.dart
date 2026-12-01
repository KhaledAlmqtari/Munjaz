import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/matching_controller.dart';

class FreelancerMatchingPage extends GetView<MatchingController> {
  const FreelancerMatchingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'ترشيح ومطابقة المستقلين',
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري تشغيل خوارزمية المطابقة الذكية 40/20/15/15/10...');
        }
        if (controller.hasError.value) {
          return AppErrorView(
            message: controller.errorMessage.value,
            onRetry: controller.runMatching,
          );
        }

        if (controller.matches.isEmpty) {
          return const AppEmptyView(
            title: 'لا يوجد مستقلين متطابقين حالياً',
            message: 'لم يتم العثور على مستقلين متاحين بمهارات مطابقة لهذا المشروع',
          );
        }

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // AI Matching explanation banner
            AppCard(
              glow: true,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.aiPurple.withAlpha(25),
                      borderRadius: AppRadii.md,
                    ),
                    child: const Icon(Icons.psychology_outlined, color: AppColors.aiPurple, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('خوارزمية المطابقة الذكية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          'تعتمد النتيجة على: المهارات (40%)، الخبرة (20%)، التقييم (15%)، الالتزام بالمواعيد (15%)، الجاهزية (10%).',
                          style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Text(
              'أفضل المرشحين (${controller.matches.length})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.sm),

            ...controller.matches.map((item) {
              final score = (item.overallScore * 100).round();
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppCard(
                  onTap: () => controller.viewFreelancerDetails(item),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.primaryCopper.withAlpha(30),
                            child: Text(
                              item.freelancerName.isNotEmpty ? item.freelancerName[0] : 'U',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryCopper, fontSize: 18),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        item.freelancerName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    const Icon(Icons.verified, size: 16, color: AppColors.infoBlue),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.star, size: 14, color: AppColors.warningAmber),
                                        const SizedBox(width: 2),
                                        Flexible(
                                          child: Text(
                                            '${item.rating} (18 مشروع)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text('${item.hourlyRate.toStringAsFixed(0)} \$/ساعة', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Match badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: score >= 80 ? AppColors.successGreen.withAlpha(25) : AppColors.primaryCopper.withAlpha(25),
                              borderRadius: AppRadii.full,
                              border: Border.all(
                                color: score >= 80 ? AppColors.successGreen : AppColors.primaryCopper,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '$score%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: score >= 80 ? AppColors.successGreen : AppColors.primaryCopper,
                                  ),
                                ),
                                const Text('توافق', style: TextStyle(fontSize: 9, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Match breakdown bars
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _ScorePill(label: 'المهارات', value: '${(item.skillsScore * 100).round()}%'),
                          _ScorePill(label: 'الخبرة', value: '${(item.experienceScore * 100).round()}%'),
                          _ScorePill(label: 'المواعيد', value: '${(item.timelinessScore * 100).round()}%'),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),

                      // AI rationale
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xs + 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(40),
                          borderRadius: AppRadii.xs,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome, size: 14, color: AppColors.aiPurple),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                item.rationale,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // حالة توفر المستقل (قيد الخدمة / مشغول)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: item.isAvailable
                              ? AppColors.successGreen.withAlpha(20)
                              : AppColors.warningAmber.withAlpha(20),
                          borderRadius: AppRadii.sm,
                          border: Border.all(
                            color: item.isAvailable
                                ? AppColors.successGreen.withAlpha(80)
                                : AppColors.warningAmber.withAlpha(80),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: item.isAvailable ? AppColors.successGreen : AppColors.warningAmber,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                item.isAvailable
                                    ? 'قيد الخدمة • متاح للعمل الآن'
                                    : 'خارج الخدمة حالياً • مشغول بمشروع آخر',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: item.isAvailable ? AppColors.successGreen : AppColors.warningAmber,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'عرض الملف الكامل',
                              type: ButtonType.secondary,
                              onPressed: () => controller.viewFreelancerDetails(item),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              text: 'إرسال دعوة عمل',
                              type: ButtonType.primary,
                              icon: Icons.send_rounded,
                              onPressed: () => controller.sendInvitation(item.freelancerId),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}

class _ScorePill extends StatelessWidget {
  final String label;
  final String value;

  const _ScorePill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: AppRadii.xs,
        border: Border.all(color: Colors.grey.withAlpha(30)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),
    );
  }
}
