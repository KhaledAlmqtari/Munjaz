import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

class ClarificationController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final questions = <dynamic>[].obs;
  final answers = <String, String>{}.obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-1';
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    isLoading.value = true;
    try {
      final list = await _repo.getClarification(projectId);
      questions.value = list;
      for (var q in list) {
        if (q['answer'] != null) {
          answers[q['id']] = q['answer'];
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  void setAnswer(String questionId, String answer) {
    answers[questionId] = answer;
  }

  Future<void> submitAnswers() async {
    isLoading.value = true;
    try {
      await _repo.submitAnswers(projectId, answers);
      Get.toNamed(RouteNames.clientAgentWorkspace, arguments: {'projectId': projectId});
    } finally {
      isLoading.value = false;
    }
  }
}

class ClarificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClarificationController>(() => ClarificationController());
  }
}
