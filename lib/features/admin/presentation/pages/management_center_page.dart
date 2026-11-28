import 'package:flutter/material.dart';
import 'package:get/get.dart';
// api_repository removed - no longer needed in this file
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/status_chip.dart';

class ManagementCenterController extends GetxController {
  final users = <Map<String, dynamic>>[
    {'id': 'u1', 'name': 'عبدالله الشمري', 'email': 'client@munjiz.com', 'role': 'CLIENT', 'is_active': true},
    {'id': 'u2', 'name': 'أحمد محمود', 'email': 'freelancer@munjiz.com', 'role': 'FREELANCER', 'is_active': true},
    {'id': 'u3', 'name': 'سارة المهندس', 'email': 'sara@munjiz.com', 'role': 'FREELANCER', 'is_active': true},
    {'id': 'u4', 'name': 'إدارة المنصة', 'email': 'admin@munjiz.com', 'role': 'ADMIN', 'is_active': true},
  ].obs;

  final projects = <Map<String, dynamic>>[
    {'id': 'p1', 'title': 'تطبيق مُنجز الذكي للأجهزة الذكية', 'client': 'عبدالله الشمري', 'status': 'ACTIVE', 'budget': 3500},
    {'id': 'p2', 'title': 'منصة تحليل العقود البرمجية', 'client': 'شركة الرواد', 'status': 'PLANNING', 'budget': 2200},
    {'id': 'p3', 'title': 'بوابة إدارة الموارد الميدانية', 'client': 'مؤسسة التقنية', 'status': 'COMPLETED', 'budget': 1800},
  ].obs;

  void toggleUserStatus(int index) {
    users[index]['is_active'] = !(users[index]['is_active'] as bool);
    users.refresh();
    Get.snackbar(
      'تحديث الحالة',
      'تم ${users[index]['is_active'] ? 'تفعيل' : 'تعليق'} حساب ${users[index]['name']}',
    );
  }

  void toggleProjectStatus(int index) {
    final current = projects[index]['status'];
    projects[index]['status'] = current == 'ACTIVE' ? 'PAUSED' : 'ACTIVE';
    projects.refresh();
    Get.snackbar('تحديث المشروع', 'تم تغيير حالة المشروع إلى ${projects[index]['status']}');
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
