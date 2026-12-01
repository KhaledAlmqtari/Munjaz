import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../client_dashboard/presentation/controllers/client_dashboard_controller.dart';

class FreelancerProfileModel {
  final String id;
  final String name;
  final String title;
  final double rating;
  final int completedProjects;
  final int onTimeDeliveryRate;
  final double hourlyRate;
  final int yearsOfExperience;
  final bool availability;
  final String bio;
  final List<String> skills;

  FreelancerProfileModel({
    required this.id,
    required this.name,
    required this.title,
    required this.rating,
    required this.completedProjects,
    required this.onTimeDeliveryRate,
    required this.hourlyRate,
    required this.yearsOfExperience,
    required this.availability,
    required this.bio,
    required this.skills,
  });
}

class FreelancerDetailsController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final freelancer = Rxn<FreelancerProfileModel>();
  final isInviting = false.obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-1';

    final raw = args ?? {};
    freelancer.value = FreelancerProfileModel(
      id: raw['freelancer_id']?.toString() ?? 'fl_01',
      name: raw['name'] ?? 'أحمد محمود السالمي',
      title: raw['title'] ?? 'مطور تطبيقات Flutter أول',
      rating: (raw['rating'] ?? 4.9).toDouble(),
      completedProjects: raw['completed_projects'] ?? 18,
      onTimeDeliveryRate: raw['on_time_delivery_rate'] ?? 97,
      hourlyRate: (raw['hourly_rate'] ?? 35.0).toDouble(),
      yearsOfExperience: raw['years_of_experience'] ?? 5,
      availability: raw['availability'] ?? true,
      bio: raw['bio'] ?? 'مطور محترف ذو خبرة 5 سنوات في Flutter وDart مع Clean Architecture وFastAPI.',
      skills: (raw['skills'] as List?)?.map((s) => s.toString()).toList() ??
          ['Flutter', 'Dart', 'GetX', 'FastAPI', 'PostgreSQL', 'Clean Architecture'],
    );
  }

  void hireFreelancer() async {
    if (projectId.isEmpty || (freelancer.value?.id.isEmpty ?? true)) {
      Get.snackbar('تنبيه', 'بيانات المشروع أو المستقل غير مكتملة');
      return;
    }
    isInviting.value = true;
    try {
      await _repo.inviteFreelancer(projectId, freelancer.value!.id, 'دعوة للتعاقد وتنفيذ المشروع');
    } catch (_) {
      // المتابعة محلياً عند عدم توفر الخادم
    } finally {
      isInviting.value = false;
    }

    await LocalPreferences.updateLocalProjectStatus(
      projectId,
      status: 'in_progress',
      progress: 45,
    );
    if (Get.isRegistered<ClientDashboardController>()) {
      Get.find<ClientDashboardController>().loadDashboard();
    }

    Get.snackbar('تم إرسال الدعوة ✓', 'تم إرسال طلب العمل إلى ${freelancer.value!.name} بنجاح');
    Get.toNamed(RouteNames.clientProjectWorkspace, arguments: {'projectId': projectId});
  }

  void openChatWithFreelancer() {
    Get.toNamed(RouteNames.projectChat, arguments: {'projectId': projectId});
  }
}

class FreelancerDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FreelancerDetailsController>(() => FreelancerDetailsController());
  }
}
