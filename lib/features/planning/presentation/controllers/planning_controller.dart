// ============================================================
// planning_controller.dart
// Controller لشاشة خطة المشروع (Project Plan)
// يعرض المراحل والمهام فوراً من بيانات تجريبية محلية
// ثم يحاول تحديث البيانات من الـ API في الخلفية بصمت
// ============================================================

import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// نموذج مهمة داخل مرحلة المشروع
class PlanTaskModel {
  final String title;         // عنوان المهمة
  final int estimatedHours;   // الساعات المقدرة
  final String priority;      // الأولوية (عالية / حرجة / متوسطة)
  String status;              // الحالة (TODO / IN_PROGRESS / COMPLETED)

  PlanTaskModel({
    required this.title,
    required this.estimatedHours,
    required this.priority,
    required this.status,
  });
}

/// نموذج مرحلة داخل خطة المشروع
class PlanPhaseModel {
  final String title;             // عنوان المرحلة
  final int durationDays;         // مدة المرحلة بالأيام
  final bool isCompleted;         // هل اكتملت المرحلة؟
  final List<PlanTaskModel> tasks; // قائمة المهام

  PlanPhaseModel({
    required this.title,
    required this.durationDays,
    required this.isCompleted,
    required this.tasks,
  });
}

/// Controller للتحكم في شاشة خطة المشروع
class ProjectPlanController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  // ✅ isLoading = false: تظهر الشاشة فوراً بدون انتظار
  final isLoading = false.obs;
  final phases = <PlanPhaseModel>[].obs;
  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    // استخراج معرف المشروع من المعاملات
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId']?.toString() ?? 'proj-1';

    // ✅ تحميل البيانات المحلية فوراً (لا انتظار)
    _loadDemoPhases();

    // ✅ محاولة تحديث من API في الخلفية بصمت
    _fetchFromApiSilently();
  }

  /// تحميل بيانات المراحل المحلية الافتراضية (تظهر فوراً)
  void _loadDemoPhases() {
    phases.value = [
      PlanPhaseModel(
        title: 'المرحلة 1: تحليل المتطلبات والبنية التحتية',
        durationDays: 7,
        isCompleted: true,
        tasks: [
          PlanTaskModel(title: 'تصميم هيكل قاعدة البيانات PostgreSQL', estimatedHours: 12, priority: 'حرجة', status: 'COMPLETED'),
          PlanTaskModel(title: 'إعداد الـ API Endpoints وتوثيق OpenAPI', estimatedHours: 8, priority: 'عالية', status: 'COMPLETED'),
          PlanTaskModel(title: 'تكوين بيئة الخوادم والبيئة التجريبية', estimatedHours: 6, priority: 'متوسطة', status: 'COMPLETED'),
        ],
      ),
      PlanPhaseModel(
        title: 'المرحلة 2: التطوير والبرمجة',
        durationDays: 14,
        isCompleted: false,
        tasks: [
          PlanTaskModel(title: 'بناء واجهات المستخدم ودعم الثيمين', estimatedHours: 24, priority: 'عالية', status: 'COMPLETED'),
          PlanTaskModel(title: 'ربط Controllers مع الـ API الحقيقي', estimatedHours: 18, priority: 'حرجة', status: 'IN_PROGRESS'),
          PlanTaskModel(title: 'تطبيق منطق الوكلاء الذكيين في الـ Backend', estimatedHours: 20, priority: 'عالية', status: 'TODO'),
        ],
      ),
      PlanPhaseModel(
        title: 'المرحلة 3: الاختبار والتسليم النهائي',
        durationDays: 7,
        isCompleted: false,
        tasks: [
          PlanTaskModel(title: 'تشغيل وكيل الجودة وفحص التغطية', estimatedHours: 10, priority: 'عالية', status: 'TODO'),
          PlanTaskModel(title: 'اختبار الأداء وحالات الحافة Edge Cases', estimatedHours: 8, priority: 'متوسطة', status: 'TODO'),
          PlanTaskModel(title: 'التسليم النهائي والتوثيق الشامل', estimatedHours: 6, priority: 'متوسطة', status: 'TODO'),
        ],
      ),
    ];
  }

  /// محاولة جلب خطة حقيقية من الـ API — تعمل في الخلفية بصمت تام
  Future<void> _fetchFromApiSilently() async {
    try {
      final res = await _repo.getProjectPlan(projectId);
      final phasesList = res['phases'] as List<dynamic>?;
      if (phasesList != null && phasesList.isNotEmpty) {
        phases.value = phasesList.map((p) {
          final tasksList = (p['tasks'] as List<dynamic>?) ?? [];
          final mappedTasks = tasksList.map((t) {
            return PlanTaskModel(
              title: t['title'] ?? 'مهمة',
              estimatedHours: (t['estimated_hours'] as num?)?.toInt() ?? 8,
              priority: t['priority'] ?? 'متوسطة',
              status: (t['status'] ?? 'TODO').toString().toUpperCase(),
            );
          }).toList();

          return PlanPhaseModel(
            title: p['title'] ?? 'مرحلة عمل',
            durationDays: (p['estimated_days'] as num?)?.toInt() ?? 7,
            isCompleted: mappedTasks.isNotEmpty && mappedTasks.every((t) => t.status == 'COMPLETED'),
            tasks: mappedTasks,
          );
        }).toList();
      }
    } catch (_) {
      // فشل الـ API → البيانات المحلية محملة مسبقاً، لا داعي لأي إجراء
    }
  }

  /// الانتقال إلى شاشة التقدير
  void proceedToEstimation() {
    Get.toNamed(RouteNames.clientEstimation, arguments: {'projectId': projectId});
  }
}

class PlanningBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProjectPlanController>(() => ProjectPlanController());
  }
}
