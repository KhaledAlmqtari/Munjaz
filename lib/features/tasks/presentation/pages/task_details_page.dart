import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/tasks_controller.dart';

class TaskDetailsPage extends GetView<TasksController> {
  TaskDetailsPage({super.key});

  final TextEditingController _deliverableUrlController = TextEditingController(text: 'https://github.com/munjiz/phase-deliverable-01');
  final TextEditingController _notesController = TextEditingController(text: 'تم إنجاز كافة المتطلبات المحددة واختبار جميع مسارات الكود محلياً بنجاح.');

  @override
  Widget build(BuildContext context) {
    final task = (Get.arguments as TaskItem?) ?? controller.selectedTask.value;
    if (task == null) {
      return const ResponsiveScaffold(
        title: 'تفاصيل المهمة',
        body: Center(child: Text('لم يتم اختيار مهمة')),
      );
    }

    return ResponsiveScaffold(
      title: 'تفاصيل المهمة وتسليم المخرج',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task info card
            AppCard(
              glow: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                      StatusChip(
                        label: task.priority,
                        backgroundColor: AppColors.primaryCopper.withAlpha(25),
                        textColor: AppColors.primaryCopper,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(task.phaseTitle, style: const TextStyle(fontSize: 12, color: AppColors.primaryCopper, fontWeight: FontWeight.bold)),
                  const Divider(height: 20),
                  Text(task.description, style: TextStyle(fontSize: 13, height: 1.5, color: Theme.of(context).textTheme.bodyMedium?.color)),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('الوقت المقدر: ${task.estimatedHours} ساعة عمل', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Deliverable submission section
            const Text('رفع المخرج الهندسي للاعتماد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    controller: _deliverableUrlController,
                    label: 'رابط المخرج أو مستودع الكود (GitHub / Drive)',
                    prefixIcon: Icons.link,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _notesController,
                    label: 'ملاحظات المستقل وملخص الإنجاز',
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.aiPurple.withAlpha(20),
                      borderRadius: AppRadii.sm,
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.auto_awesome, color: AppColors.aiPurple, size: 18),
                        SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'سيقوم وكيل فحص الجودة الآلي بالتحقق الفوري من مطابقة المخرج لنسبة التغطية المحددة (> 80%).',
                            style: TextStyle(fontSize: 11, color: AppColors.aiPurple),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            AppButton(
              text: 'إرسال المخرج لفحص الجودة والاعتماد',
              icon: Icons.check_circle_outline,
              onPressed: () {
                controller.submitDeliverable(
                  taskId: task.id,
                  fileUrl: _deliverableUrlController.text.trim(),
                  notes: _notesController.text.trim(),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
