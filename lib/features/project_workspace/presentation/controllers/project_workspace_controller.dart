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

  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  final project = Rxn<WorkspaceProjectModel>();
  final phases = <WorkspacePhaseModel>[].obs;
  final progressPercentage = 0.0.obs;
  final currentPhaseName = ''.obs;
  final freelancerName = 'غير معين'.obs;
  final freelancerSpecialty = ''.obs;

  late String projectId;
  String? _passedTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? '';
    _passedTitle = args?['title']?.toString();
    fetchWorkspaceData(passedTitle: _passedTitle);
  }

  Future<void> fetchWorkspaceData({String? passedTitle}) async {
    if (projectId.isEmpty) {
      isLoading.value = false;
      hasError.value = true;
      errorMessage.value = 'معرف المشروع غير متوفر';
      return;
    }
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
    try {
      final pDetails = await _repo.getProjectDetails(projectId);
      if (pDetails.isNotEmpty) {
        final pTitle = pDetails['title'] ?? passedTitle ?? 'مشروع مُنجز';
        final st = (pDetails['status'] ?? 'in_progress').toString().toLowerCase();
        final statusArabic = switch (st) {
          'in_progress' => 'قيد التنفيذ النشط',
          'completed' => 'مكتمل بنجاح',
          'submitted' => 'جاهز للمراجعة',
          'revision_requested' => 'مطلوب تعديل',
          'freelancer_invited' => 'تمت دعوة مستقل',
          'ready_for_matching' => 'جاهز للمطابقة',
          'cancelled' => 'ملغي',
          _ => 'قيد التحليل والمراجعة',
        };

        project.value = WorkspaceProjectModel(
          title: pTitle,
          statusArabic: statusArabic,
          description: pDetails['description'] ?? '',
          budget: (pDetails['budget_max'] as num?)?.toDouble() ??
              (pDetails['budget_min'] as num?)?.toDouble() ??
              0.0,
          totalDays: 28,
        );
        progressPercentage.value = (pDetails['progress'] as num?)?.toDouble() ?? 0.0;
        freelancerName.value = pDetails['freelancer_name'] ?? 'غير معين';
        freelancerSpecialty.value = pDetails['freelancer_specialty'] ?? '';
      }

      final planRes = await _repo.getProjectPlan(projectId);
      final phasesList = planRes['phases'] as List<dynamic>? ?? [];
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
    } catch (_) {
      hasError.value = true;
      errorMessage.value = 'تعذر تحميل مساحة عمل المشروع';
    } finally {
      isLoading.value = false;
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
