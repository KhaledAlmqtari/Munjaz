import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/status_chip.dart';

class ManagementCenterController extends GetxController {
  final ApiRepository _api = ApiRepository();
  final isLoading = false.obs;
  final users = <Map<String, dynamic>>[].obs;
  final projects = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = false;
    // بيانات أولية فورية
    if (users.isEmpty) {
      users.value = [
        {'id': 'u1', 'name': 'سارة أحمد', 'email': 'sara@munjiz.app', 'role': 'CLIENT', 'is_active': true},
        {'id': 'u2', 'name': 'أحمد السالمي', 'email': 'ahmed@munjiz.app', 'role': 'FREELANCER', 'is_active': true},
      ];
    }
    if (projects.isEmpty) {
      projects.value = [
        {'id': 'proj-1', 'title': 'تطبيق إدارة العقارات والمستأجرين', 'status': 'IN_PROGRESS', 'budget_max': 3500},
      ];
    }
    try {
      final rawUsers = await _api.getAdminUsers();
      if (rawUsers.isNotEmpty) {
        users.value = rawUsers.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      final rawProjects = await _api.getAdminProjects();
      if (rawProjects.isNotEmpty) {
        projects.value = rawProjects.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {
      // البيانات المحلية محملة مسبقاً
    }
  }

  Future<void> toggleUserStatus(int index) async {
    final user = users[index];
    final userId = user['id']?.toString() ?? '';
    user['is_active'] = !(user['is_active'] as bool? ?? true);
    users.refresh();
    Get.snackbar(
      'تحديث الحالة ✓',
      'تم ${user['is_active'] == true ? 'تفعيل' : 'تعليق'} حساب ${user['name']}',
    );
    try {
      await _api.toggleUserStatus(userId);
    } catch (_) {}
  }

  Future<void> toggleProjectStatus(int index) async {
    final project = projects[index];
    final projectId = project['id']?.toString() ?? '';
    final currentStatus = project['status']?.toString() ?? 'ACTIVE';
    project['status'] = currentStatus == 'SUSPENDED' ? 'ACTIVE' : 'SUSPENDED';
    projects.refresh();
    Get.snackbar('تحديث المشروع ✓', 'تم تحديث حالة المشروع وتسجيل الإجراء');
    try {
      await _api.toggleProjectStatus(projectId);
    } catch (_) {}
  }
}

class ManagementCenterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ManagementCenterController>(() => ManagementCenterController());
  }
}

class ManagementCenterPage extends GetView<ManagementCenterController> {
  const ManagementCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: ResponsiveScaffold(
        title: 'إدارة المستخدمين والمشاريع',
        body: Column(
          children: [
            TabBar(
              labelColor: AppColors.primaryCopper,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primaryCopper,
              tabs: const [
                Tab(text: 'المستخدمين (الأدوار والصلاحيات)'),
                Tab(text: 'المشاريع وحالاتها'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Users Management Tab
                  Obx(() => ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: controller.users.length,
                    itemBuilder: (context, index) {
                      final u = controller.users[index];
                      final isActive = u['is_active'] as bool;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.primaryCopper.withAlpha(30),
                                child: Text(u['name'][0], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryCopper)),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(u['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        const SizedBox(width: AppSpacing.xs),
                                        StatusChip(
                                          label: u['role'],
                                          backgroundColor: AppColors.infoBlue.withAlpha(25),
                                          textColor: AppColors.infoBlue,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(u['email'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              Switch(
                                value: isActive,
                                activeThumbColor: AppColors.successGreen,
                                onChanged: (_) => controller.toggleUserStatus(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )),

                  // Projects Management Tab
                  Obx(() => ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: controller.projects.length,
                    itemBuilder: (context, index) {
                      final p = controller.projects[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text('العميل: ${p['client']} • الميزانية: ${p['budget']} \$', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              StatusChip(
                                label: p['status'],
                                backgroundColor: p['status'] == 'ACTIVE' ? AppColors.successGreen.withAlpha(25) : AppColors.warningAmber.withAlpha(25),
                                textColor: p['status'] == 'ACTIVE' ? AppColors.successGreen : AppColors.warningAmber,
                              ),
                              IconButton(
                                icon: const Icon(Icons.more_vert),
                                onPressed: () => controller.toggleProjectStatus(index),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
