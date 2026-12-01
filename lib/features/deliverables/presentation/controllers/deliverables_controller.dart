// ============================================================
// deliverables_controller.dart
// Controller لشاشة مراجعة المخرجات (Deliverables Review)
// يعرض قائمة المخرجات فوراً من بيانات محلية — بدون انتظار API
// ============================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/theme/tokens/app_colors.dart';

/// نموذج مخرج عمل مع نتيجة فحص الجودة
class DeliverableItemModel {
  final String id;
  final String title;           // عنوان المخرج
  final String description;     // وصف المخرج
  final String fileUrl;         // رابط الملف
  final String statusArabic;    // الحالة بالعربية
  final Color statusColor;      // لون الحالة
  final String qualityVerdict;  // نتيجة وكيل الجودة (PASS / FAIL)
  final double coverageScore;   // نسبة التغطية (0.0 - 1.0)
  final String qaNotes;         // ملاحظات وكيل الجودة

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

/// Controller لمراجعة مخرجات العمل
class DeliverableReviewController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final deliverables = <DeliverableItemModel>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? '';
    fetchDeliverables();
  }

  Future<void> fetchDeliverables() async {
    if (projectId.isEmpty) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';
    try {
      final raw = await _repo.getDeliverables(projectId);
      deliverables.value = raw.map((item) {
        final d = item as Map<String, dynamic>;
        final st = (d['status'] ?? 'pending').toString().toLowerCase();
        final statusArabic = switch (st) {
          'approved' => 'معتمد',
          'revision_requested' => 'مطلوب تعديل',
          _ => 'قيد المراجعة',
        };
        final statusColor = switch (st) {
          'approved' => AppColors.successGreen,
          'revision_requested' => AppColors.errorRed,
          _ => AppColors.warningAmber,
        };
        return DeliverableItemModel(
          id: d['id']?.toString() ?? '',
          title: d['task_title']?.toString() ?? d['file_name']?.toString() ?? 'مخرج عمل',
          description: d['notes']?.toString() ?? 'مخرج مرفوع للمراجعة',
          fileUrl: d['file_name']?.toString() ?? '',
          statusArabic: statusArabic,
          statusColor: statusColor,
          qualityVerdict: st == 'approved' ? 'PASS' : (st == 'revision_requested' ? 'NEEDS_REVISION' : 'PENDING'),
          coverageScore: st == 'approved' ? 1.0 : 0.85,
          qaNotes: d['notes']?.toString() ?? 'جاهز لمراجعة صاحب المشروع',
        );
      }).toList();
    } catch (_) {
      hasError.value = true;
      errorMessage.value = 'تعذر تحميل المخرجات، يرجى المحاولة مجدداً';
    } finally {
      isLoading.value = false;
    }
  }

  /// معاينة أو تنزيل مخرج
  void downloadDeliverable(DeliverableItemModel item) {
    Get.snackbar('معاينة المخرج', 'الملف المرفوع: ${item.fileUrl}');
  }

  /// اعتماد مخرج من قِبل العميل
  Future<void> approveDeliverable(String id) async {
    try {
      await _repo.reviewDeliverable(id, 'approved', 'تم الاعتماد من قِبل صاحب المشروع');
      Get.snackbar('تم الاعتماد ✓', 'تم اعتماد المخرج وتحديث حالة المهمة والمشروع');
      await fetchDeliverables();
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر اعتماد المخرج، يرجى المحاولة مجدداً');
    }
  }

  /// طلب تعديل من المستقل
  Future<void> requestRevision(String id, String notes) async {
    try {
      await _repo.reviewDeliverable(id, 'revision_requested', notes);
      Get.snackbar('طلب تعديل', 'تم إرسال الملاحظات إلى المستقل لإجراء التعديلات');
      await fetchDeliverables();
    } catch (_) {
      Get.snackbar('خطأ', 'تعذر إرسال طلب التعديل، يرجى المحاولة مجدداً');
    }
  }
}

class DeliverablesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DeliverableReviewController>(() => DeliverableReviewController());
  }
}

// اسم مستعار للحفاظ على التوافق مع الكود القديم
typedef DeliverableReviewBinding = DeliverablesBinding;
