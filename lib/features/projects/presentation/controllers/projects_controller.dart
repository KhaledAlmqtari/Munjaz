import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';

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
  final deadlineController = TextEditingController(text: '2026-12-30');

  final categories = ['تطبيقات الجوال', 'مواقع الويب', 'التجارة الإلكترونية', 'الأنظمة الإدارية', 'التصميم والهوية'];
  final projectTypes = ['تطبيق جوال Flutter', 'منصة ويب متجاوبة', 'نظام إدارة سحابي', 'تطبيق هجين'];

  final isLoading = false.obs;

  void nextStep() {
    if (currentStep.value < 3) {
      if (currentStep.value == 1 && (titleController.text.trim().isEmpty || descriptionController.text.trim().isEmpty)) {
        Get.snackbar('تنبيه', 'يرجى كتابة عنوان المشروع ووصف الفكرة');
        return;
      }
      currentStep.value++;
    } else {
      submitAndAnalyze();
    }
  }

  void previousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    }
  }

  Future<void> submitAndAnalyze() async {
    isLoading.value = true;
    try {
      final res = await _repo.createProject({
        'title': titleController.text.trim(),
        'description': descriptionController.text.trim(),
        'category': selectedCategory.value,
        'project_type': selectedProjectType.value,
        'budget_min': double.tryParse(budgetMinController.text),
        'budget_max': double.tryParse(budgetMaxController.text),
        'currency': currency.value,
        'deadline': deadlineController.text,
        'notes': notesController.text,
      });

      final projId = res['data']['id'] ?? 'proj-demo';
      Get.toNamed(RouteNames.clientClarification, arguments: {'projectId': projId});
    } finally {
      isLoading.value = false;
    }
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
