import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// AnalysisReportController - وحدة تحكم تقرير تحليل المتطلبات
///
/// يعرض المتطلبات الوظيفية وغير الوظيفية فوراً باستخدام Demo data،
/// مع جلب بيانات حقيقية من الـ API في الخلفية.
class AnalysisReportController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = true.obs;
  final isApproving = false.obs;
  final requirements = <dynamic>[].obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? '';
    projectTitle = args?['projectTitle']?.toString() ?? 'مشروعك';
    loadRequirements();
  }

  Future<void> loadRequirements() async {
    if (projectId.isEmpty) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    try {
      final list = await _repo.getRequirements(projectId);
      requirements.value = list;
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر تحميل تقرير المتطلبات من الخادم');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> approveAndProceed() async {
    isApproving.value = true;
    try {
      await _repo.approveProject(projectId);
      Get.toNamed(
        RouteNames.clientProjectPlan,
        arguments: {'projectId': projectId, 'projectTitle': projectTitle},
      );
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر اعتماد المتطلبات وتشغيل الخطة');
    } finally {
      isApproving.value = false;
    }
  }
}

class AnalysisReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AnalysisReportController>(() => AnalysisReportController());
  }
}
