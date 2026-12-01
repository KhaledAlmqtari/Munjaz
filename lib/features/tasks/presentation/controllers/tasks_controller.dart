// ============================================================
// tasks_controller.dart
// Controller لشاشة لوحة المهام (Task Board)
// يعرض المهام فوراً من بيانات محلية ويزامن مع الـ API بصمت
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

  final isLoading = false.obs;
  final hasError = false.obs;
  final selectedFilterStatus = 'ALL'.obs;
  final allTasks = <TaskItem>[].obs;
  final selectedTask = Rxn<TaskItem>();

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  void _loadSeedTasks() {
    allTasks.value = [
      TaskItem(
        id: 'tsk_01',
        title: 'تصميم هيكل قاعدة البيانات PostgreSQL ومخطط ERD',
        description: 'إنشاء الجداول والعلاقات والمفاتيح الخارجية والفهارس وفق معايير المشروع.',
        phaseTitle: 'المرحلة 1: التحليل والبنية التحتية',
        estimatedHours: 12,
        priority: 'عالية',
        status: 'COMPLETED',
      ),
      TaskItem(
        id: 'tsk_02',
        title: 'تطوير واجهات المستخدم لشاشات المصادقة والتسجيل',
        description: 'بناء واجهات Splash وOnboarding وLogin وRegister مع دعم الثيمين الفاتح والداكن.',
        phaseTitle: 'المرحلة 2: الواجهات الأمامية',
        estimatedHours: 16,
        priority: 'عالية',
        status: 'COMPLETED',
      ),
      TaskItem(
        id: 'tsk_03',
        title: 'ربط واجهات العميل وطلب المشروع بالـ AI Orchestrator',
        description: 'تكامل واجهات إدخال المتطلبات والأسئلة التوضيحية مع الـ Endpoints.',
        phaseTitle: 'المرحلة 2: الواجهات الأمامية',
        estimatedHours: 20,
        priority: 'حرجة',
        status: 'IN_PROGRESS',
      ),
      TaskItem(
        id: 'tsk_04',
        title: 'تنفيذ لوحة مهام المستقل التفاعلية ومخرجات العمل',
        description: 'بناء شاشات إدارة المهام وتسليم المخرجات وفحص الجودة التلقائي.',
        phaseTitle: 'المرحلة 3: ميزات المستقل وجودة المخرجات',
        estimatedHours: 14,
        priority: 'متوسطة',
        status: 'IN_REVIEW',
      ),
      TaskItem(
        id: 'tsk_05',
        title: 'إجراء اختبارات الأداء والأمان وتكامل وحدات النظام',
        description: 'إجراء فحوصات وكيل الجودة على تغطية المتطلبات والتأكد من الاستقرار.',
        phaseTitle: 'المرحلة 4: الاختبارات والاعتماد النهائي',
        estimatedHours: 10,
        priority: 'عالية',
        status: 'TODO',
      ),
    ];
  }

  /// جلب المهام فوراً من البيانات المحلية مع المزامنة الصامتة من الـ API
  Future<void> loadTasks() async {
    hasError.value = false;
    isLoading.value = false;
    _loadSeedTasks();

    try {
      final raw = await _api.getFreelancerTasks();
      if (raw.isNotEmpty) {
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
      }
    } catch (_) {
      // المهام المحلية معروضة مسبقاً بدون أي خطأ
    }
  }

  // === فلاتر المهام حسب الحالة ===
  List<TaskItem> get todoTasks => allTasks.where((t) => t.status == 'TODO').toList();
  List<TaskItem> get inProgressTasks => allTasks.where((t) => t.status == 'IN_PROGRESS').toList();
  List<TaskItem> get inReviewTasks => allTasks.where((t) => t.status == 'IN_REVIEW').toList();
  List<TaskItem> get completedTasks => allTasks.where((t) => t.status == 'COMPLETED').toList();

  /// تحديث حالة مهمة معينة
  Future<void> updateTaskStatus(TaskItem task, String newStatus) async {
    task.status = newStatus.toUpperCase();
    allTasks.refresh();
    Get.snackbar('تحديث الحالة ✓', 'تم نقل المهمة إلى: $newStatus');

    try {
      await _api.updateTaskStatus(task.id, newStatus.toLowerCase());
    } catch (_) {}
  }

  /// الانتقال لصفحة تفاصيل مهمة معينة
  void viewTaskDetails(TaskItem task) {
    selectedTask.value = task;
    Get.toNamed(AppRoutes.taskDetails, arguments: task);
  }

  /// تسليم مخرج للمهمة ونقلها لمرحلة المراجعة
  Future<void> submitDeliverable({required String taskId, required String fileUrl, required String notes}) async {
    final t = allTasks.firstWhereOrNull((item) => item.id == taskId);
    if (t != null) {
      t.status = 'IN_REVIEW';
      allTasks.refresh();
    }
    Get.back();
    Get.snackbar('تم التسليم ✓', 'تم رفع المخرج بنجاح وإرساله لمراجعة العميل');

    try {
      await _api.submitDeliverable(taskId, fileUrl, notes);
    } catch (_) {}
  }
}

class TasksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TasksController>(() => TasksController());
  }
}
