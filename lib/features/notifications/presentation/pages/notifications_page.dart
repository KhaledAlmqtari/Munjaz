import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../app/routes/route_names.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String type;
  final String? relatedId;
  final DateTime createdAt;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.relatedId,
    required this.createdAt,
    this.isRead = false,
  });
}

class NotificationsController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final isLoading = false.obs;
  final notifications = <NotificationItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    isLoading.value = false;
    if (notifications.isEmpty) {
      notifications.value = [
        NotificationItem(
          id: 'notif_1',
          title: 'مرحباً بك في منصة مُنجز',
          message: 'جميع وكلاء الذكاء الاصطناعي جاهزون لتحليل مشاريعك ومتابعة التنفيذ.',
          type: 'SYSTEM',
          createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
        ),
        NotificationItem(
          id: 'notif_2',
          title: 'تحديث مساحة العمل',
          message: 'تم تفعيل المحادثة المباشرة بين صاحب المشروع والمستقل داخل مساحة العمل.',
          type: 'CHAT',
          relatedId: 'proj-1',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ];
    }
    try {
      final res = await _api.getNotifications();
      if (res.isNotEmpty) {
        notifications.value = res.map((n) {
          return NotificationItem(
            id: n['id']?.toString() ?? '',
            title: n['title'] ?? 'إشعار جديد',
            message: n['body'] ?? n['message'] ?? '',
            type: (n['type'] ?? 'SYSTEM').toString().toUpperCase(),
            relatedId: n['related_id']?.toString(),
            createdAt: DateTime.tryParse(n['created_at'] ?? '') ?? DateTime.now(),
            isRead: n['is_read'] ?? false,
          );
        }).toList();
      }
    } catch (_) {}
  }

  Future<void> markAsRead(NotificationItem item) async {
    item.isRead = true;
    notifications.refresh();
    try {
      await _api.markNotificationRead(item.id);
    } catch (_) {}

    // Navigate to relevant screen if related_id exists
    if (item.relatedId != null && item.relatedId!.isNotEmpty) {
      final type = item.type.toLowerCase();
      final role = (LocalPreferences.userRole ?? 'client').toLowerCase();
      if (type.contains('chat') || type.contains('message')) {
        Get.toNamed(RouteNames.projectChat, arguments: {'projectId': item.relatedId});
      } else if (type.contains('invitation') && role == 'freelancer') {
        Get.toNamed(RouteNames.opportunities);
      } else if (type.contains('deliverable')) {
        if (role == 'freelancer') {
          Get.toNamed(RouteNames.taskBoard);
        } else {
          Get.toNamed(RouteNames.clientDeliverablesReview, arguments: {'projectId': item.relatedId});
        }
      } else if (type.contains('task') && role == 'freelancer') {
        Get.toNamed(RouteNames.taskBoard);
      } else {
        Get.toNamed(RouteNames.clientProjectWorkspace, arguments: {'projectId': item.relatedId});
      }
    }
  }

  Future<void> markAllAsRead() async {
    for (var n in notifications) {
      n.isRead = true;
    }
    notifications.refresh();
    try {
      await _api.markAllNotificationsRead();
    } catch (_) {}
  }
}

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationsController>(() => NotificationsController());
  }
}

class NotificationsPage extends GetView<NotificationsController> {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'مركز الإشعارات',
      actions: [
        IconButton(
          icon: const Icon(Icons.done_all),
          tooltip: 'تحديد الكل كمقروء',
          onPressed: controller.markAllAsRead,
        ),
      ],
      body: Obx(() {
        if (controller.isLoading.value) {
          return const AppLoadingView(message: 'جاري تحميل الإشعارات...');
        }

        if (controller.notifications.isEmpty) {
          return const AppEmptyView(
            title: 'لا توجد إشعارات',
            message: 'ستظهر هنا إشعارات دعوات المشاريع ومراحل العمل والمحادثات',
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadNotifications,
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: controller.notifications.length,
            itemBuilder: (context, index) {
              final notif = controller.notifications[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => controller.markAsRead(notif),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: _getNotificationColor(notif.type).withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getNotificationIcon(notif.type),
                          color: _getNotificationColor(notif.type),
                          size: 20,
                        ),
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
                                  child: Text(
                                    notif.title,
                                    style: TextStyle(
                                      fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                if (!notif.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryCopper,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notif.message,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _formatTime(notif.createdAt),
                              style: const TextStyle(fontSize: 10, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'CHAT_MESSAGE':
      case 'MESSAGE':
        return Icons.chat_bubble_outline;
      case 'INVITATION':
      case 'INVITATION_ACCEPTED':
      case 'INVITATION_DECLINED':
        return Icons.handshake_outlined;
      case 'DELIVERABLE_SUBMITTED':
      case 'DELIVERABLE_REVIEW':
      case 'QUALITY':
        return Icons.fact_check_outlined;
      case 'AGENTS':
        return Icons.psychology_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'CHAT_MESSAGE':
      case 'MESSAGE':
        return AppColors.infoBlue;
      case 'INVITATION':
      case 'INVITATION_ACCEPTED':
        return AppColors.successGreen;
      case 'INVITATION_DECLINED':
        return AppColors.errorRed;
      case 'AGENTS':
      case 'QUALITY':
        return AppColors.aiPurple;
      default:
        return AppColors.primaryCopper;
    }
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return 'منذ ${diff.inMinutes} دقيقة';
    } else if (diff.inHours < 24) {
      return 'منذ ${diff.inHours} ساعة';
    } else {
      return 'منذ ${diff.inDays} يوم';
    }
  }
}
