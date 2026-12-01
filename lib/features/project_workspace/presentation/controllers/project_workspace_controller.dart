// ============================================================
// project_workspace_controller.dart
// Controller لمساحة عمل المشروع المشترك (Project Workspace)
// يعرض بيانات المشروع والمراحل فوراً من بيانات المشروع المحلية
// ثم يحاول تحديث البيانات من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/services/project_idea_analyzer.dart';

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

  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  final project = Rxn<WorkspaceProjectModel>();
  final phases = <WorkspacePhaseModel>[].obs;
  final progressPercentage = 65.0.obs;
  final currentPhaseName = 'المرحلة 2: التطوير والتنفيذ'.obs;
  final freelancerName = 'أحمد محمود السالمي'.obs;
  final freelancerSpecialty = 'مطور تطبيقات محترف'.obs;

  late String projectId;
  String? _passedTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';
    if (projectId.isEmpty) projectId = 'proj-1';
    _passedTitle = args?['title']?.toString();
    fetchWorkspaceData(passedTitle: _passedTitle);
  }

  String _mapStatusArabic(String rawStatus) {
    final st = rawStatus.toLowerCase().trim();
    return switch (st) {
      'in_progress' || 'active' => 'قيد التنفيذ النشط',
      'completed' || 'done' => 'مكتمل بنجاح',
      'submitted' || 'review_required' || 'clarification' || 'pending' => 'بانتظار المراجعة',
      'revision_requested' => 'مطلوب تعديل',
      'freelancer_invited' => 'تمت دعوة مستقل',
      'ready_for_matching' => 'جاهز للمطابقة',
      'cancelled' => 'ملغي',
      _ => 'قيد التنفيذ النشط',
    };
  }

  void _loadLocalWorkspaceData({String? passedTitle}) {
    final ctx = ProjectIdeaAnalyzer.getProjectContext(projectId) ?? {};
    final est = ProjectIdeaAnalyzer.generateEstimate(projectId);
    final plan = ProjectIdeaAnalyzer.generatePlan(projectId);

    final title = ctx['title']?.toString() ?? passedTitle ?? 'تطبيق إدارة العقارات والمستأجرين';
    final statusRaw = (ctx['status'] ?? 'in_progress').toString();
    final desc = ctx['description']?.toString() ??
        'نظام متكامل لإدارة المشروع ومتابعة مراحل التنفيذ والمخرجات.';
    final budget = (ctx['budget_max'] as num?)?.toDouble() ??
        (ctx['budget'] as num?)?.toDouble() ??
        (est['total_cost'] as num?)?.toDouble() ??
        3500.0;
    final totalDays = (est['total_days'] as num?)?.toInt() ?? 28;
    final prog = (ctx['progress'] as num?)?.toDouble() ?? 45.0;

    project.value = WorkspaceProjectModel(
      title: title,
      statusArabic: _mapStatusArabic(statusRaw),
      description: desc,
      budget: budget,
      totalDays: totalDays,
    );
    progressPercentage.value = prog;
    freelancerName.value = ctx['freelancer_name']?.toString() ?? 'أحمد محمود السالمي';
    freelancerSpecialty.value = ctx['freelancer_specialty']?.toString() ?? 'مطور برمجيات معتمد';

    phases.value = plan.map((p) {
      final tasksList = (p['tasks'] as List<dynamic>?) ?? [];
      final mappedTasks = tasksList.map((t) {
        final tm = t as Map<String, dynamic>;
        return WorkspaceTaskModel(
          title: tm['title']?.toString() ?? 'مهمة عمل',
          status: (tm['status'] ?? 'TODO').toString().toUpperCase(),
          estimatedHours: (tm['estimated_hours'] as num?)?.toInt() ?? 8,
          priority: tm['priority']?.toString() ?? 'متوسطة',
        );
      }).toList();

      return WorkspacePhaseModel(
        title: p['title']?.toString() ?? 'مرحلة عمل',
        durationDays: (p['duration_days'] as num?)?.toInt() ?? 7,
        isCompleted: p['is_completed'] == true,
        tasks: mappedTasks,
      );
    }).toList();

    final currentPhase = phases.firstWhereOrNull((p) => !p.isCompleted);
    if (currentPhase != null) {
      currentPhaseName.value = currentPhase.title;
    } else if (phases.isNotEmpty) {
      currentPhaseName.value = phases.last.title;
    }
  }

  Future<void> fetchWorkspaceData({String? passedTitle}) async {
    if (projectId.isEmpty) {
      projectId = 'proj-1';
    }
    hasError.value = false;
    errorMessage.value = '';
    isLoading.value = false;

    // 1. عرض البيانات المحلية فوراً (بدون انتظار أو شاشة خطأ)
    _loadLocalWorkspaceData(passedTitle: passedTitle ?? _passedTitle);

    // 2. محاولة جلب التحديثات من الـ API في الخلفية بصمت
    try {
      final pDetails = await _repo.getProjectDetails(projectId);
      if (pDetails.isNotEmpty) {
        final pTitle = pDetails['title'] ?? passedTitle ?? project.value?.title ?? 'مشروع مُنجز';
        final st = (pDetails['status'] ?? 'in_progress').toString().toLowerCase();

        project.value = WorkspaceProjectModel(
          title: pTitle,
          statusArabic: _mapStatusArabic(st),
          description: pDetails['description'] ?? project.value?.description ?? '',
          budget: (pDetails['budget_max'] as num?)?.toDouble() ??
              (pDetails['budget_min'] as num?)?.toDouble() ??
              project.value?.budget ??
              3500.0,
          totalDays: 28,
        );
        progressPercentage.value =
            (pDetails['progress'] as num?)?.toDouble() ?? progressPercentage.value;
        freelancerName.value = pDetails['freelancer_name'] ?? freelancerName.value;
        freelancerSpecialty.value =
            pDetails['freelancer_specialty'] ?? freelancerSpecialty.value;
      }

      final planRes = await _repo.getProjectPlan(projectId);
      final phasesList = planRes['phases'] as List<dynamic>? ?? [];
      if (phasesList.isNotEmpty) {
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

        final currentPhase = phases.firstWhereOrNull((p) => !p.isCompleted);
        if (currentPhase != null) {
          currentPhaseName.value = currentPhase.title;
        } else if (phases.isNotEmpty) {
          currentPhaseName.value = phases.last.title;
        }
      }
    } catch (_) {
      // البيانات المحلية محملة مسبقاً ولا نظهر أي خطأ للمستخدم
    }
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
