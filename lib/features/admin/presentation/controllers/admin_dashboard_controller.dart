// ============================================================
// admin_dashboard_controller.dart
// Controller للوحة تحكم المشرف (Admin Dashboard)
// يعرض إحصائيات النظام والمشاريع فوراً من بيانات محلية
// بدون أي انتظار لـ API (لا توجد بيانات حساسة)
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';

/// Controller للوحة تحكم المشرف
class AdminDashboardController extends GetxController {
  // ✅ isLoading = false: تظهر لوحة التحكم فوراً بدون انتظار
  final isLoading = false.obs;

  // إحصائيات النظام
  final totalUsers = 48.obs;
  final totalProjects = 19.obs;
  final totalAgentRuns = 142.obs;
  final systemHealth = 'مستقر 100%'.obs;

  // قوائم البيانات
  final recentProjects = <Map<String, dynamic>>[].obs;
  final agentStats = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    // ✅ تحميل البيانات المحلية فوراً (لا انتظار)
    _loadDashboardData();
  }

  /// تحميل بيانات لوحة التحكم الافتراضية (تظهر فوراً)
  void _loadDashboardData() {
    // أحدث المشاريع في النظام
    recentProjects.value = [
      {'id': 'p1', 'title': 'تطبيق مُنجز MUNJIZ المتكامل', 'client': 'فريق الإشراف', 'status': 'ACTIVE', 'budget': 3500},
      {'id': 'p2', 'title': 'منصة الدفع اليدوي وفواتير القبض', 'client': 'المالية', 'status': 'IN_REVIEW', 'budget': 1200},
      {'id': 'p3', 'title': 'لوحة مراقبة الخوادم والوكلاء', 'client': 'فريق الـ DevOps', 'status': 'COMPLETED', 'budget': 2000},
      {'id': 'p4', 'title': 'تطبيق تجارة إلكترونية لمتاجر التجزئة', 'client': 'شركة الوادي', 'status': 'IN_PROGRESS', 'budget': 2400},
    ];

    // إحصائيات الوكلاء الذكيين
    agentStats.value = [
      {'agent': 'RequirementsAgent', 'name_ar': 'وكيل المتطلبات', 'success': '98.5%', 'avg_ms': 420},
      {'agent': 'PlanningAgent', 'name_ar': 'وكيل التخطيط', 'success': '96.2%', 'avg_ms': 580},
      {'agent': 'EstimationAgent', 'name_ar': 'وكيل التقدير', 'success': '100%', 'avg_ms': 120},
      {'agent': 'MatchingAgent', 'name_ar': 'وكيل المطابقة', 'success': '97.8%', 'avg_ms': 310},
      {'agent': 'QualityAgent', 'name_ar': 'وكيل الجودة', 'success': '95.0%', 'avg_ms': 650},
    ];

    // تحديث عداد تشغيل الوكلاء
    totalAgentRuns.value = 142;
    totalUsers.value = 48;
    totalProjects.value = 19;
    systemHealth.value = 'مستقر 100%';
  }

  // === دوال التنقل ===
  void goToManagement() => Get.toNamed(AppRoutes.adminManagement);
  void goToMonitoring() => Get.toNamed(AppRoutes.adminAgentMonitoring);

  /// alias للصفحات التي تستدعي loadDashboard (مثل RefreshIndicator)
  Future<void> loadDashboard() async => _loadDashboardData();
}

class AdminDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminDashboardController>(() => AdminDashboardController());
  }
}
