// ============================================================
// planning_controller.dart
// Controller لشاشة خطة المشروع (Project Plan)
// يعرض المراحل والمهام فوراً من بيانات تجريبية محلية
// ثم يحاول تحديث البيانات من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/services/project_idea_analyzer.dart';

/// نموذج مهمة داخل مرحلة المشروع
class PlanTaskModel {
  final String title;         // عنوان المهمة
  final int estimatedHours;   // الساعات المقدرة
  final String priority;      // الأولوية (عالية / حرجة / متوسطة)
  String status;              // الحالة (TODO / IN_PROGRESS / COMPLETED)

  PlanTaskModel({
    required this.title,
    required this.estimatedHours,
    required this.priority,
    required this.status,
  });
}

/// نموذج مرحلة داخل خطة المشروع
class PlanPhaseModel {
  final String title;             // عنوان المرحلة
  final int durationDays;         // مدة المرحلة بالأيام
  final bool isCompleted;         // هل اكتملت المرحلة؟
  final List<PlanTaskModel> tasks; // قائمة المهام

  PlanPhaseModel({
    required this.title,
    required this.durationDays,
    required this.isCompleted,
    required this.tasks,
  });
}

/// Controller للتحكم في شاشة خطة المشروع
class ProjectPlanController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  final isLoading = true.obs;
  final hasError = false.obs;
  final phases = <PlanPhaseModel>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? '';
    loadPlan();
  }

  Future<void> loadPlan() async {
    if (projectId.isEmpty) {
      projectId = 'proj-1';
    }
    hasError.value = false;
    isLoading.value = false;

    // 1. تحميل الخطة المخصصة لفكرة المشروع فوراً
    _loadGeneratedPlan();

    // 2. محاولة التحديث من الـ API في الخلفية بصمت
    try {
      final res = await _repo.getProjectPlan(projectId);
      final phasesList = res['phases'] as List<dynamic>? ?? [];
      if (phasesList.isNotEmpty) {
        phases.value = phasesList.map((p) {
          final tasksList = (p['tasks'] as List<dynamic>?) ?? [];
          final mappedTasks = tasksList.map((t) {
            return PlanTaskModel(
              title: t['title'] ?? 'مهمة',
              estimatedHours: (t['estimated_hours'] as num?)?.toInt() ?? 8,
              priority: t['priority'] ?? 'متوسطة',
              status: (t['status'] ?? 'TODO').toString().toUpperCase(),
            );
          }).toList();

          return PlanPhaseModel(
            title: p['title'] ?? 'مرحلة عمل',
            durationDays: (p['estimated_days'] as num?)?.toInt() ?? 7,
            isCompleted: mappedTasks.isNotEmpty && mappedTasks.every((t) => t.status == 'COMPLETED'),
            tasks: mappedTasks,
          );
        }).toList();
      }
    } catch (_) {
      // الخطة المخصصة لفكرة المشروع محملة وجاهزة
    }
  }

  void _loadGeneratedPlan() {
    final generated = ProjectIdeaAnalyzer.generatePlan(projectId);
    phases.value = generated.map((p) {
      final tasksRaw = (p['tasks'] as List<dynamic>?) ?? [];
      final mappedTasks = tasksRaw.map((t) {
        final m = t as Map<String, dynamic>;
        return PlanTaskModel(
          title: m['title']?.toString() ?? 'مهمة',
          estimatedHours: (m['estimated_hours'] as num?)?.toInt() ?? 8,
          priority: m['priority']?.toString() ?? 'متوسطة',
          status: m['status']?.toString() ?? 'TODO',
        );
      }).toList();

      return PlanPhaseModel(
        title: p['title']?.toString() ?? 'مرحلة عمل',
        durationDays: (p['duration_days'] as num?)?.toInt() ?? 7,
        isCompleted: p['is_completed'] == true,
        tasks: mappedTasks,
      );
    }).toList();
  }

  /// الانتقال إلى شاشة التقدير
  void proceedToEstimation() {
    Get.toNamed(RouteNames.clientEstimation, arguments: {'projectId': projectId});
  }
}

class PlanningBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectPlanController>(() => ProjectPlanController());
  }
}
