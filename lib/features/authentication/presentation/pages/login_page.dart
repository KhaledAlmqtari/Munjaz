import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../controllers/auth_controllers.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              // Brand mark
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: primaryCopper,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const Text('مُ', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'تسجيل الدخول',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'مرحباً بعودتك إلى مساحة عمل مُنجز.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Quick role demo switcher
              Text(
                'اختر دوراً للتجربة السريعة:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _QuickRoleChip(
                      label: 'صاحب مشروع',
                      icon: Icons.person_outline,
                      onTap: () {
                        controller.emailController.text = 'client@munjiz.app';
                        controller.passwordController.text = 'ND@2005';
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _QuickRoleChip(
                      label: 'مستقل مهني',
                      icon: Icons.engineering_outlined,
                      onTap: () {
                        controller.emailController.text = 'freelancer@munjiz.app';
                        controller.passwordController.text = 'ND@2005';
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _QuickRoleChip(
                      label: 'إدارة النظام',
                      icon: Icons.admin_panel_settings_outlined,
                      onTap: () {
                        controller.emailController.text = 'admin@munjiz.app';
                        controller.passwordController.text = 'ND@2005';
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              AppTextField(
                label: 'البريد الإلكتروني',
                hint: 'name@example.com',
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined, size: 20),
              ),
              const SizedBox(height: 18),
              Obx(() => AppTextField(
                label: 'كلمة المرور',
                hint: '••••••••',
                controller: controller.passwordController,
                obscureText: !controller.isPasswordVisible.value,
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isPasswordVisible.value ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                  ),
                  onPressed: controller.togglePasswordVisibility,
                ),
              )),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() => Row(
                    children: [
                      Checkbox(
                        value: controller.rememberMe.value,
                        activeColor: primaryCopper,
                        onChanged: (v) => controller.rememberMe.value = v ?? true,
                      ),
                      Text(
                        'تذكرني',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  )),
                  TextButton(
                    onPressed: () => Get.toNamed(RouteNames.passwordRecovery),
                    child: Text(
                      'نسيت كلمة المرور؟',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: primaryCopper,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Obx(() => AppButton(
                text: 'تسجيل الدخول',
                isLoading: controller.isLoading.value,
                onPressed: controller.login,
              )),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'ليس لديك حساب بعد؟ ',
                    style: TextStyle(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(RouteNames.accountType),
                    child: Text(
                      'إنشاء حساب جديد',
                      style: TextStyle(
                        color: primaryCopper,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickRoleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickRoleChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: primaryCopper.withAlpha(50)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: primaryCopper),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
