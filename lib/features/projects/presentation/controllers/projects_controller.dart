import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

/// CreateProjectController - وحدة تحكم إنشاء مشروع جديد
///
/// الخطوات الثلاث:
///   الخطوة 1: معلومات المشروع (العنوان والوصف)
///   الخطوة 2: نطاق العمل (الفئة ونوع المشروع)
///   الخطوة 3: الميزانية والجدول الزمني + تحليل الذكاء الاصطناعي
///
/// عند الضغط على "تحليل بالذكاء الاصطناعي":
///   - يتحقق من صحة المدخلات
///   - يُجري تحليلاً محلياً فورياً (محاكاة ذكاء اصطناعي)
///   - يحاول إرسال البيانات للـ API في الخلفية
///   - ينتقل فوراً لصفحة الأسئلة التوضيحية
class CreateProjectController extends GetxController {
  final ApiRepository _repo = ApiRepository();
  final currentStep = 1.obs; // 1: Info, 2: Scope, 3: Budget & Timeline

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final notesController = TextEditingController();

  final selectedCategory = 'تطبيقات الجوال'.obs;
  final selectedProjectType = 'تطبيق جوال Flutter'.obs;
  final budgetMinController = TextEditingController(text: '3000');
  final budgetMaxController = TextEditingController(text: '5000');
  final currency = 'USD'.obs;
  final deadlineController = TextEditingController(text: '2027-06-30');

  final categories = [
    'تطبيقات الجوال',
    'مواقع الويب',
    'التجارة الإلكترونية',
    'الأنظمة الإدارية',
    'التصميم والهوية',
    'الذكاء الاصطناعي',
    'العقارات',
    'الصحة والرعاية',
  ];

  final projectTypes = [
    'تطبيق جوال Flutter',
    'منصة ويب متجاوبة',
    'نظام إدارة سحابي',
    'تطبيق هجين',
    'واجهة برمجية (API)',
    'تطبيق ذكاء اصطناعي',
  ];

  final isLoading = false.obs;
  // نتائج التحليل الذكي (تُعرض في أسفل الخطوة 3)
  final analysisResult = Rxn<Map<String, dynamic>>();

  void nextStep() {
    if (currentStep.value < 3) {
      if (currentStep.value == 1) {
        if (titleController.text.trim().isEmpty) {
          _warn('يرجى كتابة عنوان المشروع');
          return;
        }
        if (descriptionController.text.trim().length < 20) {
          _warn('يرجى كتابة وصف مفصّل للمشروع (20 حرفاً على الأقل)');
          return;
        }
      }
      currentStep.value++;
    } else {
      submitAndAnalyze();
    }
  }

  void previousStep() {
    if (currentStep.value > 1) currentStep.value--;
  }

  /// تحليل فوري محلي يُحاكي نتيجة الذكاء الاصطناعي بناءً على المدخلات
  Map<String, dynamic> _runLocalAnalysis() {
    final budgetMin = double.tryParse(budgetMinController.text) ?? 3000;
    final budgetMax = double.tryParse(budgetMaxController.text) ?? 5000;
    final description = descriptionController.text.trim();
    final category = selectedCategory.value;

    // تقدير عدد المتطلبات بحسب طول الوصف وفئة المشروع
    final wordCount = description.split(' ').length;
    final baseReqs = (wordCount / 8).clamp(5, 25).toInt();
    final totalReqs = baseReqs + (category.contains('إداري') ? 4 : 0);

    // تقدير المدة بالأسابيع
    final avgBudget = (budgetMin + budgetMax) / 2;
    final weeksEstimate = ((avgBudget / 500).clamp(4, 20)).toInt();

    // توليد معرّف المشروع المحلي
    final projectId = 'proj-${DateTime.now().millisecondsSinceEpoch}';

    return {
      'projectId': projectId,
      'title': titleController.text.trim(),
      'estimatedRequirements': totalReqs,
      'estimatedWeeks': weeksEstimate,
      'budgetMin': budgetMin,
      'budgetMax': budgetMax,
      'currency': currency.value,
      'category': category,
      'projectType': selectedProjectType.value,
      'deadline': deadlineController.text,
      'aiReadiness': wordCount > 30 ? 'ممتاز' : wordCount > 15 ? 'جيد' : 'يحتاج تفاصيل',
    };
  }

  Future<void> submitAndAnalyze() async {
    // --- التحقق من الميزانية ---
    final budgetMin = double.tryParse(budgetMinController.text.trim());
    final budgetMax = double.tryParse(budgetMaxController.text.trim());

    if (budgetMin == null || budgetMax == null || budgetMin <= 0) {
      _warn('يرجى إدخال ميزانية صحيحة (الحد الأدنى والحد الأقصى)');
      return;
    }
    if (budgetMax < budgetMin) {
      _warn('الحد الأقصى للميزانية يجب أن يكون أكبر من الحد الأدنى');
      return;
    }
    if (deadlineController.text.trim().isEmpty) {
      _warn('يرجى تحديد الموعد المستهدف للتسليم');
      return;
    }

    isLoading.value = true;

    // 1) التحليل الفوري المحلي (يظهر للمستخدم في الحال)
    final localResult = _runLocalAnalysis();
    analysisResult.value = localResult;
    final projectId = localResult['projectId'] as String;

    // 2) محاكاة تأخير التحليل (800ms فقط - إحساس بالمعالجة الذكية)
    await Future.delayed(const Duration(milliseconds: 800));

    // 3) إرسال للـ API في الخلفية (بدون انتظار النتيجة)
    _sendToApiSilently(localResult);

    isLoading.value = false;

    // 4) الانتقال الفوري لصفحة الأسئلة التوضيحية
    Get.toNamed(
      RouteNames.clientClarification,
      arguments: {
        'projectId': projectId,
        'projectTitle': titleController.text.trim(),
        'estimatedWeeks': localResult['estimatedWeeks'],
        'estimatedRequirements': localResult['estimatedRequirements'],
        'budgetMin': budgetMin,
        'budgetMax': budgetMax,
        'currency': currency.value,
      },
    );
  }

  /// إرسال البيانات للـ API في الخلفية بدون تأثير على تجربة المستخدم
  Future<void> _sendToApiSilently(Map<String, dynamic> result) async {
    try {
      await _repo.createProject({
        'title': result['title'],
        'description': descriptionController.text.trim(),
        'category': result['category'],
        'project_type': result['projectType'],
        'budget_min': result['budgetMin'],
        'budget_max': result['budgetMax'],
        'currency': result['currency'],
        'deadline': result['deadline'],
        'notes': notesController.text.trim(),
      });
    } catch (_) {
      // صمت تام — البيانات المحلية كافية للتجربة
    }
  }

  void _warn(String msg) {
    Get.snackbar(
      'تنبيه',
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFB86F45),
      colorText: const Color(0xFFFFFFFF),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    notesController.dispose();
    budgetMinController.dispose();
    budgetMaxController.dispose();
    deadlineController.dispose();
    super.onClose();
  }
}

class ProjectsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateProjectController>(() => CreateProjectController());
  }
}
