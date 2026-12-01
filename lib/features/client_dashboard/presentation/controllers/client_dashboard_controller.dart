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

  /// جلب البيانات الفورية من التخزين المحلي مع التحديث الصامت من الـ API
  Future<void> loadDashboard() async {
    hasError.value = false;
    errorMessage.value = '';
    isLoading.value = false;
    _loadLocalOrSeedData();

    try {
      final res = await _repo.getClientDashboard();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'] as Map<String, dynamic>;
        final rawStats = data['stats'];
        if (rawStats is Map) {
          stats.assignAll(Map<String, dynamic>.from(rawStats));
        }
        recentProjects.value = (data['recent_projects'] as List<dynamic>?) ?? recentProjects;
        allProjects.value = recentProjects.toList();
        agentActivities.value = (data['agent_activities'] as List<dynamic>?) ?? agentActivities;
        if (data['user_name'] != null) {
          userName.value = data['user_name'].toString();
        }
      }
      try {
        final projectsList = await _repo.getProjects();
        if (projectsList.isNotEmpty) {
          allProjects.value = projectsList;
        }
      } catch (_) {}
    } catch (_) {
      // في وضع عدم الاتصال نبقى على البيانات المحلية والمشاريع المنشأة محلياً بدون أي خطأ
      _loadLocalOrSeedData();
    }
  }

  void _loadLocalOrSeedData() {
    final localProjects = LocalPreferences.getLocalProjects();
    final seedProjects = <Map<String, dynamic>>[
      {
        'id': 'proj-1',
        'title': 'تطبيق إدارة العقارات والمستأجرين',
        'category': 'العقارات',
        'status': 'in_progress',
        'budget_max': 3500,
        'progress': 65,
      },
      {
        'id': 'proj-2',
        'title': 'منصة التجارة الإلكترونية الذكية',
        'category': 'التجارة الإلكترونية',
        'status': 'completed',
        'budget_max': 2800,
        'progress': 100,
      },
    ];

    final merged = <Map<String, dynamic>>[
      ...localProjects,
      ...seedProjects.where(
        (s) => !localProjects.any((l) => l['id']?.toString() == s['id']),
      ),
    ];

    recentProjects.value = merged;
    allProjects.value = merged;

    final activeCount = merged.where((p) => normalizeStatus(p['status']) == 'in_progress').length;
    final pendingCount = merged.where((p) => normalizeStatus(p['status']) == 'review_required').length;
    final completedCount = merged.where((p) => normalizeStatus(p['status']) == 'completed').length;

    stats.assignAll({
      'total': merged.length,
      'active': activeCount,
      'pending': pendingCount,
      'completed': completedCount,
    });

    agentActivities.value = [
      {'agent_name': 'وكيل المتطلبات — تحليل متكامل للأفكار', 'time': 'الآن'},
      {'agent_name': 'وكيل التخطيط — تقسيم المراحل والمهام', 'time': 'منذ 5 دقائق'},
    ];
  }

  /// توحيد حالات المشاريع لتتطابق بدقة مع تبويبات الفلترة
  static String normalizeStatus(dynamic rawStatus) {
    final s = (rawStatus ?? 'in_progress').toString().toLowerCase().trim();
    if (s == 'completed' || s == 'done') return 'completed';
    if (s == 'review_required' || s == 'clarification' || s == 'pending' || s == 'submitted') {
      return 'review_required';
    }
    return 'in_progress';
  }

  List<dynamic> get filteredProjects {
    if (selectedProjectFilter.value == 'all') return allProjects;
    return allProjects
        .where((p) => normalizeStatus(p['status']) == selectedProjectFilter.value)
        .toList();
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
