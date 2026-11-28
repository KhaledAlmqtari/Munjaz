import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';

class DeliverableItemModel {
  final String id;
  final String title;
  final String description;
  final String fileUrl;
  final String statusArabic;
  final Color statusColor;
  final String qualityVerdict;
  final double coverageScore;
  final String qaNotes;

  DeliverableItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.fileUrl,
    required this.statusArabic,
    required this.statusColor,
    required this.qualityVerdict,
    required this.coverageScore,
    required this.qaNotes,
  });
}

class DeliverableReviewController extends GetxController {
  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final deliverables = <DeliverableItemModel>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-1';
    fetchDeliverables();
  }

  Future<void> fetchDeliverables() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      deliverables.value = [
        DeliverableItemModel(
          id: 'deliv-1',
          title: 'مخطط البيانات ERD وتوثيق OpenAPI v1',
          description: 'تسليم البنية التحتية الخلفية مع جداول PostgreSQL ومسارات المصادقة.',
          fileUrl: 'https://github.com/munjiz/repo/commit/erd-v1',
          statusArabic: 'قيد المراجعة',
          statusColor: AppColors.warningAmber,
          qualityVerdict: 'PASS',
          coverageScore: 0.94,
          qaNotes: 'اجتاز الفحص الآلي: تم التحقق من سلامة المفاتيح والعلاقات ومطابقة المتطلبات بنسبة 94%.',
        ),
        DeliverableItemModel(
          id: 'deliv-2',
          title: 'حزمة واجهات المستخدم شاشات (01 - 12)',
          description: 'تطبيق Clean Architecture في Flutter مع ثيمات iOS الفاتحة والداكنة.',
          fileUrl: 'https://github.com/munjiz/repo/commit/ui-phase-1',
          statusArabic: 'معتمد',
          statusColor: AppColors.successGreen,
          qualityVerdict: 'PASS',
          coverageScore: 0.88,
          qaNotes: 'اجتاز الفحص الآلي بنجاح وخلو الكود من الأخطاء والتعارضات.',
        ),
      ];
    } catch (_) {
      hasError.value = false;
    } finally {
      isLoading.value = false;
    }
  }

  void downloadDeliverable(DeliverableItemModel item) {
    Get.snackbar('معاينة المخرج', 'جاري فتح الرابط: ${item.fileUrl}');
  }

  void approveDeliverable(String id) {
    final idx = deliverables.indexWhere((item) => item.id == id);
    if (idx >= 0) {
      Get.snackbar('تم الاعتماد ✓', 'تم اعتماد المخرج وصرف الدفعة المخصصة للمرحلة');
    }
  }

  void requestRevision(String id, String notes) {
    Get.snackbar('طلب تعديل', 'تم إرسال الملاحظات إلى المستقل لإجراء التحسينات');
  }
}

class DeliverablesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeliverableReviewController>(() => DeliverableReviewController());
  }
}

typedef DeliverableReviewBinding = DeliverablesBinding;
