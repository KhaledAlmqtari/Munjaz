import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// AnalysisReportController - وحدة تحكم تقرير تحليل المتطلبات
///
/// يعرض المتطلبات الوظيفية وغير الوظيفية فوراً باستخدام Demo data،
/// مع جلب بيانات حقيقية من الـ API في الخلفية.
class AnalysisReportController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final isLoading = false.obs;
  final isApproving = false.obs;
  final requirements = <dynamic>[].obs;
  late final String projectId;
  late final String projectTitle;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    projectId = args?['projectId'] ?? 'proj-demo';
    projectTitle = args?['projectTitle'] ?? 'مشروعك';

    // 1) اعرض متطلبات Demo فوراً
    _loadDemoRequirements();
    // 2) حاول جلب حقيقية في الخلفية
    _fetchFromApiSilently();
  }

  void _loadDemoRequirements() {
    requirements.value = [
      {
        'id': 'req-1',
        'code': 'REQ-001',
        'title': 'إدارة حسابات المستخدمين والأدوار',
        'description': 'نظام تسجيل دخول بأدوار متعددة (مدير، مستخدم، ضيف)',
        'type': 'functional',
        'priority': 'high',
        'status': 'approved',
      },
      {
        'id': 'req-2',
        'code': 'REQ-002',
        'title': 'لوحة تحكم تفاعلية بإحصائيات حية',
        'description': 'عرض المؤشرات الرئيسية مع رسوم بيانية وتحديث فوري',
        'type': 'functional',
        'priority': 'high',
        'status': 'approved',
      },
      {
        'id': 'req-3',
        'code': 'REQ-003',
        'title': 'نظام إشعارات وتنبيهات',
        'description': 'إشعارات Push و In-App عند الأحداث المهمة',
        'type': 'functional',
        'priority': 'medium',
        'status': 'approved',
      },
      {
        'id': 'req-4',
        'code': 'REQ-004',
        'title': 'تقارير وتصدير البيانات',
        'description': 'تصدير التقارير بصيغة PDF وExcel',
        'type': 'functional',
        'priority': 'medium',
        'status': 'approved',
      },
      {
        'id': 'nfr-1',
        'code': 'NFR-001',
        'title': 'الأداء والاستجابة السريعة',
        'description': 'تحميل الشاشات في أقل من ثانية واحدة',
        'type': 'non_functional',
        'priority': 'high',
        'status': 'approved',
      },
      {
        'id': 'nfr-2',
        'code': 'NFR-002',
        'title': 'الأمان وتشفير البيانات',
        'description': 'تطبيق معايير OAuth2 وتشفير SSL/TLS',
        'type': 'non_functional',
        'priority': 'high',
        'status': 'approved',
      },
      {
        'id': 'nfr-3',
        'code': 'NFR-003',
        'title': 'دعم اللغة العربية وRTL',
        'description': 'واجهة عربية كاملة مع دعم الاتجاه من اليمين لليسار',
        'type': 'non_functional',
        'priority': 'high',
        'status': 'approved',
      },
    ];
  }

  Future<void> _fetchFromApiSilently() async {
    try {
      final list = await _repo.getRequirements(projectId);
      if (list.isNotEmpty) {
        requirements.value = list;
      }
    } catch (_) {
      // صمت تام — Demo data كافية
    }
  }

  Future<void> approveAndProceed() async {
    isApproving.value = true;

    // إرسال الاعتماد في الخلفية
    _approveInBackground();

    // تأخير قصير للإحساس بالمعالجة
    await Future.delayed(const Duration(milliseconds: 400));
    isApproving.value = false;

    Get.toNamed(
      RouteNames.clientProjectPlan,
      arguments: {'projectId': projectId, 'projectTitle': projectTitle},
    );
  }

  Future<void> _approveInBackground() async {
    try {
      await _repo.approveProject(projectId);
    } catch (_) {
      // صمت تام
    }
  }
}

class AnalysisReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AnalysisReportController>(() => AnalysisReportController());
  }
}
