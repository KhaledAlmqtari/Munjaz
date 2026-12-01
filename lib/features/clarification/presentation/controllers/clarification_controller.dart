import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// ClarificationController - وحدة تحكم الأسئلة التوضيحية
///
/// يعرض أسئلة توضيحية ذكية مُولّدة بناءً على وصف المشروع،
/// مع دعم وضع Demo الفوري عند غياب الاتصال بالخادم.
class ClarificationController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final isSubmitting = false.obs;
  final questions = <dynamic>[].obs;
  final answers = <String, String>{}.obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? '';
    projectTitle = args?['projectTitle']?.toString() ?? 'مشروعك';
    loadQuestions();
  }

  Future<void> loadQuestions() async {
    if (projectId.isEmpty) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    try {
      final list = await _repo.getClarification(projectId);
      questions.value = list;
      for (var q in list) {
        if (q['answer'] != null) {
          answers[q['id'].toString()] = q['answer'].toString();
        }
      }
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر جلب أسئلة التوضيح من الخادم');
    } finally {
      isLoading.value = false;
    }
  }

  void setAnswer(String questionId, String answer) {
    answers[questionId] = answer;
  }

  Future<void> submitAnswers() async {
    isSubmitting.value = true;
    try {
      await _repo.submitAnswers(projectId, answers);
      Get.toNamed(
        RouteNames.clientAgentWorkspace,
        arguments: {'projectId': projectId, 'projectTitle': projectTitle},
      );
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر إرسال الإجابات، يرجى المحاولة مجدداً');
    } finally {
      isSubmitting.value = false;
    }
  }
}

class ClarificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClarificationController>(() => ClarificationController());
  }
}
