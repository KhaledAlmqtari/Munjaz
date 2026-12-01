// ============================================================
// estimation_controller.dart
// Controller لشاشة التقدير المالي (Estimation)
// يعرض أرقام التكلفة والوقت فوراً من بيانات محلية
// ثم يحاول جلب بيانات حقيقية من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/services/project_idea_analyzer.dart';

/// نموذج بيانات التقدير المالي للمشروع
class ProjectEstimateModel {
  final double totalCost;        // التكلفة الإجمالية المقدرة
  final double minCost;          // أدنى تكلفة ممكنة
  final int totalHours;          // إجمالي ساعات العمل
  final int totalDays;           // المدة الزمنية بالأيام
  final int contingencyPercent;  // نسبة الاحتياطي للطوارئ

  ProjectEstimateModel({
    required this.totalCost,
    required this.minCost,
    required this.totalHours,
    required this.totalDays,
    required this.contingencyPercent,
  });
}

/// Controller للتحكم في شاشة التقدير المالي
class EstimationController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  final isLoading = true.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final estimate = Rxn<ProjectEstimateModel>();
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? '';
    fetchEstimates();
  }

  /// جلب التقدير المحسوب من فكرة وميزانية المشروع مع التحديث الصامت من الـ API
  Future<void> fetchEstimates() async {
    if (projectId.isEmpty) {
      projectId = 'proj-1';
    }
    hasError.value = false;
    errorMessage.value = '';
    isLoading.value = false;

    // 1. حساب التقدير المخصص لفكرة المشروع وميزانية المستخدم فوراً
    _loadGeneratedEstimate();

    // 2. محاولة التحديث من الـ API في الخلفية بصمت
    try {
      final res = await _repo.getEstimate(projectId);
      if (res.isNotEmpty) {
        final total = (res['suggested_cost'] ?? res['total_cost'] ?? 0).toDouble();
        final min = (res['cost_min'] ?? res['min_cost'] ?? 0).toDouble();
        final hours = (res['total_hours'] as num?)?.toInt() ?? 0;
        final days = (res['suggested_duration_days'] ?? res['total_days'] ?? 0) as int;
        final contingency = (res['contingency_percent'] ?? 15) as int;

        if (total > 0) {
          estimate.value = ProjectEstimateModel(
            totalCost: total,
            minCost: min,
            totalHours: hours,
            totalDays: days,
            contingencyPercent: contingency,
          );
        }
      }
    } catch (_) {
      // التقدير المخصص للفكرة محمل وجاهز
    }
  }

  void _loadGeneratedEstimate() {
    final est = ProjectIdeaAnalyzer.generateEstimate(projectId);
    estimate.value = ProjectEstimateModel(
      totalCost: (est['total_cost'] as num?)?.toDouble() ?? 3450.0,
      minCost: (est['min_cost'] as num?)?.toDouble() ?? 2900.0,
      totalHours: (est['total_hours'] as num?)?.toInt() ?? 160,
      totalDays: (est['total_days'] as num?)?.toInt() ?? 24,
      contingencyPercent: (est['contingency_percent'] as num?)?.toInt() ?? 15,
    );
  }

  /// الانتقال إلى شاشة المطابقة مع المستقلين
  void goToMatching() {
    Get.toNamed(RouteNames.clientMatching, arguments: {'projectId': projectId});
  }
}

class EstimationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EstimationController>(() => EstimationController());
  }
}
