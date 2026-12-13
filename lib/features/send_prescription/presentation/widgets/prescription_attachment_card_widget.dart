import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class PrescriptionAttachmentCardWidget extends StatelessWidget {
  final String? imagePath;
  final List<String>? imagePaths;
  final VoidCallback onRemove;

  /// Removes a single image when more than one is attached.
  final ValueChanged<int>? onRemoveAt;

  const PrescriptionAttachmentCardWidget({
    super.key,
    this.imagePath,
    this.imagePaths,
    required this.onRemove,
    this.onRemoveAt,
  });

  Widget _buildRemoveButton({required VoidCallback onTap, double size = 36}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size.r,
        height: size.r,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Icon(
          Icons.close_rounded,
          size: (size * 0.56).r,
          color: AppColors.chatBrandText,
        ),
      ),
    );
  }

  /// Multi-image layout (Figma 07C): text on top, then a 2-column grid of
  /// image tiles, each with its own remove button on the top-end corner.
  Widget _buildMultiImageCard(
    BuildContext context,
    List<String> images,
    String countLabel,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.attachedPrescription),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              fontWeight: FontWeight.w500,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '$countLabel · ${context.translate(LocalizationKeys.readyToSend)}',
            style: TextStyle(
              fontSize: 12.sp,
              height: 20 / 12,
              color: AppColors.labelSubtitle,
            ),
          ),
          SizedBox(height: 12.h),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.only(top: 6.h),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: images.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 18.h,
              mainAxisExtent: 116.h,
            ),
            itemBuilder: (context, index) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.hospitalSurfaceMuted,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: _buildSingleThumbnail(
                        images[index],
                        width: 72,
                        height: 100,
                        radius: 13,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: -6.h,
                    end: -2.w,
                    child: _buildRemoveButton(
                      size: 28,
                      onTap: () => onRemoveAt != null
                          ? onRemoveAt!(index)
                          : onRemove(),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSingleThumbnail(
    String path, {
    double width = 48,
    double height = 60,
    double radius = 8,
  }) {
    final bool hasFile = path.isNotEmpty && File(path).existsSync();
    return Container(
      width: width.w,
      height: height.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(radius.r),
        border: Border.all(color: AppColors.borderLight, width: 1.0),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius.r),
        child: hasFile
            ? Image.file(
                File(path),
                fit: BoxFit.cover,
              )
            : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: (width * 0.6).w,
                      height: 2.h,
                      color: AppColors.borderLight,
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      width: (width * 0.5).w,
                      height: 2.h,
                      color: AppColors.borderLight,
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      width: (width * 0.4).w,
                      height: 2.h,
                      color: AppColors.borderLight,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveImages = (imagePaths != null && imagePaths!.isNotEmpty)
        ? imagePaths!
        : (imagePath != null && imagePath!.isNotEmpty ? [imagePath!] : <String>[]);

    final int count = effectiveImages.length;
    final String countLabel;
    if (count <= 1) {
      countLabel = context.translate(LocalizationKeys.oneImageAttached);
    } else if (count == 2) {
      countLabel = context.translate(LocalizationKeys.twoImagesAttached);
    } else {
      countLabel = context
          .translate(LocalizationKeys.imagesAttachedCount)
          .replaceAll('{count}', count.toString());
    }

    if (count > 1) {
      return _buildMultiImageCard(context, effectiveImages, countLabel);
    }

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          // Prescription thumbnail (right in RTL)
          _buildSingleThumbnail(
            effectiveImages.isNotEmpty ? effectiveImages.first : (imagePath ?? ''),
          ),
          SizedBox(width: 12.w),

          // Attachment text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.translate(LocalizationKeys.attachedPrescription),
                  style: TextStyle(
                    fontSize: 16.sp,
                    height: 26 / 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.hospitalTextPrimary,
                  ),
                ),
                Text(
                  '$countLabel · ${context.translate(LocalizationKeys.readyToSend)}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 20 / 12,
                    color: AppColors.labelSubtitle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),

          // Remove button (left in RTL)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onRemove,
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 20.r,
                color: AppColors.chatBrandText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
