import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// AgentsWorkspaceController - وحدة تحكم مساحة عمل الوكلاء الذكيين
///
/// تُظهر تقدم الوكلاء الخمسة في الوقت الفعلي (محاكاة).
/// يبدأ فوراً بأنيميشن التحليل بدون انتظار الـ API.
class AgentsWorkspaceController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = false.obs;
  final agentRuns = <dynamic>[].obs;
  final currentAgentIndex = 0.obs; // الوكيل النشط حالياً
  final isAnalysisComplete = false.obs;
  late final String projectId;
  late final String projectTitle;

  // وكلاء الذكاء الاصطناعي الخمسة المحددون في الوثيقة
  final _agents = [
    {'name': 'RequirementsAgent', 'label': 'وكيل استخراج المتطلبات', 'icon': '📋', 'status': 'pending'},
    {'name': 'PlanningAgent', 'label': 'وكيل التخطيط والـ WBS', 'icon': '📐', 'status': 'pending'},
    {'name': 'EstimationAgent', 'label': 'وكيل تقدير التكلفة والمدة', 'icon': '💰', 'status': 'pending'},
    {'name': 'MatchingAgent', 'label': 'وكيل مطابقة المستقلين', 'icon': '🤝', 'status': 'pending'},
    {'name': 'QualityAgent', 'label': 'وكيل فحص الجودة', 'icon': '✅', 'status': 'pending'},
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-demo';
    projectTitle = args?['projectTitle'] ?? 'مشروعك';

    // 1) ابدأ بالوكلاء كـ pending
    agentRuns.value = List.from(_agents);

    // 2) ابدأ أنيميشن الوكلاء فوراً
    _startAgentSimulation();

    // 3) اجلب بيانات حقيقية في الخلفية
    _fetchFromApiSilently();
  }

  /// محاكاة تشغيل الوكلاء بتسلسل زمني طبيعي
  Future<void> _startAgentSimulation() async {
    for (int i = 0; i < _agents.length; i++) {
      currentAgentIndex.value = i;
      // تحديث حالة الوكيل الحالي إلى "running"
      _updateAgentStatus(i, 'running');
      await Future.delayed(const Duration(milliseconds: 900));
      // تحديث حالته إلى "completed"
      _updateAgentStatus(i, 'completed');
    }
    isAnalysisComplete.value = true;
  }

  void _updateAgentStatus(int index, String status) {
    if (index < agentRuns.length) {
      final updated = Map<String, dynamic>.from(agentRuns[index] as Map);
      updated['status'] = status;
      agentRuns[index] = updated;
      agentRuns.refresh();
    }
  }

  Future<void> _fetchFromApiSilently() async {
    try {
      final res = await _repo.getAgentWorkspace(projectId);
      final runs = res['runs'] as List<dynamic>?;
      if (runs != null && runs.isNotEmpty) {
        agentRuns.value = runs;
        isAnalysisComplete.value = true;
      }
    } catch (_) {
      // صمت تام — الأنيميشن المحلي كافٍ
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
