import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// ClarificationController - وحدة تحكم الأسئلة التوضيحية
///
/// يعرض أسئلة توضيحية ذكية مُولّدة بناءً على وصف المشروع،
/// مع دعم وضع Demo الفوري عند غياب الاتصال بالخادم.
class ClarificationController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = false.obs; // يبدأ بـ false — نعرض البيانات فوراً
  final isSubmitting = false.obs;
  final questions = <dynamic>[].obs;
  final answers = <String, String>{}.obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-demo';
    projectTitle = args?['projectTitle'] ?? 'مشروعك';

    // 1) اعرض أسئلة Demo فوراً
    _loadDemoQuestions();
    // 2) حاول جلب أسئلة حقيقية من الـ API في الخلفية
    _fetchFromApiSilently();
  }

  void _loadDemoQuestions() {
    questions.value = [
      {
        'id': 'q1',
        'question': 'هل يوجد أكثر من مستخدم بصلاحيات مختلفة في التطبيق؟',
        'options': ['نعم، أدوار متعددة', 'لا، مستخدم واحد فقط'],
        'type': 'single_choice',
      },
      {
        'id': 'q2',
        'question': 'هل يحتاج التطبيق إلى عمل بدون إنترنت (Offline Mode)؟',
        'options': ['نعم، ضروري', 'لا، الإنترنت متوفر دائماً', 'جزئي (بيانات محلية مؤقتة)'],
        'type': 'single_choice',
      },
      {
        'id': 'q3',
        'question': 'ما منصة النشر المستهدفة؟',
        'options': ['iOS و Android معاً', 'Android فقط', 'iOS فقط', 'ويب + جوال'],
        'type': 'single_choice',
      },
      {
        'id': 'q4',
        'question': 'هل تحتاج إلى إشعارات فورية (Push Notifications)؟',
        'options': ['نعم', 'لا', 'ربما لاحقاً'],
        'type': 'single_choice',
      },
      {
        'id': 'q5',
        'question': 'هل هناك تكامل مع أنظمة خارجية (بوابات دفع، خرائط، إلخ)؟',
        'options': ['نعم، أحتاج تكاملات', 'لا، التطبيق مستقل', 'غير محدد حالياً'],
        'type': 'single_choice',
      },
    ];
  }

  Future<void> _fetchFromApiSilently() async {
    try {
      final list = await _repo.getClarification(projectId);
      if (list.isNotEmpty) {
        questions.value = list;
        for (var q in list) {
          if (q['answer'] != null) {
            answers[q['id']] = q['answer'];
          }
        }
      }
    } catch (_) {
      // صمت تام — أسئلة Demo كافية
    }
  }

  void setAnswer(String questionId, String answer) {
    answers[questionId] = answer;
  }

  Future<void> submitAnswers() async {
    isSubmitting.value = true;

    // إرسال الإجابات للـ API في الخلفية
    _submitToApiSilently();

    // تأخير قصير جداً (300ms) للإحساس بالمعالجة
    await Future.delayed(const Duration(milliseconds: 300));

    isSubmitting.value = false;

    // الانتقال الفوري لمساحة عمل الوكلاء
    Get.toNamed(
      RouteNames.clientAgentWorkspace,
      arguments: {'projectId': projectId, 'projectTitle': projectTitle},
    );
  }

  Future<void> _submitToApiSilently() async {
    try {
      await _repo.submitAnswers(projectId, answers);
    } catch (_) {
      // صمت تام
    }
  }
}

class ClarificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClarificationController>(() => ClarificationController());
  }
}
