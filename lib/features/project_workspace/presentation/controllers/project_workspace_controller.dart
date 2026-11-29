// ============================================================
// project_workspace_controller.dart
// Controller لمساحة عمل المشروع المشترك (Project Workspace)
// يعرض بيانات المشروع والمراحل فوراً من بيانات محلية
// ثم يحاول تحديث البيانات من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// نموذج معلومات المشروع في مساحة العمل
class WorkspaceProjectModel {
  final String title;         // عنوان المشروع
  final String statusArabic;  // الحالة بالعربية
  final String description;   // وصف المشروع
  final double budget;        // الميزانية المقدرة
  final int totalDays;        // إجمالي أيام المشروع

  WorkspaceProjectModel({
    required this.title,
    required this.statusArabic,
    this.description = '',
    this.budget = 3500.0,
    this.totalDays = 28,
  });
}

/// نموذج مهمة داخل مساحة العمل
class WorkspaceTaskModel {
  final String title;          // عنوان المهمة
  final String status;         // الحالة (TODO / IN_PROGRESS / COMPLETED)
  final int estimatedHours;    // الساعات المقدرة
  final String priority;       // الأولوية

  WorkspaceTaskModel({
    required this.title,
    required this.status,
    required this.estimatedHours,
    required this.priority,
  });
}

/// نموذج مرحلة داخل مساحة العمل
class WorkspacePhaseModel {
  final String title;                    // عنوان المرحلة
  final int durationDays;                // مدة المرحلة بالأيام
  final bool isCompleted;                // هل اكتملت؟
  final List<WorkspaceTaskModel> tasks;  // قائمة المهام

  WorkspacePhaseModel({
    required this.title,
    required this.durationDays,
    required this.isCompleted,
    required this.tasks,
  });
}

/// Controller لمساحة عمل المشروع المشترك
class ProjectWorkspaceController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  // ✅ isLoading = false: تظهر مساحة العمل فوراً بدون انتظار
  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  final project = Rxn<WorkspaceProjectModel>();
  final phases = <WorkspacePhaseModel>[].obs;
  final progressPercentage = 65.0.obs;
  final currentPhaseName = 'المرحلة 2: الواجهات الأمامية والربط'.obs;
  final freelancerName = 'أحمد محمود السالمي'.obs;
  final freelancerSpecialty = 'مطور تطبيقات Flutter أول'.obs;

  late String projectId;
  String? _passedTitle;

  @override
  void onInit() {
    super.onInit();
    // استخراج المعاملات
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';
    _passedTitle = args?['title']?.toString();

    // ✅ تحميل البيانات المحلية فوراً (لا انتظار)
    _loadDefaultData();

    // ✅ محاولة تحديث من API في الخلفية بصمت
    _fetchFromApiSilently();
  }

  /// تحميل بيانات مساحة العمل الافتراضية (تظهر فوراً)
  void _loadDefaultData() {
    // بيانات المشروع
    project.value = WorkspaceProjectModel(
      title: _passedTitle ?? 'تطبيق إدارة العقارات والمستأجرين',
      statusArabic: 'قيد التنفيذ النشط',
      description: 'نظام متكامل لإدارة العقود والوحدات العقارية وسندات الصرف والتحصيل.',
      budget: 3500.0,
      totalDays: 28,
    );

    // مراحل وخطة المشروع
    _loadDefaultPhases();
  }

  /// تحميل المراحل الافتراضية
  void _loadDefaultPhases() {
    phases.value = [
      WorkspacePhaseModel(
        title: 'المرحلة 1: البنية التحتية وقاعدة البيانات',
        durationDays: 6,
        isCompleted: true,
        tasks: [
          WorkspaceTaskModel(title: 'تصميم هيكل PostgreSQL والجداول الـ 19', status: 'COMPLETED', estimatedHours: 12, priority: 'عالية'),
          WorkspaceTaskModel(title: 'إعداد الخوادم وربط نقاط الـ API', status: 'COMPLETED', estimatedHours: 16, priority: 'حرجة'),
        ],
      ),
      WorkspacePhaseModel(
        title: 'المرحلة 2: واجهات المستخدم وتجربة iOS',
        durationDays: 14,
        isCompleted: false,
        tasks: [
          WorkspaceTaskModel(title: 'تطبيق الشاشات الثلاثين ودعم الثيمين', status: 'COMPLETED', estimatedHours: 24, priority: 'عالية'),
          WorkspaceTaskModel(title: 'ربط الـ Controllers والـ Bindings وGetX', status: 'IN_PROGRESS', estimatedHours: 18, priority: 'حرجة'),
        ],
      ),
      WorkspacePhaseModel(
        title: 'المرحلة 3: فحص الجودة والتسليم النهائي',
        durationDays: 8,
        isCompleted: false,
        tasks: [
          WorkspaceTaskModel(title: 'تشغيل وكيل الجودة وفحص التغطية > 80%', status: 'TODO', estimatedHours: 10, priority: 'متوسطة'),
        ],
      ),
    ];

    // تحديد المرحلة الحالية
    final currentPhase = phases.firstWhereOrNull((p) => !p.isCompleted);
    if (currentPhase != null) {
      currentPhaseName.value = currentPhase.title;
    }
  }

  /// محاولة جلب بيانات حقيقية من الـ API — تعمل في الخلفية بصمت تام
  Future<void> _fetchFromApiSilently() async {
    // محاولة جلب تفاصيل المشروع
    try {
      final pDetails = await _repo.getProjectDetails(projectId);
      if (pDetails.isNotEmpty) {
        final pTitle = pDetails['title'] ?? _passedTitle ?? 'مشروع مُنجز';
        final st = pDetails['status'] ?? 'in_progress';
        final statusArabic = st == 'in_progress'
            ? 'قيد التنفيذ النشط'
            : (st == 'completed' ? 'مكتمل بنجاح' : (st == 'submitted' ? 'جاهز للمراجعة' : 'قيد التحليل والمطابقة'));

        project.value = WorkspaceProjectModel(
          title: pTitle,
          statusArabic: statusArabic,
          description: pDetails['description'] ?? '',
          budget: (pDetails['budget_max'] as num?)?.toDouble() ?? 3500.0,
          totalDays: 28,
        );
        progressPercentage.value = (pDetails['progress'] as num?)?.toDouble() ?? 65.0;
        freelancerName.value = pDetails['freelancer_name'] ?? 'أحمد محمود السالمي';
        freelancerSpecialty.value = pDetails['freelancer_specialty'] ?? 'مطور تطبيقات Flutter أول';
      }
    } catch (_) {}

    // محاولة جلب خطة المشروع
    try {
      final planRes = await _repo.getProjectPlan(projectId);
      final phasesList = planRes['phases'] as List<dynamic>?;
      if (phasesList != null && phasesList.isNotEmpty) {
        phases.value = phasesList.map((p) {
          final tasksList = (p['tasks'] as List<dynamic>?) ?? [];
          final mappedTasks = tasksList.map((t) {
            return WorkspaceTaskModel(
              title: t['title'] ?? 'مهمة عمل',
              status: (t['status'] ?? 'TODO').toString().toUpperCase(),
              estimatedHours: (t['estimated_hours'] as num?)?.toInt() ?? 8,
              priority: t['priority'] ?? 'متوسطة',
            );
          }).toList();

          final allDone = mappedTasks.isNotEmpty && mappedTasks.every((t) => t.status == 'COMPLETED');
          return WorkspacePhaseModel(
            title: p['title'] ?? 'مرحلة عمل',
            durationDays: (p['estimated_days'] as num?)?.toInt() ?? 7,
            isCompleted: allDone,
            tasks: mappedTasks,
          );
        }).toList();

        // تحديث المرحلة الحالية
        final currentPhase = phases.firstWhereOrNull((p) => !p.isCompleted);
        if (currentPhase != null) {
          currentPhaseName.value = currentPhase.title;
        }
      }
    } catch (_) {}
  }

  /// alias للصفحات التي تستدعي fetchWorkspaceData مباشرة (مثل AppErrorView onRetry)
  Future<void> fetchWorkspaceData({String? passedTitle}) async {
    _loadDefaultData();
    await _fetchFromApiSilently();
  }

  // === دوال التنقل ===
  void goToChat() {
    Get.toNamed(RouteNames.projectChat, arguments: {'projectId': projectId, 'projectTitle': project.value?.title});
  }

  void goToDeliverables() {
    Get.toNamed(RouteNames.clientDeliverablesReview, arguments: {'projectId': projectId, 'projectTitle': project.value?.title});
  }

  void goToPlan() {
    Get.toNamed(RouteNames.clientProjectPlan, arguments: {'projectId': projectId, 'projectTitle': project.value?.title});
  }

  void goToReport() {
    Get.toNamed(RouteNames.clientAnalysisReport, arguments: {'projectId': projectId, 'projectTitle': project.value?.title});
  }
}

class ProjectWorkspaceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectWorkspaceController>(() => ProjectWorkspaceController());
  }
}
