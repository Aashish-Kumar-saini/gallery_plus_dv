import 'package:intl/intl.dart';

/// Formats a [DateTime] into a human-friendly timeline header:
/// "Today", "Yesterday", or "MMMM yyyy" (e.g., "December 2026").
abstract final class DateGrouping {
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');

  static String formatTimelineHeader(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) {
      return 'Today';
    }
    if (target == yesterday) {
      return 'Yesterday';
    }
    return _monthYearFormat.format(date);
  }
}
