import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// AgentsWorkspaceController - وحدة تحكم مساحة عمل الوكلاء الذكيين
///
/// تُظهر تقدم الوكلاء الخمسة في الوقت الفعلي (محاكاة).
/// يبدأ فوراً بأنيميشن التحليل بدون انتظار الـ API.
class AgentsWorkspaceController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final agentRuns = <dynamic>[].obs;
  final currentAgentIndex = 0.obs;
  final isAnalysisComplete = false.obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? '';
    projectTitle = args?['projectTitle']?.toString() ?? 'مشروعك';
    loadAgentWorkspace();
  }

  Future<void> loadAgentWorkspace() async {
    if (projectId.isEmpty) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    try {
      final res = await _repo.getAgentWorkspace(projectId);
      final runs = res['runs'] as List<dynamic>? ?? [];
      agentRuns.value = runs.map((r) {
        final m = Map<String, dynamic>.from(r as Map);
        m['label'] ??= m['agent_name'];
        return m;
      }).toList();
      isAnalysisComplete.value = runs.isNotEmpty &&
          runs.every((r) => (r['status'] ?? '').toString().toLowerCase() == 'completed');
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر جلب حالة الوكلاء من الخادم');
    } finally {
      isLoading.value = false;
    }
  }

  void proceedToReport() {
    Get.toNamed(
      RouteNames.clientAnalysisReport,
      arguments: {'projectId': projectId, 'projectTitle': projectTitle},
    );
  }
}

class AgentWorkspaceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AgentsWorkspaceController>(() => AgentsWorkspaceController());
  }
}
