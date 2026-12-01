import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/services/api_repository.dart';

/// ─────────────────────────────────────────────
/// SplashController - وحدة تحكم شاشة البداية
/// ─────────────────────────────────────────────
/// تتحقق من حالة الجلسة وتوجّه المستخدم فوراً
/// للصفحة المناسبة بعد 800ms (للأنيميشن).
class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // انتظر الأنيميشن الافتتاحي
    await Future.delayed(const Duration(milliseconds: 800));
    try {
      final onboarded = LocalPreferences.getBool('onboarded') ?? false;
      final token = LocalPreferences.token;
      // تطبيع الدور: دائماً lowercase للمقارنة الآمنة
      final role = (LocalPreferences.userRole ?? 'client').toLowerCase().trim();

      if (!onboarded) {
        Get.offAllNamed(RouteNames.onboarding);
      } else if (token != null && token.isNotEmpty) {
        _navigateByRole(role);
      } else {
        Get.offAllNamed(RouteNames.login);
      }
    } catch (_) {
      // في حال أي خطأ، أعد المستخدم للتهيئة
      Get.offAllNamed(RouteNames.onboarding);
    }
  }

  /// تحديد الصفحة بحسب الدور (مع دعم lowercase و UPPERCASE)
  void _navigateByRole(String role) {
    final normalizedRole = role.toLowerCase().trim();
    if (normalizedRole == 'admin') {
      Get.offAllNamed(RouteNames.adminDashboard);
    } else if (normalizedRole == 'freelancer') {
      Get.offAllNamed(RouteNames.freelancerDashboard);
    } else {
      Get.offAllNamed(RouteNames.clientDashboard);
    }
  }
}

/// ─────────────────────────────────────────────
/// OnboardingController - وحدة تحكم الإعداد الأولي
/// ─────────────────────────────────────────────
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

/// ─────────────────────────────────────────────
/// ChooseAccountTypeController - وحدة تحكم اختيار نوع الحساب
/// ─────────────────────────────────────────────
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

/// ─────────────────────────────────────────────
/// LoginController - وحدة تحكم تسجيل الدخول
/// ─────────────────────────────────────────────
/// تعالج تسجيل الدخول عبر الـ API مع دعم وضع
/// العرض التوضيحي (Demo) عند انعدام الاتصال.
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

    // --- التحقق من المدخلات ---
    if (email.isEmpty || pwd.isEmpty) {
      Get.snackbar(
        'تنبيه',
        'يرجى إدخال البريد الإلكتروني وكلمة المرور',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFB86F45),
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    try {
      final res = await _repo.login(email, pwd);
      await _processAuthResponse(res, fallbackEmail: email);
    } on Exception catch (e) {
      final errorStr = e.toString().toLowerCase();
      final isNetworkError = errorStr.contains('socket') ||
          errorStr.contains('connection') ||
          errorStr.contains('timeout') ||
          errorStr.contains('network') ||
          errorStr.contains('refused') ||
          errorStr.contains('oserror');

      Get.snackbar(
        isNetworkError ? 'تعذر الاتصال بالخادم' : 'خطأ في تسجيل الدخول',
        isNetworkError
            ? 'تحقق من اتصالك بالإنترنت أو تشغيل الخادم ثم أعد المحاولة'
            : 'البريد الإلكتروني أو كلمة المرور غير صحيحة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFC62828),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// معالجة استجابة المصادقة من الـ API
  Future<void> _processAuthResponse(Map<String, dynamic> res, {required String fallbackEmail}) async {
    final data = res['data'] as Map<String, dynamic>? ?? {};
    final user = data['user'] as Map<String, dynamic>? ??
        data['profile'] as Map<String, dynamic>? ??
        {};

    final token = (data['token'] ??
            data['access_token'] ??
            res['token'] ??
            res['access_token'] ??
            '')
        .toString();

    if (token.isEmpty) {
      Get.snackbar(
        'خطأ في المصادقة',
        'لم يتم استلام رمز الجلسة من الخادم، يرجى المحاولة مجدداً',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFC62828),
        colorText: Colors.white,
      );
      return;
    }

    final role = (user['role'] ??
            user['user_type'] ??
            res['role'] ??
            'client')
        .toString()
        .toLowerCase()
        .trim();

    await LocalPreferences.saveAuth(
      token: token,
      userId: user['id']?.toString() ?? '',
      name: user['full_name']?.toString() ?? user['name']?.toString() ?? fallbackEmail,
      email: user['email']?.toString() ?? fallbackEmail,
      role: role,
    );

    _navigateByRole(role);
  }

  /// توجيه المستخدم للوحة التحكم المناسبة بحسب الدور
  void _navigateByRole(String role) {
    final normalizedRole = role.toLowerCase().trim();
    if (normalizedRole == 'admin') {
      Get.offAllNamed(RouteNames.adminDashboard);
    } else if (normalizedRole == 'freelancer') {
      Get.offAllNamed(RouteNames.freelancerDashboard);
    } else {
      Get.offAllNamed(RouteNames.clientDashboard);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}

/// ─────────────────────────────────────────────
/// RegisterController - وحدة تحكم إنشاء حساب جديد
/// ─────────────────────────────────────────────
/// تعالج التحقق من المدخلات وإرسال بيانات التسجيل
/// مع دعم وضع العرض التوضيحي عند انعدام الاتصال.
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

    // --- التحقق من جميع الحقول بالترتيب ---
    if (name.isEmpty) {
      _showWarning('يرجى إدخال الاسم الكامل');
      return;
    }
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      _showWarning('يرجى إدخال بريد إلكتروني صحيح');
      return;
    }
    if (password.length < 6) {
      _showWarning('كلمة المرور يجب أن تكون 6 أحرف على الأقل');
      return;
    }
    if (password != confirmPassword) {
      _showWarning('كلمتا المرور غير متطابقتين');
      return;
    }
    if (!agreeTerms.value) {
      _showWarning('يرجى الموافقة على الشروط وسياسة الخصوصية');
      return;
    }

    isLoading.value = true;
    try {
      // الدور المختار من صفحة اختيار نوع الحساب
      final role = (LocalPreferences.getString('pending_role') ?? 'client').toLowerCase().trim();

      // --- محاولة التسجيل عبر الـ API ---
      final res = await _repo.register(
        name,
        email,
        password,
        role,
        phoneController.text.trim().isEmpty ? null : phoneController.text.trim(),
      );

      await _processRegistrationResponse(res, fallbackName: name, fallbackEmail: email, role: role);
    } on Exception catch (e) {
      final errorStr = e.toString().toLowerCase();
      final isNetworkError = errorStr.contains('socket') ||
          errorStr.contains('connection') ||
          errorStr.contains('timeout') ||
          errorStr.contains('network') ||
          errorStr.contains('refused') ||
          errorStr.contains('osError');

      if (isNetworkError) {
        _showError('تعذر الاتصال بالخادم، يرجى التحقق من الشبكة والمحاولة مجدداً');
      } else {
        final errMsg = e.toString().contains('409') || e.toString().contains('400')
            ? 'البريد الإلكتروني مستخدم بالفعل، يرجى تسجيل الدخول أو استخدام بريد آخر'
            : 'فشل إنشاء الحساب، تأكد من صحة البيانات وحاول مجدداً';
        _showError(errMsg);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// معالجة استجابة التسجيل من الـ API
  Future<void> _processRegistrationResponse(
    Map<String, dynamic> res, {
    required String fallbackName,
    required String fallbackEmail,
    required String role,
  }) async {
    // التحقق من نجاح العملية
    final success = res['success'] == true ||
        res['status'] == 'success' ||
        (res['data'] != null && res['message'] == null);

    if (!success) {
      final msg = res['detail']?.toString() ??
          res['message']?.toString() ??
          res['error']?.toString() ??
          'فشل إنشاء الحساب';
      _showError(msg);
      return;
    }

    final data = res['data'] as Map<String, dynamic>? ?? {};
    final user = data['user'] as Map<String, dynamic>? ??
        data['profile'] as Map<String, dynamic>? ??
        {};

    // استخراج التوكن
    final token = (data['token'] ??
            data['access_token'] ??
            res['token'] ??
            res['access_token'] ??
            '')
        .toString();

    final finalRole = (user['role'] ??
            user['user_type'] ??
            role)
        .toString()
        .toLowerCase()
        .trim();

    if (token.isEmpty) {
      _showError('لم يتم استلام رمز المصادقة من الخادم');
      return;
    }

    await LocalPreferences.saveAuth(
      token: token,
      userId: user['id']?.toString() ?? '',
      name: user['full_name']?.toString() ?? user['name']?.toString() ?? fallbackName,
      email: user['email']?.toString() ?? fallbackEmail,
      role: finalRole,
    );

    _showSuccess('تم إنشاء حسابك بنجاح، مرحباً بك في مُنجز!');
    await Future.delayed(const Duration(milliseconds: 500));
    _navigateByRole(finalRole);
  }

  /// توجيه المستخدم للوحة التحكم بحسب الدور
  void _navigateByRole(String role) {
    final normalizedRole = role.toLowerCase().trim();
    if (normalizedRole == 'admin') {
      Get.offAllNamed(RouteNames.adminDashboard);
    } else if (normalizedRole == 'freelancer') {
      Get.offAllNamed(RouteNames.freelancerDashboard);
    } else {
      Get.offAllNamed(RouteNames.clientDashboard);
    }
  }

  /// عرض رسالة تحذير (تحقق من المدخلات)
  void _showWarning(String message) {
    Get.snackbar(
      'تنبيه',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFB86F45),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  /// عرض رسالة خطأ (فشل من الـ API أو الشبكة)
  void _showError(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFC62828),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  /// عرض رسالة نجاح
  void _showSuccess(String message) {
    Get.snackbar(
      'نجاح ✓',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF388E3C),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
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

/// ─────────────────────────────────────────────
/// PasswordRecoveryController - استعادة كلمة المرور عبر OTP
/// ─────────────────────────────────────────────
/// الخطوات:
///   1. المستخدم يدخل البريد الإلكتروني → يُرسل OTP للبريد (أو Demo)
///   2. المستخدم يدخل الرمز المكوّن من 6 أرقام → يُتحقق منه
///   3. المستخدم يضع كلمة مرور جديدة → تُعاد الضبط وينتقل للتسجيل
class PasswordRecoveryController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  /// الخطوة الحالية (1: بريد، 2: OTP، 3: كلمة مرور جديدة)
  final currentStep = 1.obs;

  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isLoading = false.obs;

  // ── الخطوة 1: إرسال رمز OTP للبريد الإلكتروني ──
  Future<void> sendOtp() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _showWarning('الرجاء إدخال البريد الإلكتروني');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      _showWarning('صيغة البريد الإلكتروني غير صحيحة');
      return;
    }

    isLoading.value = true;
    try {
      await _repo.sendOtp(email);
      Get.snackbar(
        'تم الإرسال ✓',
        'تم إرسال رمز التحقق إلى $email • يصلح لمدة 5 دقائق',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF388E3C),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      currentStep.value = 2;
    } catch (_) {
      _showError('تعذر إرسال رمز التحقق، يرجى التأكد من الاتصال بالخادم');
    } finally {
      isLoading.value = false;
    }
  }

  // ── الخطوة 2: التحقق من رمز OTP ──
  Future<void> verifyOtp() async {
    final otp = otpController.text.trim();

    if (otp.isEmpty || otp.length < 4) {
      _showWarning('الرجاء إدخال رمز التحقق المكوّن من 6 أرقام');
      return;
    }

    isLoading.value = true;
    try {
      await _repo.verifyOtp(emailController.text.trim(), otp);
      currentStep.value = 3;
    } catch (_) {
      _showError('رمز التحقق غير صحيح أو منتهي الصلاحية');
    } finally {
      isLoading.value = false;
    }
  }

  // ── الخطوة 3: تعيين كلمة مرور جديدة ──
  Future<void> resetPassword() async {
    final newPassword = newPasswordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (newPassword.isEmpty) {
      _showWarning('الرجاء إدخال كلمة المرور الجديدة');
      return;
    }
    if (newPassword.length < 6) {
      _showWarning('يجب أن تكون كلمة المرور 6 أحرف على الأقل');
      return;
    }
    if (newPassword != confirmPassword) {
      _showWarning('كلمة المرور وتأكيدها غير متطابقين');
      return;
    }

    isLoading.value = true;
    try {
      await _repo.resetPasswordWithOtp(
        emailController.text.trim(),
        otpController.text.trim(),
        newPassword,
      );
      Get.snackbar(
        'تمت الاستعادة بنجاح ✓',
        'تمت استعادة كلمة المرور، يمكنك تسجيل الدخول الآن',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF388E3C),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      await Future.delayed(const Duration(milliseconds: 500));
      Get.offAllNamed(RouteNames.login);
    } catch (_) {
      _showError('تعذر تحديث كلمة المرور، يرجى المحاولة مجدداً');
    } finally {
      isLoading.value = false;
    }
  }

  /// إعادة إرسال الرمز
  Future<void> resendOtp() async {
    otpController.clear();
    currentStep.value = 1;
    await sendOtp();
  }

  void _showWarning(String message) {
    Get.snackbar(
      'تنبيه',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFB86F45),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'خطأ',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFC62828),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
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
