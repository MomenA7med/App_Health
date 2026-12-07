import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_avatar.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_style.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConversationRow extends StatelessWidget {
  final ChatConversationModel conversation;
  final VoidCallback onTap;
  final DateTime now;

  const ConversationRow({
    super.key,
    required this.conversation,
    required this.onTap,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    final bool unread = conversation.unreadCount > 0;
    final DateTime? time = conversation.lastMessageAt ?? conversation.createdAt;

    return Material(
      color: unread ? AppColors.chatUnreadRow : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          constraints: BoxConstraints(minHeight: 112.h),
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              ChatAvatar(imageUrl: conversation.imageUrl, size: 52),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.counterpartyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: chatTextStyle(
                        16,
                        AppColors.textDark,
                        lineHeight: 26,
                        weight: FontWeight.w600,
                      ),
                    ),
                    if (conversation.subtitle.isNotEmpty)
                      Text(
                        conversation.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: chatTextStyle(
                          11,
                          AppColors.textBody,
                          lineHeight: 18,
                        ),
                      ),
                    if (conversation.lastMessagePreview.isNotEmpty)
                      Text(
                        conversation.lastMessagePreview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: chatTextStyle(
                          12,
                          AppColors.textBody,
                          lineHeight: 20,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                children: [
                  if (time != null)
                    Text(
                      chatListTime(context, time, now),
                      style: chatTextStyle(
                        10,
                        AppColors.chatMutedText,
                        lineHeight: 16,
                      ),
                    ),
                  SizedBox(height: 8.h),
                  // Keeps the time in the same place on read rows.
                  Visibility(
                    visible: unread,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: const ShapeDecoration(
                        color: AppColors.colorPrimary,
                        shape: StadiumBorder(),
                      ),
                      child: Text(
                        '${conversation.unreadCount}',
                        style: chatTextStyle(
                          12,
                          AppColors.white,
                          lineHeight: 20,
                          weight: FontWeight.w500,
                        ),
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
