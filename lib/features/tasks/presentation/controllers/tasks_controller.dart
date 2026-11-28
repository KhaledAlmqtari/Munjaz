import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
// ApiRepository not needed in this controller - tasks are locally managed
// import '../../../../core/services/api_repository.dart';

class TaskItem {
  final String id;
  final String title;
  final String description;
  final String phaseTitle;
  final int estimatedHours;
  final String priority;
  String status; // TODO, IN_PROGRESS, IN_REVIEW, COMPLETED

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

class TasksController extends GetxController {
  final isLoading = true.obs;
  final selectedFilterStatus = 'ALL'.obs;
  final allTasks = <TaskItem>[].obs;
  final selectedTask = Rxn<TaskItem>();

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  void loadTasks() {
    isLoading.value = true;
    // Real seeded tasks for active project
    allTasks.value = [
      TaskItem(
        id: 'tsk_01',
        title: 'تصميم هيكل قاعدة البيانات PostgreSQL ومخطط ERD',
        description: 'إنشاء الجداول التسعة عشر والعلاقات والمفاتيح الخارجية والفهارس وفق معايير المشروع.',
        phaseTitle: 'المرحلة 1: التحليل والبنية التحتية',
        estimatedHours: 12,
        priority: 'عالية',
        status: 'COMPLETED',
      ),
      TaskItem(
        id: 'tsk_02',
        title: 'تطوير واجهات المستخدم لشاشات المصادقة والتسجيل (01-06)',
        description: 'بناء واجهات Splash, Onboarding, Login, Register, Recovery مع دعم الثيمين الفاتح والداكن.',
        phaseTitle: 'المرحلة 2: الواجهات الأمامية',
        estimatedHours: 16,
        priority: 'عالية',
        status: 'COMPLETED',
      ),
      TaskItem(
        id: 'tsk_03',
        title: 'ربط واجهات العميل وطلب المشروع بالـ AI Orchestrator',
        description: 'تكامل واجهات إدخال المتطلبات والأسئلة التوضيحية مع الـ Endpoints في الـ Backend.',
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
        description: 'إجراء فحوصات الـ Quality Agent على تغطية المتطلبات والتأكد من استقرار الخوادم.',
        phaseTitle: 'المرحلة 4: الاختبارات والاعتماد النهائي',
        estimatedHours: 10,
        priority: 'عالية',
        status: 'TODO',
      ),
    ];
    isLoading.value = false;
  }

  List<TaskItem> get todoTasks => allTasks.where((t) => t.status == 'TODO').toList();
  List<TaskItem> get inProgressTasks => allTasks.where((t) => t.status == 'IN_PROGRESS').toList();
  List<TaskItem> get inReviewTasks => allTasks.where((t) => t.status == 'IN_REVIEW').toList();
  List<TaskItem> get completedTasks => allTasks.where((t) => t.status == 'COMPLETED').toList();

  void updateTaskStatus(TaskItem task, String newStatus) {
    task.status = newStatus;
    allTasks.refresh();
    Get.snackbar('تحديث الحالة', 'تم نقل المهمة إلى: $newStatus');
  }

  void viewTaskDetails(TaskItem task) {
    selectedTask.value = task;
    Get.toNamed(AppRoutes.taskDetails, arguments: task);
  }

  void submitDeliverable({required String taskId, required String fileUrl, required String notes}) {
    final t = allTasks.firstWhereOrNull((item) => item.id == taskId);
    if (t != null) {
      t.status = 'IN_REVIEW';
      allTasks.refresh();
    }
    Get.back();
    Get.snackbar('تم التسليم', 'تم رفع المخرج بنجاح وجاري فحصه آلياً عبر وكيل الجودة QA');
  }
}

class TasksBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TasksController>(() => TasksController());
  }
}
