import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/data/models/chat_message_model.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_avatar.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_style.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ChatHeader extends StatelessWidget {
  final ChatConversationModel conversation;
  final VoidCallback onBack;

  const ChatHeader({
    super.key,
    required this.conversation,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      constraints: BoxConstraints(minHeight: 84.h),
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          InkWell(
            onTap: onBack,
            customBorder: const CircleBorder(),
            child: SizedBox.square(
              dimension: 32.r,
              child: Icon(Icons.chevron_left_rounded, size: 24.r),
            ),
          ),
          SizedBox(width: 8.w),
          ChatAvatar(imageUrl: conversation.imageUrl, size: 44),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChatDayDivider extends StatelessWidget {
  final String label;

  const ChatDayDivider({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
        decoration: const ShapeDecoration(
          color: AppColors.white,
          shape: StadiumBorder(),
        ),
        child: Text(
          label,
          style: chatTextStyle(
            12,
            AppColors.chatMutedText,
            lineHeight: 20,
            weight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// My messages sit on the right, the other side's on the left.
class ChatBubble extends StatelessWidget {
  final ChatMessageModel message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final bool mine = message.isMine;
    final bool isText = message.type == ChatMessageType.text;
    final Radius large = Radius.circular(24.r);
    final Radius small = Radius.circular(8.r);

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 286.w),
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: mine ? AppColors.colorSecondary : AppColors.white,
                  border: mine
                      ? null
                      : Border.all(color: AppColors.borderLight),
                  borderRadius: BorderRadius.only(
                    topLeft: large,
                    topRight: large,
                    bottomLeft: mine ? large : small,
                    bottomRight: mine ? small : large,
                  ),
                ),
                child: Text(
                  isText
                      ? message.content
                      : context.translate(LocalizationKeys.unsupportedMessage),
                  style: chatTextStyle(
                    14,
                    isText ? AppColors.textDark : AppColors.chatMutedText,
                    lineHeight: 24,
                  ),
                ),
              ),
              SizedBox(height: 4.h),
              Row(
                textDirection: TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (mine) ...[_status(message.status), SizedBox(width: 4.w)],
                  Text(
                    chatTime(message.sentAt),
                    style: chatTextStyle(
                      10,
                      AppColors.chatMutedText,
                      lineHeight: 16,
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

  /// One tick when sent, two when delivered, coloured once read.
  Widget _status(ChatMessageStatus status) {
    switch (status) {
      case ChatMessageStatus.sent:
        return Icon(
          Icons.check_rounded,
          size: 14.r,
          color: AppColors.chatMutedText,
        );
      case ChatMessageStatus.delivered:
      case ChatMessageStatus.read:
        return SvgPicture.asset(
          AppAssetPaths.doubleCheckIcon,
          width: 14.r,
          height: 14.r,
          colorFilter: status == ChatMessageStatus.read
              ? null
              : const ColorFilter.mode(
                  AppColors.chatMutedText,
                  BlendMode.srcIn,
                ),
        );
    }
  }
}

/// Text only: attachments and voice notes are out of scope.
class ChatComposer extends StatelessWidget {
  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

  const ChatComposer({
    super.key,
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: 8.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  style: chatTextStyle(14, AppColors.textDark),
                  decoration: InputDecoration(
                    hintText: context.translate(
                      LocalizationKeys.writeYourMessage,
                    ),
                    hintStyle: chatTextStyle(14, AppColors.chatMutedText),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    border: _border,
                    enabledBorder: _border,
                    focusedBorder: _border,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final bool enabled =
                      !isSending && value.text.trim().isNotEmpty;
                  return IconButton.filled(
                    tooltip: context.translate(LocalizationKeys.send),
                    onPressed: enabled ? onSend : null,
                    style: IconButton.styleFrom(
                      fixedSize: Size.square(48.r),
                      backgroundColor: AppColors.colorPrimary,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: AppColors.colorPrimary
                          .withValues(alpha: 0.5),
                      disabledForegroundColor: AppColors.white,
                    ),
                    icon: Icon(Icons.send_rounded, size: 20.r),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  OutlineInputBorder get _border => OutlineInputBorder(
    borderRadius: BorderRadius.circular(24.r),
    borderSide: BorderSide.none,
  );
}
