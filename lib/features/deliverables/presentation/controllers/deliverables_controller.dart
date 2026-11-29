// ============================================================
// deliverables_controller.dart
// Controller لشاشة مراجعة المخرجات (Deliverables Review)
// يعرض قائمة المخرجات فوراً من بيانات محلية — بدون انتظار API
// ============================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
  // ✅ isLoading = false: تظهر الشاشة فوراً بدون انتظار
  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final deliverables = <DeliverableItemModel>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    // استخراج معرف المشروع من المعاملات
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';

    // ✅ تحميل المخرجات المحلية فوراً (لا انتظار)
    _loadDemoDeliverables();
  }

  /// تحميل قائمة المخرجات الافتراضية (تظهر فوراً)
  void _loadDemoDeliverables() {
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
      DeliverableItemModel(
        id: 'deliv-3',
        title: 'وحدة الوكلاء الذكيين والـ AI Orchestrator',
        description: 'تكامل الوكلاء الخمسة مع خط أنابيب المتطلبات والتخطيط والتقدير والمطابقة والجودة.',
        fileUrl: 'https://github.com/munjiz/repo/commit/agents-v1',
        statusArabic: 'جديد',
        statusColor: AppColors.primaryBlue,
        qualityVerdict: 'PENDING',
        coverageScore: 0.0,
        qaNotes: 'في انتظار فحص وكيل الجودة.',
      ),
    ];
  }

  /// alias للصفحات التي تستدعي fetchDeliverables (مثل AppErrorView onRetry)
  Future<void> fetchDeliverables() async => _loadDemoDeliverables();

  /// معاينة أو تنزيل مخرج
  void downloadDeliverable(DeliverableItemModel item) {
    Get.snackbar('معاينة المخرج', 'جاري فتح الرابط: ${item.fileUrl}');
  }

  /// اعتماد مخرج من قِبل العميل
  void approveDeliverable(String id) {
    final idx = deliverables.indexWhere((item) => item.id == id);
    if (idx >= 0) {
      Get.snackbar('تم الاعتماد ✓', 'تم اعتماد المخرج وصرف الدفعة المخصصة للمرحلة');
    }
  }

  /// طلب تعديل من المستقل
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

// اسم مستعار للحفاظ على التوافق مع الكود القديم
typedef DeliverableReviewBinding = DeliverablesBinding;
