import 'package:flutter/material.dart';

class AppDateRangePicker {
  static Future<DateTimeRange?> show(BuildContext context, {DateTimeRange? initialDateRange}) {
    final now = DateTime.now();
    final first = DateTime(now.year - 5);
    final last = DateTime(now.year + 5);
    return showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange: initialDateRange,
      helpText: 'Select date range',
      saveText: 'Apply',
    );
  }
}
