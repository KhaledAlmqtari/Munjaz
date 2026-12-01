// ============================================================
// opportunities_controller.dart
// Controller لشاشة الفرص المتاحة للمستقلين (Opportunities)
// يعرض قائمة الفرص فوراً من بيانات محلية
// ثم يحاول تحديث البيانات من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// Controller لشاشة الفرص المتاحة
class OpportunitiesController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final isLoading = true.obs;
  final hasError = false.obs;
  final opportunities = <Map<String, dynamic>>[].obs;
  final selectedOpportunity = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    loadOpportunities();
  }

  Future<void> loadOpportunities() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final res = await _api.getOpportunities();
      opportunities.value = res.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// الانتقال لصفحة تفاصيل الفرصة
  void viewDetails(Map<String, dynamic> opp) {
    selectedOpportunity.value = opp;
    Get.toNamed(AppRoutes.opportunityDetails, arguments: opp);
  }

  /// قبول فرصة المشروع والتقديم عليها
  Future<void> applyForOpportunity(Map<String, dynamic> opp) async {
    try {
      final targetId = opp['invitation_id']?.toString() ?? opp['id']?.toString() ?? '';
      await _api.respondOpportunity(targetId, 'accepted');
      Get.back();
      Get.snackbar(
        'تم قبول الفرصة ✓',
        'تم قبول "${opp['title']}" بنجاح وإضافته لمشاريعك النشطة',
        snackPosition: SnackPosition.BOTTOM,
      );
      await loadOpportunities();
    } catch (_) {
      Get.snackbar(
        'تعذر إرسال الرد',
        'حدث خطأ أثناء قبول الفرصة، يرجى المحاولة مجدداً',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// الاعتذار عن الفرصة
  Future<void> declineOpportunity(Map<String, dynamic> opp) async {
    try {
      final targetId = opp['invitation_id']?.toString() ?? opp['id']?.toString() ?? '';
      await _api.respondOpportunity(targetId, 'declined');
      Get.back();
      Get.snackbar(
        'تم الاعتذار',
        'تم تسجيل اعتذارك عن "${opp['title']}"',
        snackPosition: SnackPosition.BOTTOM,
      );
      await loadOpportunities();
    } catch (_) {
      Get.snackbar(
        'خطأ',
        'تعذر تسجيل الاعتذار، يرجى المحاولة مجدداً',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class OpportunitiesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OpportunitiesController>(() => OpportunitiesController());
  }
}
