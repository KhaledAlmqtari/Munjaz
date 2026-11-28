import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

class AgentsWorkspaceController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final agentRuns = <dynamic>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-1';
    loadWorkspace();
  }

  Future<void> loadWorkspace() async {
    isLoading.value = true;
    try {
      final res = await _repo.getAgentWorkspace(projectId);
      agentRuns.value = res['runs'] ?? [];
    } finally {
      isLoading.value = false;
    }
  }

  void proceedToReport() {
    Get.toNamed(RouteNames.clientAnalysisReport, arguments: {'projectId': projectId});
  }
}

class AgentWorkspaceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AgentsWorkspaceController>(() => AgentsWorkspaceController());
  }
}
