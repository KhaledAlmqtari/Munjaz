import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../controllers/auth_controllers.dart';

class ChooseAccountTypePage extends GetView<ChooseAccountTypeController> {
  const ChooseAccountTypePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('نوع الحساب'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'كيف ترغب في استخدام مُنجز؟',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'حدد مسارك للبدء بتجربة مخصصة لاحتياجاتك.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 32),
              // Option 1: Client
              Obx(() {
                final isSelected = controller.selectedRole.value == 'client';
                return AppCard(
                  onTap: () => controller.selectRole('client'),
                  border: BorderSide(
                    color: isSelected ? primaryCopper : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    width: isSelected ? 2 : 1,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected ? primaryCopper.withValues(alpha: 0.15) : (isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.business_center_rounded, color: isSelected ? primaryCopper : Colors.grey, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'أريد تنفيذ مشروع (صاحب عمل)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'تحليل فكرتك بالذكاء الاصطناعي وبناء نطاق عمل ومطابقة المستقلين.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              // Option 2: Freelancer
              Obx(() {
                final isSelected = controller.selectedRole.value == 'freelancer';
                return AppCard(
                  onTap: () => controller.selectRole('freelancer'),
                  border: BorderSide(
                    color: isSelected ? primaryCopper : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    width: isSelected ? 2 : 1,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected ? primaryCopper.withValues(alpha: 0.15) : (isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.code_rounded, color: isSelected ? primaryCopper : Colors.grey, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'أريد تقديم خدماتي (مستقل)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'استقبال الفرص المتطابقة مع مهاراتك وتسليم المهام ومتابعة الأداء.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Spacer(),
              AppButton(
                text: 'متابعة',
                onPressed: controller.continueRegistration,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
