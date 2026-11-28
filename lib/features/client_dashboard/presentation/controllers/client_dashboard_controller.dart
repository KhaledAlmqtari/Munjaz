import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';

class ClientDashboardController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final userName = ''.obs;
  final stats = <String, dynamic>{}.obs;
  final recentProjects = <dynamic>[].obs;
  final allProjects = <dynamic>[].obs;
  final agentActivities = <dynamic>[].obs;

  final selectedTab = 0.obs; // 0: Home Dashboard, 1: My Projects
  final selectedProjectFilter = 'all'.obs; // 'all', 'in_progress', 'review_required', 'completed'

  @override
  void onInit() {
    super.onInit();
    userName.value = LocalPreferences.userName ?? 'صاحب المشروع';
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    try {
      final res = await _repo.getClientDashboard();
      if (res['success'] == true && res['data'] != null) {
        stats.value = res['data']['stats'] ?? {'total': 0, 'active': 0, 'pending': 0, 'completed': 0};
        final list = (res['data']['recent_projects'] as List<dynamic>?) ?? [];
        recentProjects.value = list;
        allProjects.value = list;
        agentActivities.value = res['data']['agent_activities'] ?? [];
      } else {
        _loadFallbackData();
      }
    } catch (_) {
      _loadFallbackData();
    } finally {
      isLoading.value = false;
    }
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
    if (selectedProjectFilter.value == 'all') {
      return allProjects;
    }
    return allProjects.where((p) => p['status'] == selectedProjectFilter.value).toList();
  }

  void filterProjects(String status) {
    selectedProjectFilter.value = status;
  }

  void goToCreateProject() => Get.toNamed(RouteNames.clientProjectCreate);
  void goToNotifications() => Get.toNamed(RouteNames.notifications);
  void goToSettings() => Get.toNamed(RouteNames.profileSettings);
  void goToAgents() => Get.toNamed(RouteNames.clientAgentWorkspace);

  void goToProjectWorkspace(String id, [String? title]) {
    Get.toNamed(RouteNames.clientProjectWorkspace, arguments: {'projectId': id, 'title': title});
  }

  void goToChat(String id, [String? title]) {
    Get.toNamed(RouteNames.projectChat, arguments: {'projectId': id, 'projectTitle': title});
  }

  void goToPlan(String id, [String? title]) {
    Get.toNamed(RouteNames.clientProjectPlan, arguments: {'projectId': id, 'projectTitle': title});
  }

  void goToDeliverables(String id, [String? title]) {
    Get.toNamed(RouteNames.clientDeliverablesReview, arguments: {'projectId': id, 'projectTitle': title});
  }
}

class ClientDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ClientDashboardController>(() => ClientDashboardController());
  }
}
