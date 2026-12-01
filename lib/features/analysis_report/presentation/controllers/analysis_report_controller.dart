import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/services/project_idea_analyzer.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../client_dashboard/presentation/controllers/client_dashboard_controller.dart';

/// AnalysisReportController - وحدة تحكم تقرير تحليل المتطلبات
///
/// يعرض المتطلبات الوظيفية وغير الوظيفية المستخرجة مباشرة من فكرة المشروع
/// وإجابات المستخدم، مع محاولة المزامنة مع الـ API في الخلفية بصمت.
class AnalysisReportController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = false.obs;
  final isApproving = false.obs;
  final requirements = <dynamic>[].obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';
    projectTitle = args?['projectTitle']?.toString() ?? 'مشروعك';
    loadRequirements();
  }

  Future<void> loadRequirements() async {
    isLoading.value = false;

    // 1. استخراج المتطلبات المخصصة من فكرة المشروع وإجابات المستخدم فوراً
    requirements.value = ProjectIdeaAnalyzer.generateRequirements(projectId);

    // 2. محاولة جلب تقرير من الـ API في الخلفية بصمت
    try {
      final list = await _repo.getRequirements(projectId);
      if (list.isNotEmpty) {
        requirements.value = list;
      }
    } catch (_) {}
  }

  Future<void> approveAndProceed() async {
    isApproving.value = true;

    try {
      await _repo.approveProject(projectId);
    } catch (_) {}

    // تحديث حالة المشروع محلياً إلى "قيد التنفيذ" وتحديث لوحة التحكم
    await LocalPreferences.updateLocalProjectStatus(
      projectId,
      status: 'in_progress',
      progress: 40,
    );
    if (Get.isRegistered<ClientDashboardController>()) {
      Get.find<ClientDashboardController>().loadDashboard();
    }

    await Future.delayed(const Duration(milliseconds: 250));
    isApproving.value = false;

    Get.toNamed(
      RouteNames.clientProjectPlan,
      arguments: {'projectId': projectId, 'projectTitle': projectTitle},
    );
  }
}

class AnalysisReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AnalysisReportController>(() => AnalysisReportController());
  }
}
