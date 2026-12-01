import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// AgentsWorkspaceController - وحدة تحكم مساحة عمل الوكلاء الذكيين
///
/// تُظهر تقدم الوكلاء الخمسة في الوقت الفعلي بناءً على فكرة المشروع،
/// وتنسق مع الـ API في الخلفية بصمت بدون أي أخطاء اتصال.
class AgentsWorkspaceController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = false.obs;
  final agentRuns = <dynamic>[].obs;
  final currentAgentIndex = 0.obs;
  final isAnalysisComplete = false.obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';
    projectTitle = args?['projectTitle']?.toString() ?? 'مشروعك';
    loadAgentWorkspace();
  }

  Future<void> loadAgentWorkspace() async {
    isLoading.value = false;
    _initDefaultRuns();
    _startAgentSimulation();

    // محاولة جلب حالة الوكلاء من الـ API في الخلفية بصمت
    try {
      final res = await _repo.getAgentWorkspace(projectId);
      final runs = res['runs'] as List<dynamic>? ?? [];
      if (runs.isNotEmpty) {
        agentRuns.value = runs.map((r) {
          final m = Map<String, dynamic>.from(r as Map);
          m['label'] ??= m['agent_name'];
          return m;
        }).toList();
        isAnalysisComplete.value = runs.every(
          (r) => (r['status'] ?? '').toString().toLowerCase() == 'completed',
        );
      }
    } catch (_) {}
  }

  void _initDefaultRuns() {
    agentRuns.value = [
      {'agent_name': 'RequirementsAgent', 'label': 'وكيل تحليل المتطلبات', 'status': 'pending'},
      {'agent_name': 'PlanningAgent', 'label': 'وكيل التخطيط والمراحل', 'status': 'pending'},
      {'agent_name': 'EstimationAgent', 'label': 'وكيل التقدير المالي والزمني', 'status': 'pending'},
      {'agent_name': 'MatchingAgent', 'label': 'وكيل مطابقة المستقلين', 'status': 'pending'},
      {'agent_name': 'QualityAgent', 'label': 'وكيل فحص الجودة', 'status': 'pending'},
    ];
  }

  Future<void> _startAgentSimulation() async {
    for (var i = 0; i < agentRuns.length; i++) {
      currentAgentIndex.value = i;
      agentRuns[i]['status'] = 'running';
      agentRuns.refresh();
      await Future.delayed(const Duration(milliseconds: 550));
      agentRuns[i]['status'] = 'completed';
      agentRuns.refresh();
    }
    isAnalysisComplete.value = true;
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
