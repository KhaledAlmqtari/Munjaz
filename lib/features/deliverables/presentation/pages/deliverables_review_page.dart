import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/deliverables_controller.dart';

class DeliverablesReviewPage extends GetView<DeliverableReviewController> {
  const DeliverablesReviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'فحص ومراجعة المخرجات',
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري فحص المخرجات وتقارير الجودة...');
        }
        if (controller.hasError.value) {
          return AppErrorView(message: controller.errorMessage.value, onRetry: controller.fetchDeliverables);
        }

        if (controller.deliverables.isEmpty) {
          return const AppEmptyView(
            title: 'لا توجد مخرجات بانتظار المراجعة',
            message: 'سيتم إشعارك فور رفع المستقل لأي مرحلة أو تسليم جديد',
          );
        }

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // AI Quality Inspector Banner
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
                    child: const Icon(Icons.verified_user_outlined, color: AppColors.aiPurple, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('وكيل فحص الجودة الذكي QA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          'تخضع جميع المخرجات لفحص آلي وفق المعايير الثلاثة: المطابقة (Coverage >= 80%)، سلامة الكود، وخلو المتطلبات من العيوب.',
                          style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            Text('المخرجات المرفوعة (${controller.deliverables.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.sm),

            ...controller.deliverables.map((item) {
              final isPassed = item.qualityVerdict == 'PASS';

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ),
                          StatusChip(
                            label: item.statusArabic,
                            backgroundColor: item.statusColor.withAlpha(25),
                            textColor: item.statusColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(item.description, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                      const SizedBox(height: AppSpacing.md),

                      // Deliverable artifact link
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: AppRadii.sm,
                          border: Border.all(color: Colors.grey.withAlpha(30)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.attachment_rounded, size: 20, color: AppColors.primaryCopper),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(item.fileUrl, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                            ),
                            TextButton(
                              onPressed: () => controller.downloadDeliverable(item),
                              child: const Text('معاينة'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // AI Quality report block
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isPassed ? AppColors.successGreen.withAlpha(20) : AppColors.warningAmber.withAlpha(20),
                          borderRadius: AppRadii.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(isPassed ? Icons.check_circle : Icons.warning_amber_rounded, size: 16, color: isPassed ? AppColors.successGreen : AppColors.warningAmber),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          'تقرير فحص الجودة الآلي: ${item.qualityVerdict}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isPassed ? AppColors.successGreen : AppColors.warningAmber),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text('نسبة التغطية: ${(item.coverageScore * 100).round()}%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.qaNotes,
                              style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Decision actions
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              text: 'طلب تعديلات',
                              type: ButtonType.secondary,
                              icon: Icons.edit_note,
                              onPressed: () => _showRevisionDialog(context, item.id),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppButton(
                              text: 'اعتماد المخرج',
                              type: ButtonType.primary,
                              icon: Icons.check,
                              onPressed: () => controller.approveDeliverable(item.id),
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

  void _showRevisionDialog(BuildContext context, String deliverableId) {
    final noteController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('طلب تعديل على المخرج'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('اذكر بوضوح الملاحظات والتعديلات المطلوبة من المستقل:'),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              controller: noteController,
              label: 'ملاحظات التعديل',
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.requestRevision(deliverableId, noteController.text.trim());
            },
            child: const Text('إرسال التعديلات'),
          ),
        ],
      ),
    );
  }
}
