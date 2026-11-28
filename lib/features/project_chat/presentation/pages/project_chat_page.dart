import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' as intl;
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_spacing.dart';
import '../../../../core/widgets/responsive_scaffold.dart';
import '../../../../core/widgets/state_views.dart';
import '../controllers/project_chat_controller.dart';

class ProjectChatPage extends GetView<ProjectChatController> {
  ProjectChatPage({super.key});

  final TextEditingController _msgInputController = TextEditingController();

  void _showConversationsSheet(BuildContext context, Color primaryCopper, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey.withAlpha(80), borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('المحادثات النشطة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Obx(() {
                  if (controller.conversations.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(child: Text('لا توجد محادثات أخرى حالياً', style: TextStyle(color: Colors.grey))),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: controller.conversations.length,
                    separatorBuilder: (_, index) => const Divider(height: 1),
                    itemBuilder: (cCtx, idx) {
                      final c = controller.conversations[idx];
                      final isSelected = c['project_id'] == controller.projectId;

                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: primaryCopper.withAlpha(20),
                        leading: CircleAvatar(
                          backgroundColor: primaryCopper.withAlpha(30),
                          child: Icon(Icons.chat_bubble_outline, color: primaryCopper, size: 20),
                        ),
                        title: Text(c['project_title'] ?? 'مشروع', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text('${c['other_user_name']} (${c['other_user_role']}) • ${c['last_message']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                        trailing: Text(c['last_message_time'] ?? '', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        onTap: () {
                          Navigator.pop(ctx);
                          controller.switchConversation(c['project_id'], c['project_title']);
                        },
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;

    return ResponsiveScaffold(
      title: controller.projectTitle,
      actions: [
        IconButton(
          icon: const Icon(Icons.forum_outlined),
          tooltip: 'قائمة المحادثات',
          onPressed: () => _showConversationsSheet(context, primaryCopper, isDark),
        ),
      ],
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const AppLoadingView(message: 'جاري تحميل المحادثة...');
              }

              if (controller.messages.isEmpty) {
                return const AppEmptyView(
                  title: 'لا توجد رسائل بعد',
                  message: 'ابدأ المحادثة وناقش تفاصيل المهام والمخرجات مع الطرف الآخر',
                );
              }

              return ListView.builder(
                controller: controller.scrollController,
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final msg = controller.messages[index];
                  return _ChatMessageBubble(msg: msg, primaryCopper: primaryCopper, isDark: isDark);
                },
              );
            }),
          ),

          // Message input bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              border: Border(top: BorderSide(color: Colors.grey.withAlpha(30))),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: () {
                      Get.snackbar(
                        'إرفاق الملفات',
                        'يمكنك إرفاق المخرجات والمستندات الهندسية من شاشة تسليم المخرجات',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                  ),
                  Expanded(
                    child: TextField(
                      controller: _msgInputController,
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالتك هنا...',
                        hintStyle: const TextStyle(fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(100),
                          borderSide: BorderSide(color: Colors.grey.withAlpha(40)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(100),
                          borderSide: BorderSide(color: Colors.grey.withAlpha(40)),
                        ),
                      ),
                      onSubmitted: (val) {
                        if (val.trim().isNotEmpty) {
                          controller.sendMessage(val);
                          _msgInputController.clear();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Obx(() => IconButton(
                    icon: controller.isSending.value
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(Icons.send_rounded, color: primaryCopper),
                    onPressed: () {
                      if (_msgInputController.text.trim().isNotEmpty) {
                        controller.sendMessage(_msgInputController.text.trim());
                        _msgInputController.clear();
                      }
                    },
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  final ChatMessageModel msg;
  final Color primaryCopper;
  final bool isDark;

  const _ChatMessageBubble({
    required this.msg,
    required this.primaryCopper,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = msg.isFromMe;
    final timeStr = intl.DateFormat('hh:mm a').format(msg.timestamp);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? primaryCopper : (isDark ? AppColors.darkElevatedSurface : Theme.of(context).cardColor),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 2),
            bottomRight: Radius.circular(isMe ? 2 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '${msg.senderName} (${msg.senderRole == 'CLIENT' ? 'صاحب المشروع' : 'المستقل'})',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: primaryCopper,
                  ),
                ),
              ),
            Text(
              msg.message,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: isMe ? Colors.white : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                timeStr,
                style: TextStyle(
                  fontSize: 9.5,
                  color: isMe ? Colors.white70 : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
