import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';

class FreelancerDashboardController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final isLoading = true.obs;
  final userName = ''.obs;
  final completedProjectsCount = 0.obs;
  final activeProjectsCount = 0.obs;
  final totalEarnings = 0.0.obs;
  final rating = 4.9.obs;
  final onTimeRate = 96.obs;

  final invitations = <Map<String, dynamic>>[].obs;
  final activeProjects = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    userName.value = LocalPreferences.userName ?? 'المستقل المهني';
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    try {
      final res = await _api.getFreelancerDashboard();
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        userName.value = data['user_name'] ?? (LocalPreferences.userName ?? 'المستقل المهني');
        rating.value = (data['rating'] as num?)?.toDouble() ?? 4.9;
        completedProjectsCount.value = (data['completed_projects_count'] as num?)?.toInt() ?? 0;
        activeProjectsCount.value = (data['active_projects_count'] as num?)?.toInt() ?? 0;
        totalEarnings.value = (data['total_earnings'] as num?)?.toDouble() ?? 0.0;
        onTimeRate.value = (data['on_time_rate'] as num?)?.toInt() ?? 96;

        final invList = data['invitations'] as List<dynamic>?;
        if (invList != null) {
          invitations.value = invList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }

        final actList = data['active_projects'] as List<dynamic>?;
        if (actList != null) {
          activeProjects.value = actList.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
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

    activeProjects.value = [
      {
        'id': 'proj-1',
        'title': 'تطبيق إدارة العقارات والمستأجرين',
        'client_name': 'سارة أحمد',
        'progress': 65,
        'deadline': 'بعد 4 أيام',
        'status': 'IN_PROGRESS',
      },
    ];
  }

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

  Future<void> acceptInvitation(String id) async {
    try {
      await _api.respondOpportunity(id, 'accepted');
      Get.snackbar('تم القبول بنجاح', 'تم قبول دعوة المشروع وبدء مساحة العمل المشتركة', snackPosition: SnackPosition.BOTTOM);
      loadDashboard();
    } catch (e) {
      invitations.removeWhere((item) => item['id'] == id);
      activeProjectsCount.value++;
      Get.snackbar('تم القبول', 'تم قبول الدعوة والانتقال للمشروع', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> declineInvitation(String id) async {
    try {
      await _api.respondOpportunity(id, 'declined');
      Get.snackbar('تم الاعتذار', 'تم تسجيل اعتذارك عن تنفيذ المشروع', snackPosition: SnackPosition.BOTTOM);
      loadDashboard();
    } catch (_) {
      invitations.removeWhere((item) => item['id'] == id);
    }
  }
}

class FreelancerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FreelancerDashboardController>(() => FreelancerDashboardController());
  }
}
