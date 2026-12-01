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

  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final userName = ''.obs;
  final completedProjectsCount = 0.obs;
  final activeProjectsCount = 0.obs;
  final totalEarnings = 0.0.obs;
  final rating = 0.0.obs;
  final onTimeRate = 0.obs;

  // قوائم الدعوات والمشاريع النشطة
  final invitations = <Map<String, dynamic>>[].obs;
  final activeProjects = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    userName.value = LocalPreferences.userName ?? 'المستقل المهني';
    loadDashboard();
  }

  /// جلب بيانات حقيقية من الـ API
  Future<void> loadDashboard() async {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
    try {
      final res = await _api.getFreelancerDashboard();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        userName.value = data['user_name'] ?? (LocalPreferences.userName ?? 'المستقل المهني');
        rating.value = (data['rating'] as num?)?.toDouble() ?? 0.0;
        completedProjectsCount.value = (data['completed_projects_count'] as num?)?.toInt() ?? 0;
        activeProjectsCount.value = (data['active_projects_count'] as num?)?.toInt() ?? 0;
        totalEarnings.value = (data['total_earnings'] as num?)?.toDouble() ?? 0.0;
        onTimeRate.value = (data['on_time_rate'] as num?)?.toInt() ?? 0;

        final invList = data['invitations'] as List<dynamic>? ?? [];
        invitations.value = invList.map((e) => Map<String, dynamic>.from(e as Map)).toList();

        final actList = data['active_projects'] as List<dynamic>? ?? [];
        activeProjects.value = actList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {
      hasError.value = true;
      errorMessage.value = 'تعذر تحميل لوحة تحكم المستقل، يرجى المحاولة مجدداً';
    } finally {
      isLoading.value = false;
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

  /// قبول دعوة مشروع عبر الـ API
  Future<void> acceptInvitation(String id) async {
    try {
      await _api.respondOpportunity(id, 'accepted');
      Get.snackbar('تم القبول ✓', 'تم قبول الدعوة وبدء مساحة العمل المشتركة', snackPosition: SnackPosition.BOTTOM);
      await loadDashboard();
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر قبول الدعوة، يرجى المحاولة مجدداً', snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// رفض دعوة مشروع عبر الـ API
  Future<void> declineInvitation(String id) async {
    try {
      await _api.respondOpportunity(id, 'declined');
      Get.snackbar('تم الاعتذار', 'تم تسجيل اعتذارك عن تنفيذ المشروع', snackPosition: SnackPosition.BOTTOM);
      await loadDashboard();
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر تسجيل الاعتذار، يرجى المحاولة مجدداً', snackPosition: SnackPosition.BOTTOM);
    }
  }
}

class FreelancerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FreelancerDashboardController>(() => FreelancerDashboardController());
  }
}
