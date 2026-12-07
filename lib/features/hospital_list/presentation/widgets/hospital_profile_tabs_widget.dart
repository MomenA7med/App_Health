import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/res/app_colors.dart';

/// 52px pill tab switcher of the hospital/pharmacy profile (selected tab is a white
/// pill with a subtle border).
class HospitalProfileTabsWidget extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final double fontSize;
  final bool showContainerBorder;

  const HospitalProfileTabsWidget({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onTabSelected,
    this.fontSize = 14,
    this.showContainerBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(999),
        border: showContainerBorder
            ? Border.all(color: AppColors.cardBorder)
            : null,
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = index == selectedIndex;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTabSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  // Don't animate to Colors.transparent (black with 0 alpha):
                  // the lerp passes through a dark gray. Use the container's
                  // own colors so the fade stays light.
                  color: isSelected
                      ? AppColors.white
                      : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.cardBorder
                        : AppColors.cardBackground,
                  ),
                ),
                child: Text(
                  tabs[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize.sp,
                    height: 24 / 14,
                    fontWeight: FontWeight.w500,
                    color: isSelected
                        ? AppColors.chatBrandText
                        : AppColors.labelSubtitle,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
