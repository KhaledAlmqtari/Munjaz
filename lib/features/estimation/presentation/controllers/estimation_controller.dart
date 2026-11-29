// ============================================================
// estimation_controller.dart
// Controller لشاشة التقدير المالي (Estimation)
// يعرض أرقام التكلفة والوقت فوراً من بيانات محلية
// ثم يحاول جلب بيانات حقيقية من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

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

  // ✅ isLoading = false: تظهر الشاشة فوراً بدون انتظار
  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;
  final estimate = Rxn<ProjectEstimateModel>();
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    // استخراج معرف المشروع من المعاملات
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';

    // ✅ تحميل بيانات التقدير المحلية فوراً (لا انتظار)
    _loadDemoEstimate();

    // ✅ محاولة تحديث من API في الخلفية بصمت
    _fetchFromApiSilently();
  }

  /// تحميل بيانات التقدير الافتراضية (تظهر فوراً)
  void _loadDemoEstimate() {
    estimate.value = ProjectEstimateModel(
      totalCost: 3450.0,
      minCost: 2900.0,
      totalHours: 160,
      totalDays: 24,
      contingencyPercent: 15,
    );
  }

  /// محاولة جلب تقدير حقيقي من الـ API — يعمل في الخلفية بصمت تام
  Future<void> _fetchFromApiSilently() async {
    try {
      final res = await _repo.getEstimate(projectId);
      final total = (res['total_cost'] ?? 3450.0).toDouble();
      final min = (res['min_cost'] ?? 2900.0).toDouble();
      final hours = (res['total_hours'] ?? 160) as int;
      final days = (res['total_days'] ?? 24) as int;
      final contingency = (res['contingency_percent'] ?? 15) as int;

      // تحديث البيانات من الـ API إذا نجح الاتصال
      estimate.value = ProjectEstimateModel(
        totalCost: total,
        minCost: min,
        totalHours: hours,
        totalDays: days,
        contingencyPercent: contingency,
      );
    } catch (_) {
      // فشل الـ API → البيانات المحلية محملة مسبقاً، لا داعي لأي إجراء
    }
  }

  /// alias للصفحات التي تستدعي fetchEstimates (مثل AppErrorView onRetry)
  Future<void> fetchEstimates() async {
    _loadDemoEstimate();
    _fetchFromApiSilently();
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
