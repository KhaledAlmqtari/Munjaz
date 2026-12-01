import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_radii.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/client_dashboard_controller.dart';

class ClientDashboardPage extends GetView<ClientDashboardController> {
  const ClientDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Obx(() => Text(
          controller.selectedTab.value == 0 ? 'client_dashboard_title'.tr : 'my_projects_title'.tr,
        )),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Get.toNamed(RouteNames.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.toNamed(RouteNames.profileSettings),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const LoadingView(message: 'جاري تحميل لوحة التحكم...');
          }

          return RefreshIndicator(
            onRefresh: controller.loadDashboard,
            color: primaryCopper,
            child: controller.selectedTab.value == 0
                ? _buildDashboardHome(context, isDark, primaryCopper)
                : _buildMyProjectsView(context, isDark, primaryCopper),
          );
        }),
      ),
      bottomNavigationBar: Obx(() => BottomNavigationBar(
        currentIndex: controller.selectedTab.value,
        selectedItemColor: primaryCopper,
        unselectedItemColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_filled), label: 'home'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.folder_open_rounded), label: 'projects'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.psychology_rounded), label: 'agents'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline_rounded), label: 'messages'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline_rounded), label: 'profile'.tr),
        ],
        onTap: (index) {
          if (index == 0) {
            controller.selectedTab.value = 0;
            controller.loadDashboard();
          } else if (index == 1) {
            controller.selectedTab.value = 1;
            controller.loadDashboard();
          } else if (index == 2) {
            Get.toNamed(RouteNames.clientAgentWorkspace);
          } else if (index == 3) {
            Get.toNamed(RouteNames.projectChat);
          } else if (index == 4) {
            Get.toNamed(RouteNames.profileSettings);
          }
        },
      )),
    );
  }

  Widget _buildDashboardHome(BuildContext context, bool isDark, Color primaryCopper) {
    final stats = controller.stats;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Greeting Card
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: primaryCopper.withValues(alpha: 0.15),
                  child: Icon(Icons.person_outline_rounded, color: primaryCopper, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() => Text(
                        '${'welcome_prefix'.tr}${controller.userName.value.isNotEmpty ? controller.userName.value : "صاحب المشروع"}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      )),
                      const SizedBox(height: 2),
                      Text(
                        'client_greeting_sub'.tr,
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
          ),
          const SizedBox(height: 16),

          // Call to Action: Create Project
          AppCard(
            color: isDark ? AppColors.darkElevatedSurface : AppColors.lightSecondarySurface,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: isDark ? AppColors.aiPurpleDark : AppColors.aiPurpleLight, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'تحليل فكرة جديدة بالذكاء الاصطناعي',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.aiPurpleDark : AppColors.aiPurpleLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'حوّلي فكرتك إلى نطاق عمل محدد، مراحل ومهام، تقدير تكلفة ومدة، وترشيح لأفضل المستقلين.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  text: 'start_new_project'.tr,
                  icon: Icons.add_rounded,
                  onPressed: () => Get.toNamed(RouteNames.clientProjectCreate),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Stats 2x2 Grid
          Row(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('total_projects'.tr, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                      const SizedBox(height: 4),
                      Text('${stats['total'] ?? 0}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: primaryCopper)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('active_projects'.tr, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                      const SizedBox(height: 4),
                      Text('${stats['active'] ?? 0}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: isDark ? AppColors.successDark : AppColors.successLight)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('pending_action'.tr, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                      const SizedBox(height: 4),
                      Text('${stats['pending'] ?? 0}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: isDark ? AppColors.warningDark : AppColors.warningLight)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('completed_projects'.tr, style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                      const SizedBox(height: 4),
                      Text('${stats['completed'] ?? 0}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: isDark ? AppColors.infoBlueDark : AppColors.infoBlueLight)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Projects List Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'أحدث المشاريع',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => controller.selectedTab.value = 1,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text('عرض الكل (${controller.allProjects.length})', style: TextStyle(color: primaryCopper, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (controller.recentProjects.isEmpty)
            const EmptyStateView(
              title: 'لا توجد مشاريع حتى الآن',
              message: 'ابدئي بإنشاء أول مشروع لتحليله عبر وكلاء مُنجز.',
            )
          else
            ...controller.recentProjects.map((p) => _buildProjectCard(p, context, isDark, primaryCopper)),

          const SizedBox(height: 20),

          // Agent Activity Log preview
          Text(
            'نشاط وكلاء الذكاء الاصطناعي الأخير',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...controller.agentActivities.map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.smart_toy_outlined, size: 20, color: isDark ? AppColors.aiPurpleDark : AppColors.aiPurpleLight),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      a['agent_name'] ?? 'وكيل الذكاء الاصطناعي',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                    ),
                  ),
                  StatusChip(label: 'مكتمل', type: StatusChipType.purple),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildMyProjectsView(BuildContext context, bool isDark, Color primaryCopper) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() => Row(
              children: [
                _buildFilterChip('filter_all'.tr, 'all', isDark, primaryCopper),
                const SizedBox(width: 8),
                _buildFilterChip('filter_in_progress'.tr, 'in_progress', isDark, primaryCopper),
                const SizedBox(width: 8),
                _buildFilterChip('filter_review'.tr, 'review_required', isDark, primaryCopper),
                const SizedBox(width: 8),
                _buildFilterChip('filter_completed'.tr, 'completed', isDark, primaryCopper),
              ],
            )),
          ),
          const SizedBox(height: 16),

          Obx(() {
            final projects = controller.filteredProjects;
            if (projects.isEmpty) {
              return const EmptyStateView(
                title: 'لا توجد مشاريع في هذا القسم',
                message: 'يمكنك إنشاء مشروع جديد أو تغيير معايير التصفية أعلاه.',
              );
            }

            return Column(
              children: projects.map((p) => _buildProjectCard(p, context, isDark, primaryCopper, isDetailed: true)).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, bool isDark, Color primaryCopper) {
    final isSelected = controller.selectedProjectFilter.value == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: primaryCopper,
      backgroundColor: isDark ? AppColors.darkSecondarySurface : AppColors.lightSecondarySurface,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
        fontSize: 12,
      ),
      onSelected: (_) => controller.filterProjects(value),
    );
  }

  Widget _buildProjectCard(dynamic p, BuildContext context, bool isDark, Color primaryCopper, {bool isDetailed = false}) {
    final progress = ((p['progress'] as num?) ?? 50).toInt();
    final status = ClientDashboardController.normalizeStatus(p['status']);
    final pId = p['id']?.toString() ?? 'proj-1';
    final pTitle = p['title']?.toString() ?? 'مشروع';
    final budgetVal = p['budget'] ?? p['budget_max'];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: AppCard(
        onTap: () => controller.goToProjectWorkspace(pId, pTitle),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primaryCopper.withValues(alpha: 0.1),
                    borderRadius: AppRadii.md,
                  ),
                  child: Icon(Icons.folder_outlined, color: primaryCopper, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p['category'] ?? 'عام'} • ${p['created_at'] ?? '2026-11'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip(
                  label: status == 'in_progress' ? 'قيد التنفيذ' : (status == 'review_required' ? 'جاهز للمراجعة' : 'مكتمل'),
                  type: status == 'in_progress' ? StatusChipType.success : (status == 'review_required' ? StatusChipType.warning : StatusChipType.blue),
                ),
              ],
            ),

            if (p['description'] != null && isDetailed) ...[
              const SizedBox(height: 10),
              Text(
                p['description'],
                style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, height: 1.4),
              ),
            ],

            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress / 100.0,
              backgroundColor: Colors.grey.withAlpha(30),
              valueColor: AlwaysStoppedAnimation(primaryCopper),
              minHeight: 5,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text('نسبة الإنجاز: $progress%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                if (budgetVal != null)
                  Text('الميزانية: $budgetVal \$', style: TextStyle(fontSize: 11, color: primaryCopper, fontWeight: FontWeight.bold)),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Quick Actions Strip
            Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 4,
              runSpacing: 4,
              children: [
                _QuickActionBtn(
                  icon: Icons.work_outline,
                  label: 'مساحة العمل',
                  onTap: () => controller.goToProjectWorkspace(pId, pTitle),
                  color: primaryCopper,
                ),
                _QuickActionBtn(
                  icon: Icons.chat_outlined,
                  label: 'المحادثة',
                  onTap: () => controller.goToChat(pId, pTitle),
                  color: primaryCopper,
                ),
                _QuickActionBtn(
                  icon: Icons.account_tree_outlined,
                  label: 'الخطة WBS',
                  onTap: () => controller.goToPlan(pId, pTitle),
                  color: isDark ? AppColors.aiPurpleDark : AppColors.aiPurpleLight,
                ),
                _QuickActionBtn(
                  icon: Icons.fact_check_outlined,
                  label: 'المخرجات',
                  onTap: () => controller.goToDeliverables(pId, pTitle),
                  color: isDark ? AppColors.successDark : AppColors.successLight,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _QuickActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }
}
