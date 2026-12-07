import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_style.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Title with an outlined round back button.
class ConversationsHeader extends StatelessWidget {
  final VoidCallback onBack;

  const ConversationsHeader({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56.h,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Row(
          children: [
            Material(
              color: AppColors.white,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.borderLight),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: SizedBox.square(
                  dimension: 44.r,
                  // Mirrors itself in right-to-left layouts.
                  child: Icon(Icons.chevron_left_rounded, size: 24.r),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                context.translate(LocalizationKeys.messages),
                textAlign: TextAlign.center,
                style: chatTextStyle(
                  20,
                  AppColors.textDark,
                  lineHeight: 32,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            SizedBox.square(dimension: 44.r),
          ],
        ),
      ),
    );
  }
}

class ConversationsFilters extends StatelessWidget {
  final bool unreadOnly;
  final ValueChanged<bool> onChanged;

  const ConversationsFilters({
    super.key,
    required this.unreadOnly,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _chip(context, LocalizationKeys.all, false),
        SizedBox(width: 8.w),
        _chip(context, LocalizationKeys.unreadFilter, true),
      ],
    );
  }

  Widget _chip(BuildContext context, String titleKey, bool value) {
    final bool selected = unreadOnly == value;
    return Material(
      color: selected ? AppColors.colorSecondary : AppColors.white,
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.borderLight),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => onChanged(value),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          child: Text(
            context.translate(titleKey),
            style: chatTextStyle(
              12,
              selected ? AppColors.chatBrandText : AppColors.textBody,
              lineHeight: 20,
              weight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyConversationsView extends StatelessWidget {
  final String titleKey;

  /// Hidden when null, e.g. for a doctor or an empty unread filter.
  final VoidCallback? onStart;
  final bool showDescription;

  const EmptyConversationsView({
    super.key,
    required this.titleKey,
    this.showDescription = true,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 44.h),
        SvgPicture.asset(
          AppAssetPaths.emptyConversations,
          width: 180.w,
          height: 160.h,
        ),
        SizedBox(height: 16.h),
        Text(
          context.translate(titleKey),
          textAlign: TextAlign.center,
          style: chatTextStyle(
            20,
            AppColors.textDark,
            lineHeight: 32,
            weight: FontWeight.w600,
          ),
        ),
        if (showDescription) ...[
          SizedBox(height: 16.h),
          Text(
            context.translate(LocalizationKeys.noConversationsDescription),
            textAlign: TextAlign.center,
            style: chatTextStyle(14, AppColors.textBody, lineHeight: 24),
          ),
        ],
        if (onStart != null) ...[
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: AppElevatedButton(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              shape: const StadiumBorder(),
              color: AppColors.colorPrimary,
              onPressed: onStart,
              label: Text(
                context.translate(LocalizationKeys.startConversation),
                style: chatTextStyle(
                  16,
                  AppColors.white,
                  lineHeight: 26,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
