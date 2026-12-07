import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

TextStyle chatTextStyle(
  double size,
  Color color, {
  double? lineHeight,
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontSize: size.sp,
  color: color,
  fontWeight: weight,
  height: lineHeight == null ? null : lineHeight / size,
);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String chatTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// "Today", "Yesterday" or the date.
String chatDayLabel(BuildContext context, DateTime day, DateTime now) {
  if (_sameDay(day, now)) return context.translate(LocalizationKeys.today);
  if (_sameDay(day, DateTime(now.year, now.month, now.day - 1))) {
    return context.translate(LocalizationKeys.yesterday);
  }
  return '${day.day}/${day.month}/${day.year}';
}

/// Time for today's messages, the day otherwise.
String chatListTime(BuildContext context, DateTime time, DateTime now) =>
    _sameDay(time, now) ? chatTime(time) : chatDayLabel(context, time, now);

bool isSameChatDay(DateTime a, DateTime b) => _sameDay(a, b);
