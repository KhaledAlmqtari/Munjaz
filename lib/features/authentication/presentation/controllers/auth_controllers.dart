import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/services/api_repository.dart';

/// دالة مساعدة للتحقق مما إذا كان الخطأ ناتجاً عن تعذر الاتصال بالخادم/الشبكة
bool _isNetworkConnectionError(Object e) {
  if (e is DioException) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.unknown;
  }
  final errorStr = e.toString().toLowerCase();
  return errorStr.contains('socket') ||
      errorStr.contains('connection') ||
      errorStr.contains('timeout') ||
      errorStr.contains('network') ||
      errorStr.contains('refused') ||
      errorStr.contains('oserror') ||
      errorStr.contains('failed host lookup');
}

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
    await Future.delayed(const Duration(milliseconds: 800));
    try {
      final onboarded = LocalPreferences.getBool('onboarded') ?? false;
      final token = LocalPreferences.token;
      final role = (LocalPreferences.userRole ?? 'client').toLowerCase().trim();

      if (!onboarded) {
        Get.offAllNamed(RouteNames.onboarding);
      } else if (token != null && token.isNotEmpty) {
        _navigateByRole(role);
      } else {
        Get.offAllNamed(RouteNames.login);
      }
    } catch (_) {
      Get.offAllNamed(RouteNames.onboarding);
    }
  }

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
/// - الحقول فارغة تماماً عند الفتح (لا توجد بيانات تلقائية)
/// - تتحقق من الخادم أولاً، وعند تعذر الاتصال تتحقق من الحسابات
///   المسجلة فعلياً في الجهاز ولا تقبل أي بيانات غير مسجلة.
class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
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
      _showWarning('يرجى إدخال البريد الإلكتروني وكلمة المرور');
      return;
    }
    if (!GetUtils.isEmail(email)) {
      _showWarning('يرجى إدخال بريد إلكتروني صحيح');
      return;
    }

    isLoading.value = true;
    try {
      final res = await _repo.login(email, pwd);
      await _processAuthResponse(res, fallbackEmail: email, password: pwd);
    } on Exception catch (e) {
      if (_isNetworkConnectionError(e)) {
        // الخادم غير متصل → التحقق الصارم من الحسابات المسجلة فعلياً فقط
        await _loginWithRegisteredLocalAccount(email, pwd);
      } else {
        _showError('البريد الإلكتروني أو كلمة المرور غير صحيحة');
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// التحقق من تسجيل الدخول عبر الحسابات المسجلة محلياً فقط
  /// يرفض أي بريد غير مسجل أو كلمة مرور غير مطابقة
  Future<void> _loginWithRegisteredLocalAccount(String email, String pwd) async {
    final account = LocalPreferences.findLocalAccount(email);
    if (account == null) {
      _showError('لا يوجد حساب مسجل بهذا البريد الإلكتروني، يرجى إنشاء حساب جديد أولاً');
      return;
    }

    final isValidPassword = LocalPreferences.verifyLocalAccountPassword(email, pwd);
    if (!isValidPassword) {
      _showError('كلمة المرور غير صحيحة، يرجى التأكد والمحاولة مجدداً');
      return;
    }

    final role = (account['role']?.toString() ?? 'client').toLowerCase().trim();
    final token = 'local_session_${role}_${DateTime.now().millisecondsSinceEpoch}';

    await LocalPreferences.saveAuth(
      token: token,
      userId: account['id']?.toString() ?? '',
      name: account['full_name']?.toString() ?? email,
      email: account['email']?.toString() ?? email,
      role: role,
    );

    _showSuccess('تم تسجيل الدخول بنجاح، مرحباً بعودتك!');
    await Future.delayed(const Duration(milliseconds: 300));
    _navigateByRole(role);
  }

  /// معالجة استجابة المصادقة من الـ API
  Future<void> _processAuthResponse(
    Map<String, dynamic> res, {
    required String fallbackEmail,
    required String password,
  }) async {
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
      _showError('لم يتم استلام رمز الجلسة من الخادم، يرجى المحاولة مجدداً');
      return;
    }

    final role = (user['role'] ??
            user['user_type'] ??
            res['role'] ??
            'client')
        .toString()
        .toLowerCase()
        .trim();

    final name = user['full_name']?.toString() ?? user['name']?.toString() ?? fallbackEmail;
    final email = user['email']?.toString() ?? fallbackEmail;
    final userId = user['id']?.toString() ?? '';

    await LocalPreferences.saveAuth(
      token: token,
      userId: userId,
      name: name,
      email: email,
      role: role,
    );

    // مزامنة الحساب محلياً ليعمل تسجيل الدخول حتى عند انقطاع الخادم لاحقاً
    await LocalPreferences.registerLocalAccount(
      id: userId,
      name: name,
      email: email,
      password: password,
      role: role,
    );

    _navigateByRole(role);
  }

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
      'خطأ في تسجيل الدخول',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFC62828),
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'مرحباً بك ✓',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF388E3C),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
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
/// - تدعم إظهار/إخفاء كلمتي المرور (الأساسية والتأكيد)
/// - تحفظ الحساب الحقيقي في الخادم أو محلياً عند عدم توفر الخادم
/// - توجّه المستخدم مباشرة للوحة التحكم المناسبة لدوره
class RegisterController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final agreeTerms = false.obs;
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;
  final isLoading = false.obs;
  final ApiRepository _repo = ApiRepository();

  void togglePasswordVisibility() => isPasswordVisible.value = !isPasswordVisible.value;
  void toggleConfirmPasswordVisibility() =>
      isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;

  Future<void> register() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // --- التحقق من جميع الحقول بالترتيب ---
    if (name.isEmpty) {
      _showWarning('يرجى إدخال الاسم الكامل');
      return;
    }
    if (email.isEmpty || !GetUtils.isEmail(email)) {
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
      final role = (LocalPreferences.getString('pending_role') ?? 'client').toLowerCase().trim();

      final res = await _repo.register(
        name,
        email,
        password,
        role,
        phone.isEmpty ? null : phone,
      );

      await _processRegistrationResponse(
        res,
        fallbackName: name,
        fallbackEmail: email,
        password: password,
        phone: phone,
        role: role,
      );
    } on Exception catch (e) {
      if (_isNetworkConnectionError(e)) {
        // الخادم غير متصل → إنشاء وحفظ الحساب محلياً بشكل حقيقي
        final role = (LocalPreferences.getString('pending_role') ?? 'client').toLowerCase().trim();
        await _registerLocally(
          name: name,
          email: email,
          password: password,
          phone: phone,
          role: role,
        );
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

  /// إنشاء الحساب محلياً عند تعذر الاتصال بالخادم مع منع التكرار
  Future<void> _registerLocally({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    if (LocalPreferences.hasRegisteredAccount(email)) {
      _showError('البريد الإلكتروني مسجل بالفعل، يرجى تسجيل الدخول');
      return;
    }

    final account = await LocalPreferences.registerLocalAccount(
      name: name,
      email: email,
      password: password,
      role: role,
      phone: phone,
    );

    final token = 'local_session_${role}_${DateTime.now().millisecondsSinceEpoch}';
    await LocalPreferences.saveAuth(
      token: token,
      userId: account['id']?.toString() ?? '',
      name: name,
      email: email.toLowerCase().trim(),
      role: role,
    );

    _showSuccess('تم إنشاء حسابك بنجاح، مرحباً بك في مُنجز!');
    await Future.delayed(const Duration(milliseconds: 400));
    _navigateByRole(role);
  }

  /// معالجة استجابة التسجيل من الـ API
  Future<void> _processRegistrationResponse(
    Map<String, dynamic> res, {
    required String fallbackName,
    required String fallbackEmail,
    required String password,
    required String phone,
    required String role,
  }) async {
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

    final token = (data['token'] ??
            data['access_token'] ??
            res['token'] ??
            res['access_token'] ??
            '')
        .toString();

    final finalRole = (user['role'] ?? user['user_type'] ?? role)
        .toString()
        .toLowerCase()
        .trim();

    if (token.isEmpty) {
      _showError('لم يتم استلام رمز المصادقة من الخادم');
      return;
    }

    final userId = user['id']?.toString() ?? '';
    final finalName = user['full_name']?.toString() ?? user['name']?.toString() ?? fallbackName;
    final finalEmail = user['email']?.toString() ?? fallbackEmail;

    await LocalPreferences.saveAuth(
      token: token,
      userId: userId,
      name: finalName,
      email: finalEmail,
      role: finalRole,
    );

    await LocalPreferences.registerLocalAccount(
      id: userId,
      name: finalName,
      email: finalEmail,
      password: password,
      role: finalRole,
      phone: phone,
    );

    _showSuccess('تم إنشاء حسابك بنجاح، مرحباً بك في مُنجز!');
    await Future.delayed(const Duration(milliseconds: 400));
    _navigateByRole(finalRole);
  }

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
class PasswordRecoveryController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  final currentStep = 1.obs;

  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final isNewPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;
  final isLoading = false.obs;

  void toggleNewPasswordVisibility() =>
      isNewPasswordVisible.value = !isNewPasswordVisible.value;
  void toggleConfirmPasswordVisibility() =>
      isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;

  // ── الخطوة 1: إرسال رمز OTP للبريد الإلكتروني المسجل (Gmail / Email) ──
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
        'تم إرسال رمز التحقق إلى بريدك الإلكتروني ($email) • يرجى فحص صندوق الوارد',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF388E3C),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      currentStep.value = 2;
    } on Exception catch (e) {
      if (_isNetworkConnectionError(e)) {
        _showError(
          'تعذر الاتصال بخادم البريد الإلكتروني لإرسال الرمز إلى Gmail، يرجى تشغيل الخادم (Backend) والتحقق من الاتصال بالإنترنت',
        );
      } else {
        _showError('تعذر إرسال رمز التحقق، يرجى التأكد من أن البريد مسجل في النظام');
      }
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
      Get.snackbar(
        'تم التحقق ✓',
        'رمز التحقق صحيح، يمكنك الآن تعيين كلمة مرور جديدة',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF388E3C),
        colorText: Colors.white,
      );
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
      await LocalPreferences.updateLocalAccountPassword(
        emailController.text.trim(),
        newPassword,
      );
      await _finishPasswordReset();
    } catch (_) {
      _showError('تعذر تحديث كلمة المرور، يرجى التأكد من الاتصال بالخادم والمحاولة مجدداً');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _finishPasswordReset() async {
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
