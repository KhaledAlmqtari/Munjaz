// ============================================================
// tasks_controller.dart
// Controller لشاشة لوحة المهام (Task Board)
// يعرض المهام فوراً من بيانات محلية — لا حاجة لـ API
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// نموذج مهمة عمل في لوحة Kanban
class TaskItem {
  final String id;
  final String title;
  final String description;
  final String phaseTitle;
  final int estimatedHours;
  final String priority;
  String status; // TODO | IN_PROGRESS | IN_REVIEW | COMPLETED

  TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.phaseTitle,
    required this.estimatedHours,
    required this.priority,
    required this.status,
  });
}

/// Controller للتحكم في لوحة المهام Kanban
class TasksController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final isLoading = true.obs;
  final hasError = false.obs;
  final selectedFilterStatus = 'ALL'.obs;
  final allTasks = <TaskItem>[].obs;
  final selectedTask = Rxn<TaskItem>();

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  /// جلب المهام الحقيقية المسندة للمستقل من الـ API
  Future<void> loadTasks() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final raw = await _api.getFreelancerTasks();
      allTasks.value = raw.map((item) {
        final t = item as Map<String, dynamic>;
        return TaskItem(
          id: t['id']?.toString() ?? '',
          title: t['title']?.toString() ?? 'مهمة',
          description: t['description']?.toString() ?? '',
          phaseTitle: t['phase_title']?.toString() ?? 'مرحلة العمل',
          estimatedHours: (t['estimated_hours'] as num?)?.toInt() ?? 8,
          priority: t['priority']?.toString() ?? 'متوسطة',
          status: (t['status'] ?? 'TODO').toString().toUpperCase(),
        );
      }).toList();
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  // === فلاتر المهام حسب الحالة ===
  List<TaskItem> get todoTasks => allTasks.where((t) => t.status == 'TODO').toList();
  List<TaskItem> get inProgressTasks => allTasks.where((t) => t.status == 'IN_PROGRESS').toList();
  List<TaskItem> get inReviewTasks => allTasks.where((t) => t.status == 'IN_REVIEW').toList();
  List<TaskItem> get completedTasks => allTasks.where((t) => t.status == 'COMPLETED').toList();

  /// تحديث حالة مهمة معينة عبر الـ API
  Future<void> updateTaskStatus(TaskItem task, String newStatus) async {
    try {
      await _api.updateTaskStatus(task.id, newStatus.toLowerCase());
      task.status = newStatus.toUpperCase();
      allTasks.refresh();
      Get.snackbar('تحديث الحالة ✓', 'تم نقل المهمة إلى: $newStatus');
    } catch (_) {
      Get.snackbar('خطأ', 'لا يمكن تحديث حالة المهمة في الوقت الحالي');
    }
  }

  /// الانتقال لصفحة تفاصيل مهمة معينة
  void viewTaskDetails(TaskItem task) {
    selectedTask.value = task;
    Get.toNamed(AppRoutes.taskDetails, arguments: task);
  }

  /// تسليم مخرج للمهمة ونقلها لمرحلة المراجعة عبر الـ API
  Future<void> submitDeliverable({required String taskId, required String fileUrl, required String notes}) async {
    try {
      await _api.submitDeliverable(taskId, fileUrl, notes);
      final t = allTasks.firstWhereOrNull((item) => item.id == taskId);
      if (t != null) {
        t.status = 'IN_REVIEW';
        allTasks.refresh();
      }
      Get.back();
      Get.snackbar('تم التسليم ✓', 'تم رفع المخرج بنجاح وإرساله لمراجعة العميل');
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر رفع المخرج، يرجى التحقق من الاتصال والمحاولة مجدداً');
    }
  }
}

class TasksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TasksController>(() => TasksController());
  }
}
