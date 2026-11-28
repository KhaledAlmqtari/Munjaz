import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

class ProjectPlanController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final phases = <dynamic>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-1';
    loadPlan();
  }

  Future<void> loadPlan() async {
    isLoading.value = true;
    try {
      final res = await _repo.getProjectPlan(projectId);
      phases.value = res['phases'] ?? [];
    } finally {
      isLoading.value = false;
    }
  }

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
