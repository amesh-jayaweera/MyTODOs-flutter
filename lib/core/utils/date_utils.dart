import 'package:intl/intl.dart';

final DateFormat _taskDateFormat = DateFormat('MMM d, yyyy');
final DateFormat _taskDateTimeFormat = DateFormat('MMM d, yyyy • HH:mm');

/// Mirrors `DateUtils.kt` using device-local timezone.
String? formatTaskDate(int? epochMillis) {
  if (epochMillis == null) return null;
  final dt = DateTime.fromMillisecondsSinceEpoch(epochMillis);
  return _taskDateFormat.format(dt);
}

String formatTaskDateTime(int epochMillis) {
  final dt = DateTime.fromMillisecondsSinceEpoch(epochMillis);
  return _taskDateTimeFormat.format(dt);
}
