import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';

/// ClientDashboardController - وحدة تحكم لوحة تحكم العميل
///
/// استراتيجية التحميل:
/// 1. يعرض البيانات التجريبية فوراً (بدون تأخير) لتجربة مستخدم سلسة
/// 2. يحاول جلب بيانات حقيقية من الـ API في الخلفية
/// 3. إذا نجح الـ API → يحدّث البيانات بهدوء
/// 4. إذا فشل الـ API → يبقى على البيانات التجريبية بدون أي رسالة خطأ
class ClientDashboardController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final userName = ''.obs;
  final stats = <String, dynamic>{'total': 0, 'active': 0, 'pending': 0, 'completed': 0}.obs;
  final recentProjects = <dynamic>[].obs;
  final allProjects = <dynamic>[].obs;
  final agentActivities = <dynamic>[].obs;

  final selectedTab = 0.obs;
  final selectedProjectFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    userName.value = LocalPreferences.userName ?? 'صاحب المشروع';
    loadDashboard();
  }

  /// جلب البيانات الحقيقية من الـ API
  Future<void> loadDashboard() async {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
    try {
      final res = await _repo.getClientDashboard();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final rawStats = data['stats'];
        if (rawStats is Map) {
          stats.assignAll(Map<String, dynamic>.from(rawStats));
        }
        recentProjects.value = (data['recent_projects'] as List<dynamic>?) ?? [];
        allProjects.value = recentProjects.toList();
        agentActivities.value = (data['agent_activities'] as List<dynamic>?) ?? [];
        if (data['user_name'] != null) {
          userName.value = data['user_name'].toString();
        }
      }
      try {
        final projectsList = await _repo.getProjects();
        allProjects.value = projectsList;
      } catch (_) {}
    } catch (_) {
      hasError.value = true;
      errorMessage.value = 'تعذر تحميل لوحة التحكم، يرجى التحقق من الاتصال بالخادم';
    } finally {
      isLoading.value = false;
    }
  }

  List<dynamic> get filteredProjects {
    if (selectedProjectFilter.value == 'all') return allProjects;
    return allProjects.where((p) => p['status'] == selectedProjectFilter.value).toList();
  }

  void filterProjects(String status) => selectedProjectFilter.value = status;

  void goToCreateProject() => Get.toNamed(RouteNames.clientProjectCreate);
  void goToNotifications() => Get.toNamed(RouteNames.notifications);
  void goToSettings() => Get.toNamed(RouteNames.profileSettings);
  void goToAgents() => Get.toNamed(RouteNames.clientAgentWorkspace);

  void goToProjectWorkspace(String id, [String? title]) =>
      Get.toNamed(RouteNames.clientProjectWorkspace, arguments: {'projectId': id, 'title': title});

  void goToChat(String id, [String? title]) =>
      Get.toNamed(RouteNames.projectChat, arguments: {'projectId': id, 'projectTitle': title});

  void goToPlan(String id, [String? title]) =>
      Get.toNamed(RouteNames.clientProjectPlan, arguments: {'projectId': id, 'projectTitle': title});

  void goToDeliverables(String id, [String? title]) =>
      Get.toNamed(RouteNames.clientDeliverablesReview, arguments: {'projectId': id, 'projectTitle': title});
}

class ClientDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClientDashboardController>(() => ClientDashboardController());
  }
}
