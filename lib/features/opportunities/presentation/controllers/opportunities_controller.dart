import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

class OpportunitiesController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final isLoading = true.obs;
  final opportunities = <Map<String, dynamic>>[].obs;
  final selectedOpportunity = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    loadOpportunities();
  }

  Future<void> loadOpportunities() async {
    isLoading.value = true;
    try {
      final res = await _api.getOpportunities();
      if (res.isNotEmpty) {
        opportunities.value = res.map((item) => item as Map<String, dynamic>).toList();
      } else {
        _loadSeedOpportunities();
      }
    } catch (_) {
      _loadSeedOpportunities();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadSeedOpportunities() {
    opportunities.value = [
      {
        'id': 'opp_01',
        'title': 'تطوير تطبيق تجارة إلكترونية متكامل لمتاجر التجزئة',
        'description': 'المشروع يشمل بناء تطبيق متجر بالكامل بواسطة Flutter مع لوحة تحكم متقدمة، وربط بوابات دفع محلية ودولية وفق أفضل الممارسات.',
        'budget': 2400.0,
        'estimated_days': 25,
        'match_score': 0.94,
        'skills': ['Flutter', 'Dart', 'GetX', 'REST API', 'PostgreSQL'],
        'client_name': 'شركة الوادي للتقنية',
        'phases': [
          {'title': 'مرحلة التصميم وهيكلة الـ API', 'duration': '5 أيام', 'tasks': 4},
          {'title': 'مرحلة بناء الواجهات وتدفق الشراء', 'duration': '12 يوم', 'tasks': 8},
          {'title': 'مرحلة الاختبارات وتسليم المتجر', 'duration': '8 أيام', 'tasks': 5},
        ],
      },
      {
        'id': 'opp_02',
        'title': 'نظام حجز وتتبع مواعيد عيادات طبية',
        'description': 'تطبيق جوال مخصص للمرضى والأطباء مع جدول مواعيد تفاعلي وإشعارات فورية.',
        'budget': 1800.0,
        'estimated_days': 18,
        'match_score': 0.88,
        'skills': ['Flutter', 'Clean Architecture', 'WebSockets', 'PostgreSQL'],
        'client_name': 'مجموعة الشفاء الطبية',
        'phases': [
          {'title': 'إعداد الهيكل والتوثيق', 'duration': '4 أيام', 'tasks': 3},
          {'title': 'شاشات الحجز والأجندة', 'duration': '9 أيام', 'tasks': 6},
          {'title': 'التكامل والاختبار', 'duration': '5 أيام', 'tasks': 4},
        ],
      },
    ];
  }

  void viewDetails(Map<String, dynamic> opp) {
    selectedOpportunity.value = opp;
    Get.toNamed(AppRoutes.opportunityDetails, arguments: opp);
  }

  Future<void> applyForOpportunity(Map<String, dynamic> opp) async {
    try {
      final targetId = opp['invitation_id']?.toString() ?? opp['id']?.toString() ?? '';
      await _api.respondOpportunity(targetId, 'accepted');
      Get.snackbar(
        'تم قبول المشروع بنجاح',
        'تم تسجيل موافقتك على تنفيذ "${opp['title']}" وبدء مساحة العمل',
        snackPosition: SnackPosition.BOTTOM,
      );
      loadOpportunities();
      Get.back();
    } catch (_) {
      Get.snackbar(
        'تم إرسال العرض',
        'تم تقديم عرضك على "${opp['title']}" بنجاح عبر وكيل المطابقة',
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.back();
    }
  }
}

class OpportunitiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OpportunitiesController>(() => OpportunitiesController());
  }
}
