import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/project_workspace_controller.dart';

class ProjectWorkspacePage extends GetView<ProjectWorkspaceController> {
  const ProjectWorkspacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'مساحة العمل ومتابعة التنفيذ',
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري تحميل تفاصيل مساحة العمل...');
        }
        if (controller.hasError.value) {
          return AppErrorView(message: controller.errorMessage.value, onRetry: controller.fetchWorkspaceData);
        }

        final p = controller.project.value;
        if (p == null) {
          return const AppEmptyView(title: 'لا يوجد مشروع', message: 'لم يتم العثور على بيانات هذا المشروع');
        }

        return RefreshIndicator(
          onRefresh: () async => controller.fetchWorkspaceData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Project header card
                AppCard(
                  glow: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              p.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          StatusChip(
                            label: p.statusArabic,
                            backgroundColor: AppColors.primaryCopper.withAlpha(25),
                            textColor: AppColors.primaryCopper,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      LinearProgressIndicator(
                        value: controller.progressPercentage.value / 100,
                        backgroundColor: Colors.grey.withAlpha(40),
                        valueColor: const AlwaysStoppedAnimation(AppColors.primaryCopper),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('نسبة الإنجاز: ${controller.progressPercentage.value.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'المرحلة الحالية: ${controller.currentPhaseName.value}',
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Quick action strip
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'المحادثة الفورية',
                        icon: Icons.chat_outlined,
                        type: ButtonType.secondary,
                        onPressed: controller.goToChat,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        text: 'مراجعة المخرجات',
                        icon: Icons.fact_check_outlined,
                        type: ButtonType.primary,
                        onPressed: controller.goToDeliverables,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Assigned Freelancer banner
                const Text('المستقل المعين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primaryCopper.withAlpha(30),
                        child: const Text('أ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryCopper)),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(controller.freelancerName.value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text(controller.freelancerSpecialty.value, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chat_bubble_outline, color: AppColors.primaryCopper),
                        onPressed: controller.goToChat,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Phases & Tasks Tracker
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text('مراحل ومخرجات العمل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    Text('${controller.phases.length} مراحل', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),

                ...controller.phases.map((phase) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      child: Material(
                        color: Colors.transparent,
                        child: Theme(
                          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text(phase.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Text('المدة: ${phase.durationDays} يوم • ${phase.tasks.length} مهام', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          trailing: StatusChip(
                            label: phase.isCompleted ? 'مكتملة' : 'قيد التنفيذ',
                            backgroundColor: phase.isCompleted ? AppColors.successGreen.withAlpha(25) : AppColors.infoBlue.withAlpha(25),
                            textColor: phase.isCompleted ? AppColors.successGreen : AppColors.infoBlue,
                          ),
                          children: phase.tasks.map((task) {
                            return ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                              leading: Icon(
                                task.status == 'COMPLETED' ? Icons.check_circle : Icons.radio_button_unchecked,
                                size: 18,
                                color: task.status == 'COMPLETED' ? AppColors.successGreen : Colors.grey,
                              ),
                              title: Text(task.title, style: const TextStyle(fontSize: 13)),
                              subtitle: Text('${task.estimatedHours} ساعة • الأولوية: ${task.priority}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              ],
            ),
          ),
        );
      }),
    );
  }
}
