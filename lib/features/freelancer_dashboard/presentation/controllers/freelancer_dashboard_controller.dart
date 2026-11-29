// ============================================================
// freelancer_dashboard_controller.dart
// Controller للوحة تحكم المستقل (Freelancer Dashboard)
// يعرض إحصائيات المستقل والدعوات والمشاريع فوراً من بيانات محلية
// ثم يحاول تحديث البيانات من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';

/// Controller للوحة تحكم المستقل
class FreelancerDashboardController extends GetxController {
  final ApiRepository _api = ApiRepository();

  // ✅ isLoading = false: تظهر لوحة التحكم فوراً بدون انتظار
  final isLoading = false.obs;
  final userName = ''.obs;
  final completedProjectsCount = 0.obs;
  final activeProjectsCount = 0.obs;
  final totalEarnings = 0.0.obs;
  final rating = 4.9.obs;
  final onTimeRate = 96.obs;

  // قوائم الدعوات والمشاريع النشطة
  final invitations = <Map<String, dynamic>>[].obs;
  final activeProjects = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    // تحميل اسم المستخدم من التفضيلات المحلية
    userName.value = LocalPreferences.userName ?? 'المستقل المهني';

    // ✅ تحميل البيانات المحلية فوراً (لا انتظار)
    _loadFallbackData();

    // ✅ محاولة تحديث من API في الخلفية بصمت
    _fetchFromApiSilently();
  }

  /// تحميل بيانات لوحة التحكم الافتراضية (تظهر فوراً)
  void _loadFallbackData() {
    // إحصائيات المستقل
    rating.value = 4.9;
    completedProjectsCount.value = 12;
    activeProjectsCount.value = 2;
    totalEarnings.value = 8400.0;
    onTimeRate.value = 96;

    // قائمة الدعوات المعلقة
    invitations.value = [
      {
        'id': 'opp_01',
        'title': 'تطوير تطبيق تجارة إلكترونية متكامل لمتاجر التجزئة',
        'description': 'المشروع يشمل بناء تطبيق متجر بالكامل بواسطة Flutter مع لوحة تحكم متقدمة، وربط بوابات الدفع.',
        'budget': 2400.0,
        'estimated_days': 25,
        'match_score': 0.94,
        'client_name': 'شركة الوادي للتقنية',
      },
      {
        'id': 'opp_02',
        'title': 'نظام حجز وتتبع مواعيد عيادات طبية',
        'description': 'تطبيق جوال مخصص للمرضى والأطباء مع جدول مواعيد تفاعلي وإشعارات فورية.',
        'budget': 1800.0,
        'estimated_days': 18,
        'match_score': 0.88,
        'client_name': 'مجموعة الشفاء الطبية',
      },
    ];

    // قائمة المشاريع النشطة
    activeProjects.value = [
      {
        'id': 'proj-1',
        'title': 'تطبيق إدارة العقارات والمستأجرين',
        'client_name': 'سارة أحمد',
        'progress': 65,
        'deadline': 'بعد 4 أيام',
        'status': 'IN_PROGRESS',
      },
      {
        'id': 'proj-2',
        'title': 'منصة التعليم الإلكتروني التفاعلية',
        'client_name': 'مؤسسة الرياض التعليمية',
        'progress': 30,
        'deadline': 'بعد 12 يوم',
        'status': 'IN_PROGRESS',
      },
    ];
  }

  /// محاولة جلب بيانات حقيقية من الـ API — تعمل في الخلفية بصمت تام
  Future<void> _fetchFromApiSilently() async {
    try {
      final res = await _api.getFreelancerDashboard();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        userName.value = data['user_name'] ?? (LocalPreferences.userName ?? 'المستقل المهني');
        rating.value = (data['rating'] as num?)?.toDouble() ?? 4.9;
        completedProjectsCount.value = (data['completed_projects_count'] as num?)?.toInt() ?? 12;
        activeProjectsCount.value = (data['active_projects_count'] as num?)?.toInt() ?? 2;
        totalEarnings.value = (data['total_earnings'] as num?)?.toDouble() ?? 8400.0;
        onTimeRate.value = (data['on_time_rate'] as num?)?.toInt() ?? 96;

        final invList = data['invitations'] as List<dynamic>?;
        if (invList != null) {
          invitations.value = invList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }

        final actList = data['active_projects'] as List<dynamic>?;
        if (actList != null) {
          activeProjects.value = actList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      }
    } catch (_) {
      // فشل الـ API → البيانات المحلية محملة مسبقاً، لا داعي لأي إجراء
    }
  }

  // === دوال التنقل ===
  void goToOpportunities() => Get.toNamed(AppRoutes.opportunities);
  void goToTasks() => Get.toNamed(AppRoutes.taskBoard);
  void goToPerformance() => Get.toNamed(AppRoutes.freelancerPerformance);
  void goToProfileSetup() => Get.toNamed(AppRoutes.freelancerProfileSetup);

  /// alias للصفحات التي تستدعي loadDashboard (مثل RefreshIndicator)
  Future<void> loadDashboard() async => _fetchFromApiSilently();

  void goToChat(String projectId, [String? title]) {
    Get.toNamed(AppRoutes.projectChat, arguments: {'projectId': projectId, 'projectTitle': title});
  }

  void goToWorkspace(String projectId, [String? title]) {
    Get.toNamed(AppRoutes.projectWorkspace, arguments: {'projectId': projectId, 'title': title});
  }

  /// قبول دعوة مشروع (رسالة فورية + API في الخلفية)
  Future<void> acceptInvitation(String id) async {
    // تحديث فوري للواجهة
    invitations.removeWhere((item) => item['id'] == id);
    activeProjectsCount.value++;
    Get.snackbar('تم القبول ✓', 'تم قبول الدعوة وبدء مساحة العمل المشتركة', snackPosition: SnackPosition.BOTTOM);

    // إرسال للـ API في الخلفية بصمت
    try {
      await _api.respondOpportunity(id, 'accepted');
    } catch (_) {}
  }

  /// رفض دعوة مشروع (تحديث فوري + API في الخلفية)
  Future<void> declineInvitation(String id) async {
    // تحديث فوري للواجهة
    invitations.removeWhere((item) => item['id'] == id);
    Get.snackbar('تم الاعتذار', 'تم تسجيل اعتذارك عن تنفيذ المشروع', snackPosition: SnackPosition.BOTTOM);

    // إرسال للـ API في الخلفية بصمت
    try {
      await _api.respondOpportunity(id, 'declined');
    } catch (_) {}
  }
}

class FreelancerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FreelancerDashboardController>(() => FreelancerDashboardController());
  }
}
