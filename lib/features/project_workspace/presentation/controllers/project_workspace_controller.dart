import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

class WorkspaceProjectModel {
  final String title;
  final String statusArabic;
  final String description;
  final double budget;
  final int totalDays;

  WorkspaceProjectModel({
    required this.title,
    required this.statusArabic,
    this.description = '',
    this.budget = 3500.0,
    this.totalDays = 28,
  });
}

class WorkspaceTaskModel {
  final String title;
  final String status;
  final int estimatedHours;
  final String priority;

  WorkspaceTaskModel({
    required this.title,
    required this.status,
    required this.estimatedHours,
    required this.priority,
  });
}

class WorkspacePhaseModel {
  final String title;
  final int durationDays;
  final bool isCompleted;
  final List<WorkspaceTaskModel> tasks;

  WorkspacePhaseModel({
    required this.title,
    required this.durationDays,
    required this.isCompleted,
    required this.tasks,
  });
}

class ProjectWorkspaceController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  final project = Rxn<WorkspaceProjectModel>();
  final phases = <WorkspacePhaseModel>[].obs;
  final progressPercentage = 65.0.obs;
  final currentPhaseName = 'المرحلة 2: الواجهات الأمامية والربط'.obs;
  final freelancerName = ''.obs;
  final freelancerSpecialty = ''.obs;

  late String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';
    final passedTitle = args?['title']?.toString();
    fetchWorkspaceData(passedTitle: passedTitle);
  }

  void fetchWorkspaceData({String? passedTitle}) async {
    isLoading.value = true;
    hasError.value = false;
    try {
      // 1. Fetch real project details from PostgreSQL
      try {
        final pDetails = await _repo.getProjectDetails(projectId);
        if (pDetails.isNotEmpty) {
          final pTitle = pDetails['title'] ?? passedTitle ?? 'مشروع مُنجز';
          final st = pDetails['status'] ?? 'in_progress';
          final statusArabic = st == 'in_progress' ? 'قيد التنفيذ النشط' : (st == 'completed' ? 'مكتمل بنجاح' : (st == 'submitted' ? 'جاهز للمراجعة' : 'قيد التحليل والمطابقة'));

          project.value = WorkspaceProjectModel(
            title: pTitle,
            statusArabic: statusArabic,
            description: pDetails['description'] ?? '',
            budget: (pDetails['budget_max'] as num?)?.toDouble() ?? 3500.0,
            totalDays: 28,
          );
          progressPercentage.value = (pDetails['progress'] as num?)?.toDouble() ?? 65.0;
          freelancerName.value = pDetails['freelancer_name'] ?? 'مستقل معتمد';
          freelancerSpecialty.value = pDetails['freelancer_specialty'] ?? 'مطور برمجيات';
        }
      } catch (_) {}

      // 2. Fetch real phases & tasks from backend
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

          if (phases.isNotEmpty) {
            currentPhaseName.value = phases.firstWhere((p) => !p.isCompleted, orElse: () => phases.last).title;
          }
        } else {
          _loadDefaultPhases();
        }
      } catch (_) {
        _loadDefaultPhases();
      }

      if (project.value == null) {
        project.value = WorkspaceProjectModel(
          title: passedTitle ?? 'تطبيق إدارة العقارات والمستأجرين',
          statusArabic: 'قيد التنفيذ النشط',
          description: 'نظام متكامل لإدارة العقود والوحدات العقارية وسندات الصرف والتحصيل.',
          budget: 3500.0,
          totalDays: 28,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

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
  }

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
