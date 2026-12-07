import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/res/app_colors.dart';

/// 52px pill search field used by the hospital list and the hospital
/// specialties tab.
class HospitalSearchBarWidget extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Color hintColor;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final Duration debounceDuration;

  const HospitalSearchBarWidget({
    super.key,
    required this.controller,
    required this.hintText,
    this.hintColor = AppColors.chatMutedText,
    this.onChanged,
    this.onClear,
    this.debounceDuration = const Duration(milliseconds: 500),
  });

  @override
  State<HospitalSearchBarWidget> createState() =>
      _HospitalSearchBarWidgetState();
}

class _HospitalSearchBarWidgetState extends State<HospitalSearchBarWidget> {
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onTextChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(widget.debounceDuration, () {
      widget.onChanged?.call(value);
    });
  }

  void _handleClear() {
    _debounceTimer?.cancel();
    widget.controller.clear();
    widget.onClear?.call();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.hospitalSurfaceMuted,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 24.r,
            color: AppColors.hospitalTextPrimary,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: TextField(
              controller: widget.controller,
              onChanged: _onTextChanged,
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.hospitalTextPrimary,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  fontSize: 16.sp,
                  color: widget.hintColor,
                  fontWeight: FontWeight.w400,
                ),
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                onTap: _handleClear,
                child: Icon(
                  Icons.close_rounded,
                  size: 18.r,
                  color: AppColors.chatMutedText,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
