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

  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final userName = ''.obs;
  final completedProjectsCount = 12.obs;
  final activeProjectsCount = 2.obs;
  final totalEarnings = 8400.0.obs;
  final rating = 4.9.obs;
  final onTimeRate = 96.obs;

  // قوائم الدعوات والمشاريع النشطة
  final invitations = <Map<String, dynamic>>[].obs;
  final activeProjects = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    userName.value = LocalPreferences.userName ?? 'المستقل المهني';
    loadDashboard();
  }

  void _loadFallbackData() {
    rating.value = 4.9;
    completedProjectsCount.value = 12;
    totalEarnings.value = 8400.0;
    onTimeRate.value = 96;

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

    final localActive = LocalPreferences.getLocalProjects()
        .where((p) => (p['status'] ?? '').toString().toLowerCase() == 'in_progress')
        .map((p) => {
              'id': p['id']?.toString() ?? 'proj-1',
              'title': p['title']?.toString() ?? 'مشروع نشط',
              'client_name': 'صاحب المشروع',
              'progress': p['progress'] ?? 40,
              'deadline': p['deadline'] ?? 'قريباً',
              'status': 'IN_PROGRESS',
            })
        .toList();

    final seedActive = <Map<String, dynamic>>[
      {
        'id': 'proj-1',
        'title': 'تطبيق إدارة العقارات والمستأجرين',
        'client_name': 'سارة أحمد',
        'progress': 65,
        'deadline': 'بعد 4 أيام',
        'status': 'IN_PROGRESS',
      },
    ];

    activeProjects.value = [
      ...localActive,
      ...seedActive.where((s) => !localActive.any((l) => l['id'] == s['id'])),
    ];
    activeProjectsCount.value = activeProjects.length;
  }

  /// جلب البيانات الفورية مع التحديث الصامت من الـ API
  Future<void> loadDashboard() async {
    hasError.value = false;
    errorMessage.value = '';
    isLoading.value = false;
    _loadFallbackData();

    try {
      final res = await _api.getFreelancerDashboard();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        userName.value = data['user_name'] ?? (LocalPreferences.userName ?? 'المستقل المهني');
        rating.value = (data['rating'] as num?)?.toDouble() ?? 4.9;
        completedProjectsCount.value = (data['completed_projects_count'] as num?)?.toInt() ?? 12;
        activeProjectsCount.value = (data['active_projects_count'] as num?)?.toInt() ?? activeProjects.length;
        totalEarnings.value = (data['total_earnings'] as num?)?.toDouble() ?? 8400.0;
        onTimeRate.value = (data['on_time_rate'] as num?)?.toInt() ?? 96;

        final invList = data['invitations'] as List<dynamic>?;
        if (invList != null && invList.isNotEmpty) {
          invitations.value = invList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }

        final actList = data['active_projects'] as List<dynamic>?;
        if (actList != null && actList.isNotEmpty) {
          activeProjects.value = actList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      }
    } catch (_) {
      // البيانات المحلية معروضة مسبقاً بدون أي خطأ
    }
  }

  // === دوال التنقل ===
  void goToOpportunities() => Get.toNamed(AppRoutes.opportunities);
  void goToTasks() => Get.toNamed(AppRoutes.taskBoard);
  void goToPerformance() => Get.toNamed(AppRoutes.freelancerPerformance);
  void goToProfileSetup() => Get.toNamed(AppRoutes.freelancerProfileSetup);

  void goToChat(String projectId, [String? title]) {
    Get.toNamed(AppRoutes.projectChat, arguments: {'projectId': projectId, 'projectTitle': title});
  }

  void goToWorkspace(String projectId, [String? title]) {
    Get.toNamed(AppRoutes.projectWorkspace, arguments: {'projectId': projectId, 'title': title});
  }

  /// قبول دعوة مشروع
  Future<void> acceptInvitation(String id) async {
    final inv = invitations.firstWhereOrNull((item) => item['id'] == id);
    invitations.removeWhere((item) => item['id'] == id);
    if (inv != null) {
      activeProjects.insert(0, {
        'id': inv['id'] ?? 'proj-1',
        'title': inv['title'] ?? 'مشروع جديد',
        'client_name': inv['client_name'] ?? 'صاحب المشروع',
        'progress': 10,
        'deadline': 'بعد ${inv['estimated_days'] ?? 20} يوم',
        'status': 'IN_PROGRESS',
      });
    }
    activeProjectsCount.value = activeProjects.length;
    Get.snackbar('تم القبول بنجاح ✓', 'تم قبول دعوة المشروع وبدء مساحة العمل المشتركة', snackPosition: SnackPosition.BOTTOM);

    try {
      await _api.respondOpportunity(id, 'accepted');
    } catch (_) {}
  }

  /// رفض دعوة مشروع
  Future<void> declineInvitation(String id) async {
    invitations.removeWhere((item) => item['id'] == id);
    Get.snackbar('تم الاعتذار', 'تم تسجيل اعتذارك عن تنفيذ المشروع', snackPosition: SnackPosition.BOTTOM);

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
