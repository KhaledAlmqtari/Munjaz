import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/auth_controllers.dart';

class PasswordRecoveryPage extends GetView<PasswordRecoveryController> {
  const PasswordRecoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('استعادة كلمة المرور'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Obx(() {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Step indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [1, 2, 3].map((step) {
                    final isActive = controller.currentStep.value >= step;
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: isActive ? primaryCopper : (isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface),
                          child: Text(
                            '$step',
                            style: TextStyle(
                              fontSize: 12,
                              color: isActive ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (step < 3)
                          Container(
                            width: 30,
                            height: 2,
                            color: controller.currentStep.value > step
                                ? primaryCopper
                                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                      ],
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                if (controller.currentStep.value == 1) ...[
                  Text(
                    'أدخل بريدك الإلكتروني',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'سنرسل لك رمز تحقق لتأكيد هويتك واستعادة الحساب.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    label: 'البريد الإلكتروني',
                    hint: 'name@example.com',
                    controller: controller.emailController,
                  ),
                ] else if (controller.currentStep.value == 2) ...[
                  Text(
                    'رمز التحقق',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'تم إرسال الرمز المكون من 6 أرقام إلى بريدك الإلكتروني.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    label: 'رمز التأكيد (OTP)',
                    hint: '123456',
                    controller: controller.otpController,
                    keyboardType: TextInputType.number,
                  ),
                ] else ...[
                  Text(
                    'تعيين كلمة مرور جديدة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),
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
                const Spacer(),
                AppButton(
                  text: controller.currentStep.value == 3 ? 'حفظ وتسجيل الدخول' : 'التالي',
                  onPressed: controller.nextStep,
                ),
                const SizedBox(height: 12),
              ],
            );
          }),
        ),
      ),
    );
  }
}
