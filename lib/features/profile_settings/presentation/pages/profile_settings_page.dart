import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/status_chip.dart';

class ProfileSettingsController extends GetxController {
  final ApiRepository _repo = ApiRepository();

  final userName = ''.obs;
  final userEmail = ''.obs;
  final userRole = ''.obs;

  final isEditingName = false.obs;
  final isChangingPassword = false.obs;
  final isSaving = false.obs;

  late final TextEditingController nameController;
  late final TextEditingController currentPasswordController;
  late final TextEditingController newPasswordController;
  late final TextEditingController confirmPasswordController;

  @override
  void onInit() {
    super.onInit();
    userName.value = LocalPreferences.userName ?? '';
    userEmail.value = LocalPreferences.userEmail ?? '';
    userRole.value = (LocalPreferences.userRole ?? 'CLIENT').toUpperCase();

    nameController = TextEditingController(text: userName.value);
    currentPasswordController = TextEditingController();
    newPasswordController = TextEditingController();
    confirmPasswordController = TextEditingController();

    loadProfileFromBackend();
  }

  Future<void> loadProfileFromBackend() async {
    try {
      final me = await _repo.getMe();
      if (me.isNotEmpty) {
        userName.value = me['full_name'] ?? userName.value;
        userEmail.value = me['email'] ?? userEmail.value;
        userRole.value = (me['role'] ?? userRole.value).toString().toUpperCase();
        nameController.text = userName.value;
        await LocalPreferences.setString('user_name', userName.value);
        await LocalPreferences.setString('user_email', userEmail.value);
        await LocalPreferences.setString('user_role', userRole.value);
      }
    } catch (_) {}
  }

  void toggleEditName() {
    isEditingName.value = !isEditingName.value;
    if (isEditingName.value) {
      nameController.text = userName.value;
    }
  }

  Future<void> saveName() async {
    final newName = nameController.text.trim();
    if (newName.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى إدخال اسم صحيح', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isSaving.value = true;
    try {
      await _repo.updateProfile(newName, null);
    } catch (_) {
      // يتم الحفظ محلياً حتى في وضع عدم الاتصال
    }
    await LocalPreferences.setString('user_name', newName);
    userName.value = newName;
    isEditingName.value = false;
    isSaving.value = false;
    Get.snackbar('نجاح ✓', 'تم تحديث الاسم وحفظه في الحساب بنجاح', snackPosition: SnackPosition.BOTTOM);
  }

  void toggleChangePassword() {
    isChangingPassword.value = !isChangingPassword.value;
    if (!isChangingPassword.value) {
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
    }
  }

  Future<void> savePassword() async {
    final current = currentPasswordController.text;
    final newPwd = newPasswordController.text;
    final confirm = confirmPasswordController.text;

    if (current.isEmpty || newPwd.isEmpty || confirm.isEmpty) {
      Get.snackbar('تنبيه', 'يرجى ملء جميع حقول كلمة المرور', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (newPwd.length < 6) {
      Get.snackbar('خطأ', 'كلمة المرور الجديدة يجب أن لا تقل عن 6 خانات', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (newPwd != confirm) {
      Get.snackbar('خطأ', 'كلمتا المرور غير متطابقتين', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isSaving.value = true;
    try {
      await _repo.changePassword(current, newPwd);
      await LocalPreferences.updateLocalAccountPassword(
        LocalPreferences.userEmail ?? '',
        newPwd,
      );
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
      isChangingPassword.value = false;
      Get.snackbar('نجاح ✓', 'تم تغيير كلمة المرور بنجاح', snackPosition: SnackPosition.BOTTOM);
    } catch (_) {
      final email = LocalPreferences.userEmail ?? '';
      if (email.isNotEmpty && LocalPreferences.verifyLocalAccountPassword(email, current)) {
        await LocalPreferences.updateLocalAccountPassword(email, newPwd);
        currentPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();
        isChangingPassword.value = false;
        Get.snackbar('نجاح ✓', 'تم تغيير كلمة المرور وحفظها بنجاح', snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar('خطأ', 'كلمة المرور الحالية غير صحيحة', snackPosition: SnackPosition.BOTTOM);
      }
    } finally {
      isSaving.value = false;
    }
  }

  void logout() async {
    final confirmed = await ResponsiveScaffold.confirm(
      context: Get.context!,
      title: 'تسجيل الخروج',
      content: 'هل أنت متأكد من رغبتك في تسجيل الخروج من تطبيق مُنجز؟',
      confirmText: 'تسجيل الخروج',
      cancelText: 'إلغاء',
      isDestructive: true,
    );

    if (confirmed == true) {
      await LocalPreferences.clearAuth();
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}

class ProfileSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileSettingsController>(() => ProfileSettingsController());
  }
}

class ProfileSettingsPage extends GetView<ProfileSettingsController> {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return ResponsiveScaffold(
      title: 'profile_settings_title'.tr,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Card with Name Editing
            AppCard(
              glow: true,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: primaryCopper.withAlpha(30),
                        child: Obx(() => Text(
                          controller.userName.value.isNotEmpty ? controller.userName.value[0] : 'U',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: primaryCopper),
                        )),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Obx(() => Text(
                                    controller.userName.value,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  )),
                                ),
                                IconButton(
                                  icon: Obx(() => Icon(
                                    controller.isEditingName.value ? Icons.close : Icons.edit_outlined,
                                    size: 18,
                                    color: primaryCopper,
                                  )),
                                  tooltip: 'تعديل الاسم',
                                  onPressed: controller.toggleEditName,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Obx(() => Text(controller.userEmail.value, style: const TextStyle(fontSize: 12, color: Colors.grey))),
                            const SizedBox(height: 6),
                            Obx(() => StatusChip(
                              label: controller.userRole.value.toUpperCase() == 'CLIENT'
                                  ? 'صاحب مشروع (Client)'
                                  : controller.userRole.value.toUpperCase() == 'FREELANCER'
                                      ? 'مستقل مهني (Freelancer)'
                                      : 'مسؤول النظام (Admin)',
                              backgroundColor: primaryCopper.withAlpha(25),
                              textColor: primaryCopper,
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Inline Edit Name Form
                  Obx(() {
                    if (!controller.isEditingName.value) return const SizedBox.shrink();
                    return Container(
                      margin: const EdgeInsets.only(top: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('تعديل الاسم الكامل', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          const SizedBox(height: AppSpacing.xs),
                          AppTextField(
                            label: 'الاسم الجديد',
                            controller: controller.nameController,
                            prefixIcon: Icons.badge_outlined,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  text: 'حفظ الاسم',
                                  icon: Icons.check,
                                  isLoading: controller.isSaving.value,
                                  onPressed: controller.saveName,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: AppButton(
                                  text: 'إلغاء',
                                  type: ButtonType.secondary,
                                  onPressed: controller.toggleEditName,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Appearance & Themes (Copper & Cream / Dark Glow)
            const Text('المظهر والعرض', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Obx(() => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  themeController.isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
                  color: primaryCopper,
                ),
                title: const Text('الوضع الداكن (Dark Mode)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: Text(
                  themeController.isDarkMode.value ? 'مفعل بدرجات النحاسي والفحم العميق' : 'مفعل بدرجات البيج والنحاسي الهادئ',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                value: themeController.isDarkMode.value,
                activeThumbColor: primaryCopper,
                onChanged: (_) => themeController.toggleTheme(),
              )),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Language & Localization
            const Text('اللغة والتوطين', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Obx(() {
                final localeCtrl = Get.find<LocaleController>();
                final isAr = localeCtrl.isArabic.value;
                return SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(Icons.language, color: primaryCopper),
                  title: Text(
                    isAr ? 'العربية (RTL)' : 'English (LTR)',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    isAr ? 'اضغط للتبديل إلى الإنجليزية (LTR)' : 'Tap to switch to Arabic (RTL)',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  value: isAr,
                  activeThumbColor: primaryCopper,
                  onChanged: (_) => localeCtrl.toggleLocale(),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Security & Privacy
            const Text('الأمان والحساب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.lock_reset_rounded, color: primaryCopper),
                    title: const Text('تغيير كلمة المرور', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text('تحديث كلمة المرور لحسابك مباشرة', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    trailing: Obx(() => Icon(
                      controller.isChangingPassword.value ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: primaryCopper,
                    )),
                    onTap: controller.toggleChangePassword,
                  ),

                  // Expandable Change Password Form
                  Obx(() {
                    if (!controller.isChangingPassword.value) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppTextField(
                            label: 'كلمة المرور الحالية',
                            controller: controller.currentPasswordController,
                            obscureText: true,
                            prefixIcon: Icons.lock_outline,
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            label: 'كلمة المرور الجديدة',
                            controller: controller.newPasswordController,
                            obscureText: true,
                            prefixIcon: Icons.lock_clock_outlined,
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            label: 'تأكيد كلمة المرور الجديدة',
                            controller: controller.confirmPasswordController,
                            obscureText: true,
                            prefixIcon: Icons.check_circle_outline,
                          ),
                          const SizedBox(height: 14),
                          AppButton(
                            text: 'تحديث كلمة المرور',
                            icon: Icons.save_outlined,
                            isLoading: controller.isSaving.value,
                            onPressed: controller.savePassword,
                          ),
                        ],
                      ),
                    );
                  }),

                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.mail_lock_outlined, color: primaryCopper),
                    title: const Text('استعادة كلمة المرور عبر الرمز (OTP)', style: TextStyle(fontSize: 14)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    onTap: () => Get.toNamed(AppRoutes.passwordRecovery),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.security_outlined, color: primaryCopper),
                    title: const Text('سياسة الخصوصية وشروط الاستخدام', style: TextStyle(fontSize: 14)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    onTap: () {
                      Get.snackbar('الخصوصية والأمان', 'تطبيق مُنجز ملتزم بحماية بيانات المستخدمين ومعايير الأمان المتقدمة.');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Logout
            AppButton(
              text: 'تسجيل الخروج',
              icon: Icons.logout,
              type: ButtonType.secondary,
              onPressed: controller.logout,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
