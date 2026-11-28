import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

class AnalysisReportController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final requirements = <dynamic>[].obs;
  final isApproving = false.obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-1';
    loadRequirements();
  }

  Future<void> loadRequirements() async {
    isLoading.value = true;
    try {
      requirements.value = await _repo.getRequirements(projectId);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> approveAndProceed() async {
    isApproving.value = true;
    try {
      await _repo.approveProject(projectId);
      Get.toNamed(RouteNames.clientProjectPlan, arguments: {'projectId': projectId});
    } finally {
      isApproving.value = false;
    }
  }
}

class AnalysisReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AnalysisReportController>(() => AnalysisReportController());
  }
}
