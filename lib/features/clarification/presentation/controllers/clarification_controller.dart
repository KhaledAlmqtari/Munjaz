import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/services/project_idea_analyzer.dart';

/// ClarificationController - وحدة تحكم الأسئلة التوضيحية
///
/// يولّد أسئلة توضيحية مخصصة بناءً على فكرة المشروع الفعلية ومجاله،
/// مع جلب أي أسئلة إضافية من الـ API بصمت في الخلفية.
class ClarificationController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final questions = <dynamic>[].obs;
  final answers = <String, String>{}.obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';
    projectTitle = args?['projectTitle']?.toString() ?? 'مشروعك';
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    isLoading.value = false;

    // 1. توليد أسئلة مخصصة فوراً من فكرة المشروع
    final generated = ProjectIdeaAnalyzer.generateClarificationQuestions(projectId);
    questions.value = generated;
    for (final q in generated) {
      final opts = q['options'] as List<dynamic>? ?? [];
      if (opts.isNotEmpty && !answers.containsKey(q['id'].toString())) {
        answers[q['id'].toString()] = opts.first.toString();
      }
    }

    // 2. محاولة جلب أسئلة من الـ API في الخلفية بصمت
    try {
      final list = await _repo.getClarification(projectId);
      if (list.isNotEmpty) {
        questions.value = list;
        for (var q in list) {
          if (q['answer'] != null) {
            answers[q['id'].toString()] = q['answer'].toString();
          }
        }
      }
    } catch (_) {
      // الأسئلة المخصصة للفكرة محملة وجاهزة
    }
  }

  void setAnswer(String questionId, String answer) {
    answers[questionId] = answer;
  }

  Future<void> submitAnswers() async {
    isSubmitting.value = true;

    // حفظ إجابات المستخدم في سياق التحليل ليُبنى التقرير عليها
    await ProjectIdeaAnalyzer.saveProjectContext(projectId, {
      'answers': Map<String, String>.from(answers),
    });

    // إرسال للـ API في الخلفية بصمت
    try {
      await _repo.submitAnswers(projectId, answers);
    } catch (_) {}

    await Future.delayed(const Duration(milliseconds: 300));
    isSubmitting.value = false;

    Get.toNamed(
      RouteNames.clientAgentWorkspace,
      arguments: {'projectId': projectId, 'projectTitle': projectTitle},
    );
  }
}

class ClarificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClarificationController>(() => ClarificationController());
  }
}
