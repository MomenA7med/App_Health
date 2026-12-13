import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Formats a price like "80 ج.م" using the current locale digits.
String formatRequestAmount(
  BuildContext context,
  double amount,
  String currencyLabel,
) {
  final String languageCode = Localizations.localeOf(context).languageCode;
  String number;
  try {
    number = NumberFormat('#,##0.##', languageCode).format(amount);
  } catch (_) {
    number = amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);
  }
  return currencyLabel.isEmpty ? number : '$number $currencyLabel';
}

/// Formats the creation time like "20 أكتوبر · 12:30 م".
String formatRequestDate(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final String languageCode = Localizations.localeOf(context).languageCode;
  try {
    return DateFormat('d MMMM · h:mm a', languageCode).format(date);
  } catch (_) {
    return DateFormat('d MMMM · h:mm a').format(date);
  }
}
