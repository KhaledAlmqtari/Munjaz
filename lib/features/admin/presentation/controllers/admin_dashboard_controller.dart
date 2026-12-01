// ============================================================
// admin_dashboard_controller.dart
// Controller للوحة تحكم المشرف (Admin Dashboard)
// يعرض إحصائيات النظام والمشاريع فوراً من بيانات محلية
// بدون أي انتظار لـ API (لا توجد بيانات حساسة)
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// Controller للوحة تحكم المشرف
class AdminDashboardController extends GetxController {
  final ApiRepository _api = ApiRepository();
  final isLoading = true.obs;
  final hasError = false.obs;

  // إحصائيات النظام
  final totalUsers = 0.obs;
  final totalProjects = 0.obs;
  final totalAgentRuns = 0.obs;
  final systemHealth = 'جاري الفحص...'.obs;

  // قوائم البيانات
  final recentProjects = <Map<String, dynamic>>[].obs;
  final agentStats = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  /// جلب بيانات لوحة التحكم الحقيقية من الـ API
  Future<void> loadDashboard() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final data = await _api.getAdminDashboard();
      totalUsers.value = (data['total_users'] as num?)?.toInt() ?? 0;
      totalProjects.value = (data['projects'] as num?)?.toInt() ?? 0;
      totalAgentRuns.value = (data['agent_runs'] as num?)?.toInt() ?? 0;
      systemHealth.value = data['system_health']?.toString() ?? 'Operational';

      final recents = data['recent_projects'] as List<dynamic>? ?? [];
      recentProjects.value = recents.map((e) => Map<String, dynamic>.from(e as Map)).toList();

      final runs = await _api.getAdminAgentRuns();
      agentStats.value = runs.take(5).map((r) {
        final m = r as Map<String, dynamic>;
        return {
          'agent': m['agent_name'] ?? 'Agent',
          'name_ar': m['agent_name'] ?? 'وكيل',
          'success': m['status'] ?? 'COMPLETED',
          'avg_ms': 350,
        };
      }).toList();
    } catch (_) {
      hasError.value = true;
      systemHealth.value = 'غير متصل';
    } finally {
      isLoading.value = false;
    }
  }

  // === دوال التنقل ===
  void goToManagement() => Get.toNamed(AppRoutes.adminManagement);
  void goToMonitoring() => Get.toNamed(AppRoutes.adminAgentMonitoring);
}

class AdminDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminDashboardController>(() => AdminDashboardController());
  }
}
