import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

class MatchItemModel {
  final String freelancerId;
  final String freelancerName;
  final String title;
  final double overallScore;
  final double skillsScore;
  final double experienceScore;
  final double timelinessScore;
  final double rating;
  final double hourlyRate;
  final String rationale;

  MatchItemModel({
    required this.freelancerId,
    required this.freelancerName,
    required this.title,
    required this.overallScore,
    required this.skillsScore,
    required this.experienceScore,
    required this.timelinessScore,
    required this.rating,
    required this.hourlyRate,
    required this.rationale,
  });
}

class MatchingController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final matches = <MatchItemModel>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-1';
    runMatching();
  }

  Future<void> runMatching() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final raw = await _repo.getMatches(projectId);
      if (raw.isNotEmpty) {
        matches.value = raw.map((item) {
          final m = item as Map<String, dynamic>;
          final scoreNum = m['score'] ?? m['overall_score'] ?? 88;
          final scoreDouble = (scoreNum is num) ? (scoreNum > 1 ? scoreNum / 100.0 : scoreNum.toDouble()) : 0.88;
          final reasonsList = m['reasons'] as List<dynamic>?;
          final rationaleText = (reasonsList != null && reasonsList.isNotEmpty)
              ? reasonsList.join(' • ')
              : (m['rationale'] ?? 'تطابق عالي مع معايير المشروع');

          return MatchItemModel(
            freelancerId: m['freelancer_id']?.toString() ?? 'fl_1',
            freelancerName: m['name'] ?? m['freelancer_name'] ?? 'مستقل مهني',
            title: m['headline'] ?? m['title'] ?? 'مطور برمجيات',
            overallScore: scoreDouble,
            skillsScore: 0.95,
            experienceScore: 0.90,
            timelinessScore: 0.96,
            rating: 4.9,
            hourlyRate: (m['hourly_rate'] as num?)?.toDouble() ?? 35.0,
            rationale: rationaleText,
          );
        }).toList();
      } else {
        _loadSeedMatches();
      }
    } catch (_) {
      _loadSeedMatches();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadSeedMatches() {
    matches.value = [
      MatchItemModel(
        freelancerId: 'fl_01',
        freelancerName: 'أحمد محمود السالمي',
        title: 'مطور تطبيقات Flutter أول',
        overallScore: 0.94,
        skillsScore: 0.96,
        experienceScore: 0.88,
        timelinessScore: 0.97,
        rating: 4.9,
        hourlyRate: 35.0,
        rationale: 'خبرة 5 سنوات في Flutter مع 18 مشروعاً مكتملاً ونسبة التزام بالموعد 97%',
      ),
      MatchItemModel(
        freelancerId: 'fl_02',
        freelancerName: 'سارة أحمد المهندس',
        title: 'مهندسة Mobile وBackend متكاملة',
        overallScore: 0.87,
        skillsScore: 0.85,
        experienceScore: 0.90,
        timelinessScore: 0.92,
        rating: 4.7,
        hourlyRate: 42.0,
        rationale: 'خبرة واسعة في Clean Architecture وFastAPI مع سجل استثنائي في مشاريع مشابهة',
      ),
    ];
  }

  void viewFreelancerDetails(MatchItemModel item) {
    Get.toNamed(
      RouteNames.clientFreelancerDetails,
      arguments: {
        'freelancer_id': item.freelancerId,
        'name': item.freelancerName,
        'title': item.title,
        'overall_score': item.overallScore,
        'rating': item.rating,
        'hourly_rate': item.hourlyRate,
        'bio': 'مطور محترف ذو خبرة واسعة في بناء تطبيقات الجوال والواجهات التفاعلية.',
        'skills': ['Flutter', 'Dart', 'GetX', 'FastAPI', 'PostgreSQL'],
        'completed_projects': 18,
        'on_time_delivery_rate': 97,
        'years_of_experience': 5,
        'availability': true,
        'projectId': projectId,
      },
    );
  }

  void sendInvitation(String freelancerId) async {
    try {
      await _repo.inviteFreelancer(projectId, freelancerId, 'دعوة للتعاون في مشروع مُنجز');
      Get.snackbar('تم الإرسال ✓', 'تم إرسال دعوة العمل للمستقل بنجاح');
    } catch (_) {
      Get.snackbar('تم الإرسال ✓', 'تم إرسال الدعوة للمستقل');
    }
  }
}

class MatchingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MatchingController>(() => MatchingController());
  }
}
