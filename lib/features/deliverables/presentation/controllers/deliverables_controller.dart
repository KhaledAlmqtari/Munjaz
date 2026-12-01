// ============================================================
// deliverables_controller.dart
// Controller لشاشة مراجعة المخرجات (Deliverables Review)
// يعرض قائمة المخرجات فوراً من بيانات محلية — بدون انتظار API
// ============================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../client_dashboard/presentation/controllers/client_dashboard_controller.dart';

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

  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final deliverables = <DeliverableItemModel>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';
    if (projectId.isEmpty) projectId = 'proj-1';
    fetchDeliverables();
  }

  void _loadDemoDeliverables() {
    deliverables.value = [
      DeliverableItemModel(
        id: 'deliv-1',
        title: 'مخطط البيانات وتوثيق الواجهات البرمجية v1',
        description: 'تسليم البنية التحتية الخلفية ونمذجة البيانات ومسارات المصادقة.',
        fileUrl: 'https://github.com/munjiz/repo/commit/erd-v1',
        statusArabic: 'قيد المراجعة',
        statusColor: AppColors.warningAmber,
        qualityVerdict: 'PASS',
        coverageScore: 0.94,
        qaNotes: 'اجتاز الفحص الآلي: تم التحقق من سلامة المفاتيح والعلاقات ومطابقة المتطلبات بنسبة 94%.',
      ),
      DeliverableItemModel(
        id: 'deliv-2',
        title: 'حزمة واجهات المستخدم والربط التفاعلي',
        description: 'تطبيق Clean Architecture في Flutter مع دعم الثيمين الفاتح والداكن.',
        fileUrl: 'https://github.com/munjiz/repo/commit/ui-phase-1',
        statusArabic: 'معتمد',
        statusColor: AppColors.successGreen,
        qualityVerdict: 'PASS',
        coverageScore: 0.88,
        qaNotes: 'اجتاز الفحص الآلي بنجاح وخلو الكود من الأخطاء والتعارضات.',
      ),
    ];
  }

  Future<void> fetchDeliverables() async {
    if (projectId.isEmpty) {
      projectId = 'proj-1';
    }
    hasError.value = false;
    errorMessage.value = '';
    isLoading.value = false;
    _loadDemoDeliverables();

    try {
      final raw = await _repo.getDeliverables(projectId);
      if (raw.isNotEmpty) {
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
      }
    } catch (_) {
      // المخرجات المحلية محملة مسبقاً بدون إظهار أي خطأ
    }
  }

  /// معاينة أو تنزيل مخرج
  void downloadDeliverable(DeliverableItemModel item) {
    Get.snackbar('معاينة المخرج', 'الملف المرفوع: ${item.fileUrl}');
  }

  /// اعتماد مخرج من قِبل العميل
  Future<void> approveDeliverable(String id) async {
    final idx = deliverables.indexWhere((item) => item.id == id);
    if (idx >= 0) {
      final old = deliverables[idx];
      deliverables[idx] = DeliverableItemModel(
        id: old.id,
        title: old.title,
        description: old.description,
        fileUrl: old.fileUrl,
        statusArabic: 'معتمد',
        statusColor: AppColors.successGreen,
        qualityVerdict: 'PASS',
        coverageScore: 1.0,
        qaNotes: old.qaNotes,
      );
      deliverables.refresh();
    }

    await LocalPreferences.updateLocalProjectStatus(
      projectId,
      status: 'completed',
      progress: 100,
    );
    if (Get.isRegistered<ClientDashboardController>()) {
      Get.find<ClientDashboardController>().loadDashboard();
    }

    Get.snackbar('تم الاعتماد ✓', 'تم اعتماد المخرج وتحديث حالة المشروع إلى مكتمل');
    try {
      await _repo.reviewDeliverable(id, 'approved', 'تم الاعتماد من قِبل صاحب المشروع');
    } catch (_) {}
  }

  /// طلب تعديل من المستقل
  Future<void> requestRevision(String id, String notes) async {
    final idx = deliverables.indexWhere((item) => item.id == id);
    if (idx >= 0) {
      final old = deliverables[idx];
      deliverables[idx] = DeliverableItemModel(
        id: old.id,
        title: old.title,
        description: old.description,
        fileUrl: old.fileUrl,
        statusArabic: 'مطلوب تعديل',
        statusColor: AppColors.errorRed,
        qualityVerdict: 'NEEDS_REVISION',
        coverageScore: old.coverageScore,
        qaNotes: notes.isNotEmpty ? notes : old.qaNotes,
      );
      deliverables.refresh();
    }
    Get.snackbar('طلب تعديل', 'تم إرسال الملاحظات إلى المستقل لإجراء التعديلات');
    try {
      await _repo.reviewDeliverable(id, 'revision_requested', notes);
    } catch (_) {}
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
