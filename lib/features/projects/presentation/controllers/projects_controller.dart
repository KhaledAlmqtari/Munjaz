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
    try {
      final res = await _repo.createProject({
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'category': selectedCategory.value,
        'project_type': selectedProjectType.value,
        'budget_min': budgetMin,
        'budget_max': budgetMax,
        'currency': currency.value,
        'deadline': deadlineController.text.trim(),
        'notes': notesController.text.trim(),
      });

      final data = res['data'] as Map<String, dynamic>? ?? {};
      final projectId = data['id']?.toString() ?? '';
      if (projectId.isEmpty) {
        _warn('تعذر إنشاء المشروع، لم يتم استلام معرف المشروع من الخادم');
        return;
      }

      Get.toNamed(
        RouteNames.clientClarification,
        arguments: {
          'projectId': projectId,
          'projectTitle': titleController.text.trim(),
          'budgetMin': budgetMin,
          'budgetMax': budgetMax,
          'currency': currency.value,
        },
      );
    } catch (_) {
      Get.snackbar(
        'تعذر إنشاء المشروع',
        'يرجى التحقق من الاتصال بالخادم والمحاولة مجدداً',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFC62828),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isLoading.value = false;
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
