import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/freelancer_dashboard_controller.dart';

class FreelancerDashboardPage extends GetView<FreelancerDashboardController> {
  const FreelancerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return ResponsiveScaffold(
      title: 'بوابة المستقل',
      actions: [
        IconButton(
          icon: const Icon(Icons.analytics_outlined),
          tooltip: 'مؤشرات الأداء',
          onPressed: controller.goToPerformance,
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          tooltip: 'الإشعارات',
          onPressed: () => Get.toNamed(AppRoutes.notifications),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'الإعدادات',
          onPressed: () => Get.toNamed(AppRoutes.profileSettings),
        ),
      ],
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري تحميل لوحة المستقل...');
        }

        return RefreshIndicator(
          onRefresh: controller.loadDashboard,
          color: primaryCopper,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // Welcome & Stats
              AppCard(
                glow: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: primaryCopper.withAlpha(30),
                          child: Icon(Icons.engineering, color: primaryCopper),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('مرحباً، ${controller.userName.value}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const Text('مطور Flutter أول • متاح للمشاريع', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withAlpha(25),
                            borderRadius: AppRadii.full,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, size: 14, color: AppColors.warningAmber),
                              const SizedBox(width: 2),
                              Text('${controller.rating.value}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatColumn(label: 'المشاريع النشطة', value: '${controller.activeProjectsCount.value}', color: primaryCopper),
                        _StatColumn(label: 'المشاريع المنجزة', value: '${controller.completedProjectsCount.value}', color: primaryCopper),
                        _StatColumn(label: 'الالتزام بالموعد', value: '${controller.onTimeRate.value}%', color: primaryCopper),
                        _StatColumn(label: 'الأرباح المحققة', value: '${controller.totalEarnings.value.toStringAsFixed(0)} \$', color: primaryCopper),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Action shortcuts
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'فرص المشاريع',
                      icon: Icons.search,
                      onPressed: controller.goToOpportunities,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      text: 'لوحة المهام (Kanban)',
                      icon: Icons.view_kanban_outlined,
                      type: ButtonType.secondary,
                      onPressed: controller.goToTasks,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'الملف المهني والمهارات',
                      icon: Icons.badge_outlined,
                      type: ButtonType.secondary,
                      onPressed: controller.goToProfileSetup,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      text: 'مؤشرات الأداء والجودة',
                      icon: Icons.insights_outlined,
                      type: ButtonType.secondary,
                      onPressed: controller.goToPerformance,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Active projects
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('مشاريع قيد التنفيذ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  TextButton(onPressed: controller.goToTasks, child: const Text('عرض لوحة المهام')),
                ],
              ),
              ...controller.activeProjects.map((p) {
                final progress = (p['progress'] as int) / 100.0;
                final pId = p['id']?.toString() ?? 'proj-1';
                final pTitle = p['title'] ?? 'مشروع';

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    onTap: () => controller.goToWorkspace(pId, pTitle),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(pTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                            Text(p['deadline'] ?? '', style: const TextStyle(fontSize: 11, color: AppColors.warningAmber, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('العميل: ${p['client_name']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: AppSpacing.sm),
                        LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey.withAlpha(40),
                          valueColor: AlwaysStoppedAnimation(primaryCopper),
                          minHeight: 5,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${p['progress']}% منجز', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            Row(
                              children: [
                                TextButton.icon(
                                  onPressed: () => controller.goToChat(pId, pTitle),
                                  icon: const Icon(Icons.chat_bubble_outline, size: 14),
                                  label: const Text('المحادثة', style: TextStyle(fontSize: 11)),
                                ),
                                TextButton.icon(
                                  onPressed: () => controller.goToWorkspace(pId, pTitle),
                                  icon: const Icon(Icons.arrow_forward, size: 14),
                                  label: const Text('مساحة العمل', style: TextStyle(fontSize: 11)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.lg),

              // Opportunities / Invitations
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('دعوات وعروض العمل المباشرة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  TextButton(onPressed: controller.goToOpportunities, child: const Text('استكشاف المزيد')),
                ],
              ),
              if (controller.invitations.isEmpty)
                const AppCard(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Text('لا توجد دعوات جديدة في الوقت الحالي', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ),
                  ),
                )
              else
                ...controller.invitations.map((inv) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(inv['title'] ?? 'مشروع جديد', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              ),
                              StatusChip(
                                label: 'تطابق ${((inv['match_score'] ?? 0.88) * 100).round()}%',
                                backgroundColor: AppColors.aiPurple.withAlpha(25),
                                textColor: AppColors.aiPurple,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(inv['description'] ?? 'مشروع موصى به لك وفق وكيل المطابقة', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('الميزانية: ${inv['budget'] ?? 1500} \$', style: TextStyle(fontWeight: FontWeight.bold, color: primaryCopper)),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryCopper,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                ),
                                onPressed: () => controller.acceptInvitation(inv['id'] ?? ''),
                                child: const Text('قبول الدعوة'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      }),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: primaryCopper,
        unselectedItemColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), label: 'الفرص'),
          BottomNavigationBarItem(icon: Icon(Icons.view_kanban_outlined), label: 'المهام'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), label: 'المحادثة'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'ملفي'),
        ],
        onTap: (index) {
          if (index == 1) controller.goToOpportunities();
          if (index == 2) controller.goToTasks();
          if (index == 3) controller.goToChat('proj-1');
          if (index == 4) controller.goToProfileSetup();
        },
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
