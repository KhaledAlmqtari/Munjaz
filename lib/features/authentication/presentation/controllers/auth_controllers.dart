import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/services/api_repository.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // Minimum 800ms splash — enough for animation, then navigate instantly
    await Future.delayed(const Duration(milliseconds: 800));
    try {
      final onboarded = LocalPreferences.getBool('onboarded') ?? false;
      final token = LocalPreferences.getString('auth_token');
      final role = LocalPreferences.getString('user_role') ?? 'client';

      if (!onboarded) {
        Get.offAllNamed(RouteNames.onboarding);
      } else if (token != null) {
        if (role == 'admin') {
          Get.offAllNamed(RouteNames.adminDashboard);
        } else if (role == 'freelancer') {
          Get.offAllNamed(RouteNames.freelancerDashboard);
        } else {
          Get.offAllNamed(RouteNames.clientDashboard);
        }
      } else {
        Get.offAllNamed(RouteNames.login);
      }
    } catch (_) {
      // Fallback: go to onboarding if anything fails
      Get.offAllNamed(RouteNames.onboarding);
    }
  }
}

class OnboardingController extends GetxController {
  final currentPage = 0.obs;

  final pages = [
    {
      'title': 'حوّل فكرتك إلى مشروع قابل للتنفيذ',
      'description': 'منصة مُنجز الذكية تساعدك على الانتقال من فكرة غير منظمة إلى نطاق عمل محدد وخطة هندسية واضحة.',
      'icon': Icons.lightbulb_outline_rounded
    },
    {
      'title': 'خمسة وكلاء ذكاء اصطناعي متخصصون',
      'description': 'وكلاء مخصصون لتحليل المتطلبات، تخطيط المهام، تقدير التكلفة والمدة، مطابقة المستقلين، وفحص الجودة.',
      'icon': Icons.psychology_outlined
    },
    {
      'title': 'اكتشف أفضل المستقلين وتابع التنفيذ',
      'description': 'مطابقة فورية مع ملفات الكفاءات الموثقة، ومتابعة تسليم المراحل والمخرجات مع مراجعة الجودة.',
      'icon': Icons.handshake_outlined
    }
  ];

  void nextPage() {
    if (currentPage.value < pages.length - 1) {
      currentPage.value++;
    } else {
      completeOnboarding();
    }
  }

  void completeOnboarding() {
    LocalPreferences.setBool('onboarded', true);
    Get.offAllNamed(RouteNames.accountType);
  }
}

class ChooseAccountTypeController extends GetxController {
  final selectedRole = 'client'.obs; // 'client' or 'freelancer'

  void selectRole(String role) {
    selectedRole.value = role;
  }

  void continueRegistration() {
    LocalPreferences.setString('pending_role', selectedRole.value);
    Get.toNamed(RouteNames.register);
  }
}

class LoginController extends GetxController {
  final emailController = TextEditingController(text: 'client@munjiz.app');
  final passwordController = TextEditingController(text: 'ND@2005');
  final isPasswordVisible = false.obs;
  final rememberMe = true.obs;
  final isLoading = false.obs;
  final ApiRepository _repo = ApiRepository();

  void togglePasswordVisibility() => isPasswordVisible.value = !isPasswordVisible.value;

  Future<void> login() async {
    final email = emailController.text.trim();
    final pwd = passwordController.text;

    if (email.isEmpty || pwd.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال البريد الإلكتروني وكلمة المرور', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isLoading.value = true;
    try {
      final res = await _repo.login(email, pwd);
      final user = res['data']?['user'] ?? {};
      final token = res['data']?['token'] ?? '';
      final role = (user['role'] ?? 'client').toString().toLowerCase();

      await LocalPreferences.saveAuth(
        token: token,
        userId: user['id']?.toString() ?? '',
        name: user['full_name']?.toString() ?? email,
        email: user['email']?.toString() ?? email,
        role: role,
      );

      if (role == 'admin') {
        Get.offAllNamed(RouteNames.adminDashboard);
      } else if (role == 'freelancer') {
        Get.offAllNamed(RouteNames.freelancerDashboard);
      } else {
        Get.offAllNamed(RouteNames.clientDashboard);
      }
    } catch (e) {
      Get.snackbar(
        'خطأ في الدخول',
        'تأكد من صحة البيانات وأن الخادم يعمل على نفس شبكة Wi-Fi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFC62828),
        colorText: const Color(0xFFFFFFFF),
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final agreeTerms = false.obs;
  final isPasswordVisible = false.obs;
  final isLoading = false.obs;
  final ApiRepository _repo = ApiRepository();

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // --- Validation ---
    if (name.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال الاسم الكامل',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFB86F45),
          colorText: const Color(0xFFFFFFFF));
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      Get.snackbar('تنبيه', 'يرجى إدخال بريد إلكتروني صحيح',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFB86F45),
          colorText: const Color(0xFFFFFFFF));
      return;
    }
    if (password.length < 6) {
      Get.snackbar('تنبيه', 'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFB86F45),
          colorText: const Color(0xFFFFFFFF));
      return;
    }
    if (password != confirmPassword) {
      Get.snackbar('خطأ', 'كلمتا المرور غير متطابقتين',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFB86F45),
          colorText: const Color(0xFFFFFFFF));
      return;
    }
    if (!agreeTerms.value) {
      Get.snackbar('تنبيه', 'يرجى الموافقة على الشروط وسياسة الخصوصية',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFB86F45),
          colorText: const Color(0xFFFFFFFF));
      return;
    }

    isLoading.value = true;
    try {
      final role = LocalPreferences.getString('pending_role') ?? 'client';
      final res = await _repo.register(
        name,
        email,
        password,
        role,
        phoneController.text.trim(),
      );

      if (res['success'] != true) {
        final msg = res['detail']?.toString() ?? res['message']?.toString() ?? 'فشل إنشاء الحساب';
        Get.snackbar('خطأ', msg,
            snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFB86F45),
            colorText: const Color(0xFFFFFFFF));
        return;
      }

      final user = res['data']?['user'] ?? {};
      final token = res['data']?['token'] ?? '';

      await LocalPreferences.saveAuth(
        token: token,
        userId: user['id']?.toString() ?? '',
        name: user['full_name']?.toString() ?? name,
        email: user['email']?.toString() ?? email,
        role: role,
      );

      Get.snackbar('مرحباً!', 'تم إنشاء حسابك بنجاح',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFF388E3C),
          colorText: const Color(0xFFFFFFFF), duration: const Duration(seconds: 2));

      await Future.delayed(const Duration(milliseconds: 500));

      if (role == 'freelancer') {
        Get.offAllNamed(RouteNames.freelancerDashboard);
      } else {
        Get.offAllNamed(RouteNames.clientDashboard);
      }
    } catch (e) {
      String errorMsg = 'تعذّر الاتصال بالخادم. تأكد من:';
      errorMsg += '\n• تشغيل خادم FastAPI';
      errorMsg += '\n• الاتصال بنفس شبكة Wi-Fi';
      Get.snackbar('خطأ في الاتصال', errorMsg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFC62828),
          colorText: const Color(0xFFFFFFFF),
          duration: const Duration(seconds: 5));
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}

class PasswordRecoveryController extends GetxController {
  final currentStep = 1.obs; // 1: Email, 2: OTP, 3: New Password
  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final isLoading = false.obs;

  void nextStep() {
    if (currentStep.value < 3) {
      currentStep.value++;
    } else {
      Get.snackbar('نجاح', 'تمت استعادة كلمة المرور بنجاح');
      Get.offAllNamed(RouteNames.login);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    otpController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
