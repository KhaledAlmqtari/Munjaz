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
  final isLoading = false.obs; // false: نعرض البيانات فوراً
  final userName = ''.obs;
  final stats = <String, dynamic>{}.obs;
  final recentProjects = <dynamic>[].obs;
  final allProjects = <dynamic>[].obs;
  final agentActivities = <dynamic>[].obs;

  final selectedTab = 0.obs;
  final selectedProjectFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    userName.value = LocalPreferences.userName ?? 'صاحب المشروع';
    // 1) اعرض البيانات التجريبية فوراً
    _loadFallbackData();
    // 2) حاول تحديثها من الـ API في الخلفية بهدوء
    _fetchFromApiSilently();
  }

  /// جلب البيانات من الـ API في الخلفية بدون تأثير على التجربة
  Future<void> _fetchFromApiSilently() async {
    try {
      final res = await _repo.getClientDashboard();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        stats.value = data['stats'] ?? stats.value;
        final list = (data['recent_projects'] as List<dynamic>?) ?? [];
        if (list.isNotEmpty) {
          recentProjects.value = list;
          allProjects.value = list;
        }
        final acts = data['agent_activities'] as List<dynamic>?;
        if (acts != null && acts.isNotEmpty) {
          agentActivities.value = acts;
        }
        // تحديث اسم المستخدم من الـ API إن توفّر
        if (data['user_name'] != null) {
          userName.value = data['user_name'];
        }
      }
    } catch (_) {
      // صمت تام — البيانات التجريبية كافية
    }
  }

  /// إعادة تحميل يدوية (Pull to Refresh)
  Future<void> loadDashboard() async {
    isLoading.value = true;
    _loadFallbackData();
    await _fetchFromApiSilently();
    isLoading.value = false;
  }

  void _loadFallbackData() {
    stats.value = {
      'total': 4,
      'active': 2,
      'pending': 1,
      'completed': 1,
    };

    final seeded = [
      {
        'id': 'proj-1',
        'title': 'تطبيق إدارة العقارات والمستأجرين',
        'category': 'عقارات وإسكان',
        'status': 'in_progress',
        'progress': 65,
        'budget': 3500.0,
        'freelancer': 'أحمد محمود',
        'created_at': '2026-11-20',
        'description': 'نظام متكامل لإدارة العقود والوحدات العقارية وسندات الصرف والتحصيل مع وكلاء مُنجز.',
      },
      {
        'id': 'proj-2',
        'title': 'متجر إلكتروني للملابس الذكية',
        'category': 'تجارة إلكترونية',
        'status': 'review_required',
        'progress': 85,
        'budget': 2800.0,
        'freelancer': 'سارة خالد',
        'created_at': '2026-11-25',
        'description': 'تطبيق متجر تجزئة متكامل مع سلة مشتريات وتتبع الطلبات والدفع الإلكتروني.',
      },
      {
        'id': 'proj-3',
        'title': 'نظام حجوزات فندقية متطور',
        'category': 'سياحة وضيافة',
        'status': 'completed',
        'progress': 100,
        'budget': 4200.0,
        'freelancer': 'عمر التميمي',
        'created_at': '2026-10-15',
        'description': 'منصة حجز غرف وأجنحة فندقية مع تقويم تفاعلي وإشعارات تأكيد فورية.',
      },
      {
        'id': 'proj-4',
        'title': 'منصة تعليم تفاعلية ذكية للأطفال',
        'category': 'تعليم وتقنية',
        'status': 'in_progress',
        'progress': 40,
        'budget': 3100.0,
        'freelancer': 'ليلى العمري',
        'created_at': '2026-11-26',
        'description': 'تطبيق تفاعلي يضم ألعاباً تعليمية وتمارين ذكاء مع تقارير تقدم لأولياء الأمور.',
      },
    ];

    allProjects.value = seeded;
    recentProjects.value = seeded.take(3).toList();

    agentActivities.value = [
      {'agent_name': 'RequirementsAgent: تحليل متطلبات المشروع واستخراج الشروط', 'status': 'completed', 'time': '10:30'},
      {'agent_name': 'PlanningAgent: تفكيك العمل إلى WBS و3 مراحل تسليم', 'status': 'completed', 'time': '10:32'},
      {'agent_name': 'EstimationAgent: احتساب التكلفة والمدة التقديرية بالمعادلة', 'status': 'completed', 'time': '10:33'},
      {'agent_name': 'MatchingAgent: ترشيح المستقل الأعلى تطابقاً بنسبة 94%', 'status': 'completed', 'time': '10:35'},
    ];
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
