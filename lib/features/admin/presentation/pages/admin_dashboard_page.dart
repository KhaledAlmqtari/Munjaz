import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_chip.dart';
import '../controllers/admin_dashboard_controller.dart';

class AdminDashboardPage extends GetView<AdminDashboardController> {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'مركز الإدارة والتحكم الشامل',
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_suggest_outlined),
          onPressed: controller.goToMonitoring,
        ),
      ],
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري تحميل مؤشرات لوحة الإدارة...');
        }

        return RefreshIndicator(
          onRefresh: controller.loadDashboard,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // System Health & Header Card
              AppCard(
                glow: true,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('حالة خوادم وقاعدة بيانات مُنجز', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        StatusChip(
                          label: controller.systemHealth.value,
                          backgroundColor: AppColors.successGreen.withAlpha(25),
                          textColor: AppColors.successGreen,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatMetric(label: 'المستخدمين', value: '${controller.totalUsers.value}', icon: Icons.people_outline),
                        _StatMetric(label: 'المشاريع', value: '${controller.totalProjects.value}', icon: Icons.folder_open),
                        _StatMetric(label: 'عمليات الذكاء', value: '${controller.totalAgentRuns.value}', icon: Icons.auto_awesome),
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
                      text: 'إدارة المستخدمين والمشاريع',
                      icon: Icons.manage_accounts_outlined,
                      onPressed: controller.goToManagement,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      text: 'مراقبة وكلاء الـ AI',
                      icon: Icons.monitor_heart_outlined,
                      type: ButtonType.secondary,
                      onPressed: controller.goToMonitoring,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // AI Agent performance summary
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('مؤشرات أداء وكلاء الذكاء الاصطناعي الخمسة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  TextButton(onPressed: controller.goToMonitoring, child: const Text('المراقبة الحية')),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AppCard(
                child: Column(
                  children: controller.agentStats.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(color: AppColors.aiPurple, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(item['agent'].toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                          Text('نجاح: ${item['success']}', style: const TextStyle(fontSize: 12, color: AppColors.successGreen, fontWeight: FontWeight.bold)),
                          const SizedBox(width: AppSpacing.md),
                          Text('${item['avg_ms']} ms', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Recent Platform Projects
              const Text('أحدث المشاريع المسجلة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: AppSpacing.xs),
              ...controller.recentProjects.map((p) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 2),
                              Text('العميل: ${p['client']} • الميزانية: ${p['budget']} \$', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        ),
                        StatusChip(
                          label: p['status'] ?? 'ACTIVE',
                          backgroundColor: AppColors.primaryCopper.withAlpha(25),
                          textColor: AppColors.primaryCopper,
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
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatMetric({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryCopper, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryCopper)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
