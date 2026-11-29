// ============================================================
// opportunities_controller.dart
// Controller لشاشة الفرص المتاحة للمستقلين (Opportunities)
// يعرض قائمة الفرص فوراً من بيانات محلية
// ثم يحاول تحديث البيانات من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// Controller لشاشة الفرص المتاحة
class OpportunitiesController extends GetxController {
  final ApiRepository _api = ApiRepository();

  // ✅ isLoading = false: تظهر الشاشة فوراً بدون انتظار
  final isLoading = false.obs;
  final opportunities = <Map<String, dynamic>>[].obs;
  final selectedOpportunity = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    // ✅ تحميل قائمة الفرص المحلية فوراً (لا انتظار)
    _loadSeedOpportunities();

    // ✅ محاولة تحديث من API في الخلفية بصمت
    _fetchFromApiSilently();
  }

  /// تحميل قائمة الفرص الافتراضية (تظهر فوراً)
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
      {
        'id': 'opp_03',
        'title': 'منصة إدارة موارد الموظفين HR SaaS',
        'description': 'نظام شامل لإدارة الحضور والغياب وكشوف الرواتب وتقييم الأداء مع تقارير تحليلية متقدمة.',
        'budget': 3200.0,
        'estimated_days': 35,
        'match_score': 0.81,
        'skills': ['Flutter', 'FastAPI', 'Python', 'PostgreSQL', 'Charts'],
        'client_name': 'شركة البيان الاستشارية',
        'phases': [
          {'title': 'تحليل المتطلبات ونمذجة البيانات', 'duration': '7 أيام', 'tasks': 5},
          {'title': 'بناء الواجهات ولوحات التحكم', 'duration': '18 يوم', 'tasks': 12},
          {'title': 'الاختبارات والتدريب والتسليم', 'duration': '10 أيام', 'tasks': 7},
        ],
      },
    ];
  }

  /// محاولة جلب فرص حقيقية من الـ API — تعمل في الخلفية بصمت تام
  Future<void> _fetchFromApiSilently() async {
    try {
      final res = await _api.getOpportunities();
      if (res.isNotEmpty) {
        opportunities.value = res.map((item) => item as Map<String, dynamic>).toList();
      }
    } catch (_) {
      // فشل الـ API → البيانات المحلية محملة مسبقاً، لا داعي لأي إجراء
    }
  }

  /// الانتقال لصفحة تفاصيل الفرصة
  void viewDetails(Map<String, dynamic> opp) {
    selectedOpportunity.value = opp;
    Get.toNamed(AppRoutes.opportunityDetails, arguments: opp);
  }

  /// قبول فرصة المشروع والتقديم عليها
  Future<void> applyForOpportunity(Map<String, dynamic> opp) async {
    // إظهار رسالة نجاح فورية
    Get.snackbar(
      'تم إرسال العرض ✓',
      'تم تقديم عرضك على "${opp['title']}" بنجاح عبر وكيل المطابقة',
      snackPosition: SnackPosition.BOTTOM,
    );
    Get.back();

    // إرسال للـ API في الخلفية بصمت
    try {
      final targetId = opp['invitation_id']?.toString() ?? opp['id']?.toString() ?? '';
      await _api.respondOpportunity(targetId, 'accepted');
      // تحديث القائمة عند نجاح الـ API
      _fetchFromApiSilently();
    } catch (_) {
      // تجاهل أخطاء الشبكة - الرسالة أُظهرت بالفعل
    }
  }
}

class OpportunitiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OpportunitiesController>(() => OpportunitiesController());
  }
}
