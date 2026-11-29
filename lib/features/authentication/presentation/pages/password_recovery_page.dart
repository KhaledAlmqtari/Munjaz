// ============================================================
// password_recovery_page.dart
// صفحة استعادة كلمة المرور عبر رمز OTP
// 3 خطوات: بريد إلكتروني → رمز OTP → كلمة مرور جديدة
// تعمل مع الـ API الحقيقي وتدعم وضع Demo عند انقطاع الشبكة
// ============================================================

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/auth_controllers.dart';

/// صفحة استعادة كلمة المرور بثلاث خطوات
class PasswordRecoveryPage extends GetView<PasswordRecoveryController> {
  const PasswordRecoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('استعادة كلمة المرور'),
        backgroundColor: bgColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: Obx(() {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── مؤشر الخطوات ──
                _StepIndicator(
                  currentStep: controller.currentStep.value,
                  primaryCopper: primaryCopper,
                  isDark: isDark,
                ),
                const SizedBox(height: 32),

                // ── محتوى الخطوة الحالية ──
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                  child: _buildStepContent(
                    context,
                    controller.currentStep.value,
                    isDark: isDark,
                    cardColor: cardColor,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                    primaryCopper: primaryCopper,
                  ),
                ),
                const SizedBox(height: 32),

                // ── زر الإجراء الرئيسي ──
                Obx(() => AppButton(
                  text: _getButtonText(controller.currentStep.value),
                  icon: _getButtonIcon(controller.currentStep.value),
                  isLoading: controller.isLoading.value,
                  onPressed: controller.isLoading.value ? () {} : _getButtonAction(controller.currentStep.value),
                )),

                // ── رابط إعادة الإرسال في الخطوة 2 ──
                if (controller.currentStep.value == 2) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: controller.isLoading.value ? null : controller.resendOtp,
                      child: Text(
                        'لم يصلك الرمز؟ أعد الإرسال',
                        style: TextStyle(color: primaryCopper, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// بناء محتوى الخطوة الحالية
  Widget _buildStepContent(
    BuildContext context,
    int step, {
    required bool isDark,
    required Color cardColor,
    required Color textPrimary,
    required Color textSecondary,
    required Color primaryCopper,
  }) {
    switch (step) {
      case 1:
        return _StepEmailContent(
          key: const ValueKey(1),
          controller: controller,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          primaryCopper: primaryCopper,
          cardColor: cardColor,
          isDark: isDark,
        );
      case 2:
        return _StepOtpContent(
          key: const ValueKey(2),
          controller: controller,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          primaryCopper: primaryCopper,
          cardColor: cardColor,
          isDark: isDark,
        );
      case 3:
        return _StepNewPasswordContent(
          key: const ValueKey(3),
          controller: controller,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          primaryCopper: primaryCopper,
          isDark: isDark,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  String _getButtonText(int step) {
    switch (step) {
      case 1: return 'إرسال رمز التحقق';
      case 2: return 'تأكيد الرمز';
      case 3: return 'حفظ كلمة المرور الجديدة';
      default: return 'التالي';
    }
  }

  IconData _getButtonIcon(int step) {
    switch (step) {
      case 1: return Icons.send_outlined;
      case 2: return Icons.verified_outlined;
      case 3: return Icons.lock_reset_outlined;
      default: return Icons.arrow_forward;
    }
  }

  VoidCallback _getButtonAction(int step) {
    switch (step) {
      case 1: return controller.sendOtp;
      case 2: return controller.verifyOtp;
      case 3: return controller.resetPassword;
      default: return () {};
    }
  }
}

/// ── مؤشر الخطوات الثلاث ──
class _StepIndicator extends StatelessWidget {
  final int currentStep;
  final Color primaryCopper;
  final bool isDark;

  const _StepIndicator({
    required this.currentStep,
    required this.primaryCopper,
    required this.isDark,
  });

  static const _labels = ['البريد', 'الرمز', 'كلمة المرور'];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final step = i + 1;
        final isActive = currentStep >= step;
        final isCompleted = currentStep > step;

        return Row(
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: isActive ? primaryCopper : (isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface),
                  child: isCompleted
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : Text(
                          '$step',
                          style: TextStyle(
                            fontSize: 13,
                            color: isActive ? Colors.white : Colors.grey,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  _labels[i],
                  style: TextStyle(
                    fontSize: 11,
                    color: isActive ? primaryCopper : Colors.grey,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
            if (step < 3)
              Container(
                width: 44,
                height: 2,
                margin: const EdgeInsets.only(bottom: 20),
                color: currentStep > step ? primaryCopper : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
          ],
        );
      }),
    );
  }
}

/// ── الخطوة 1: إدخال البريد الإلكتروني ──
class _StepEmailContent extends StatelessWidget {
  final PasswordRecoveryController controller;
  final Color textPrimary;
  final Color textSecondary;
  final Color primaryCopper;
  final Color cardColor;
  final bool isDark;

  const _StepEmailContent({
    super.key,
    required this.controller,
    required this.textPrimary,
    required this.textSecondary,
    required this.primaryCopper,
    required this.cardColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // أيقونة كبيرة
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: primaryCopper.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.email_outlined, size: 36, color: primaryCopper),
          ),
        ),
        const SizedBox(height: 20),

        Text(
          'أدخل بريدك الإلكتروني',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'سنرسل لك رمز تحقق مكوّن من 6 أرقام لتأكيد هويتك واستعادة حسابك بأمان.',
          style: TextStyle(fontSize: 13.5, color: textSecondary, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),

        AppTextField(
          label: 'البريد الإلكتروني',
          hint: 'name@example.com',
          controller: controller.emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),

        // ملاحظة وضع Demo
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.infoBlue.withAlpha(20),
            borderRadius: AppRadii.sm,
            border: Border.all(color: AppColors.infoBlue.withAlpha(40)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: AppColors.infoBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'عند انقطاع الاتصال بالخادم، سيظهر رمز تجريبي في الإشعار الأزرق يمكنك استخدامه.',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.infoBlueDark : AppColors.infoBlueLight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ── الخطوة 2: إدخال رمز OTP ──
class _StepOtpContent extends StatelessWidget {
  final PasswordRecoveryController controller;
  final Color textPrimary;
  final Color textSecondary;
  final Color primaryCopper;
  final Color cardColor;
  final bool isDark;

  const _StepOtpContent({
    super.key,
    required this.controller,
    required this.textPrimary,
    required this.textSecondary,
    required this.primaryCopper,
    required this.cardColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // أيقونة كبيرة
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.successGreen.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, size: 36, color: AppColors.successGreen),
          ),
        ),
        const SizedBox(height: 20),

        Text(
          'رمز التحقق (OTP)',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'تم إرسال رمز مكوّن من 6 أرقام إلى:\n${controller.emailController.text.trim()}',
          style: TextStyle(fontSize: 13.5, color: textSecondary, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),

        AppTextField(
          label: 'رمز التأكيد (6 أرقام)',
          hint: '• • • • • •',
          controller: controller.otpController,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 8),

        // وقت الصلاحية
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(
              'الرمز صالح لمدة 5 دقائق من الإرسال',
              style: TextStyle(fontSize: 11, color: textSecondary),
            ),
          ],
        ),
      ],
    );
  }
}

/// ── الخطوة 3: إدخال كلمة مرور جديدة ──
class _StepNewPasswordContent extends StatelessWidget {
  final PasswordRecoveryController controller;
  final Color textPrimary;
  final Color textSecondary;
  final Color primaryCopper;
  final bool isDark;

  const _StepNewPasswordContent({
    super.key,
    required this.controller,
    required this.textPrimary,
    required this.textSecondary,
    required this.primaryCopper,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // أيقونة كبيرة
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: primaryCopper.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.lock_reset_outlined, size: 36, color: primaryCopper),
          ),
        ),
        const SizedBox(height: 20),

        Text(
          'تعيين كلمة مرور جديدة',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'اختر كلمة مرور قوية لا تقل عن 6 أحرف وتأكد من عدم مشاركتها مع أي شخص.',
          style: TextStyle(fontSize: 13.5, color: textSecondary, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),

        AppTextField(
          label: 'كلمة المرور الجديدة',
          hint: '••••••••',
          controller: controller.newPasswordController,
          obscureText: true,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'تأكيد كلمة المرور',
          hint: '••••••••',
          controller: controller.confirmPasswordController,
          obscureText: true,
        ),
      ],
    );
  }
}
