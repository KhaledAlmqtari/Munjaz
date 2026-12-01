import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/tasks_controller.dart';

class TaskBoardPage extends GetView<TasksController> {
  const TaskBoardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: ResponsiveScaffold(
        title: 'لوحة المهام (Kanban)',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadTasks,
          ),
        ],
        body: Column(
          children: [
            TabBar(
              isScrollable: true,
              labelColor: AppColors.primaryCopper,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primaryCopper,
              tabs: [
                Obx(() => Tab(text: 'قيد الانتظار (${controller.todoTasks.length})')),
                Obx(() => Tab(text: 'قيد التنفيذ (${controller.inProgressTasks.length})')),
                Obx(() => Tab(text: 'قيد المراجعة (${controller.inReviewTasks.length})')),
                Obx(() => Tab(text: 'مكتملة (${controller.completedTasks.length})')),
              ],
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.hasError.value) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('تعذر تحميل المهام'),
                        const SizedBox(height: 8),
                        TextButton(onPressed: controller.loadTasks, child: const Text('إعادة المحاولة')),
                      ],
                    ),
                  );
                }
                return TabBarView(
                  children: [
                    _TaskList(tasks: controller.todoTasks, emptyMsg: 'لا توجد مهام قيد الانتظار'),
                    _TaskList(tasks: controller.inProgressTasks, emptyMsg: 'لا توجد مهام قيد التنفيذ حالياً'),
                    _TaskList(tasks: controller.inReviewTasks, emptyMsg: 'لا توجد مخرجات بانتظار الاعتماد'),
                    _TaskList(tasks: controller.completedTasks, emptyMsg: 'لم تكتمل أي مهام بعد'),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  final List<TaskItem> tasks;
  final String emptyMsg;

  const _TaskList({required this.tasks, required this.emptyMsg});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Center(
        child: Text(emptyMsg, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      );
    }

    final controller = Get.find<TasksController>();

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AppCard(
            onTap: () => controller.viewTaskDetails(task),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                    StatusChip(
                      label: task.priority,
                      backgroundColor: task.priority == 'حرجة'
                          ? AppColors.errorRed.withAlpha(25)
                          : AppColors.warningAmber.withAlpha(25),
                      textColor: task.priority == 'حرجة' ? AppColors.errorRed : AppColors.warningAmber,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text('${task.estimatedHours} ساعة', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.phaseTitle,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: AppColors.primaryCopper),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (task.status == 'TODO')
                      TextButton.icon(
                        icon: const Icon(Icons.play_arrow, size: 16),
                        label: const Text('بدء العمل'),
                        onPressed: () => controller.updateTaskStatus(task, 'IN_PROGRESS'),
                      ),
                    if (task.status == 'IN_PROGRESS')
                      TextButton.icon(
                        icon: const Icon(Icons.upload_file, size: 16),
                        label: const Text('تسليم المخرج'),
                        onPressed: () => controller.viewTaskDetails(task),
                      ),
                    if (task.status == 'IN_REVIEW')
                      const Text('بانتظار موافقة العميل وتقرير الـ QA', style: TextStyle(fontSize: 11, color: AppColors.warningAmber)),
                    if (task.status == 'COMPLETED')
                      const Text('معتمدة بنجاح ✓', style: TextStyle(fontSize: 11, color: AppColors.successGreen, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
