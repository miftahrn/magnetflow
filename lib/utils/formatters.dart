import 'package:intl/intl.dart';

String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var unit = -1;
  do {
    value /= 1024;
    unit++;
  } while (value >= 1024 && unit < units.length - 1);
  return '${value.toStringAsFixed(value >= 10 ? 0 : 1)} ${units[unit]}';
}

String formatSpeed(int bytesPerSecond) =>
    '${formatFileSize(bytesPerSecond)}/dtk';

String formatDateTime(DateTime? date) {
  if (date == null) return '-';
  return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
}

String formatRemaining(int seconds) {
  if (seconds <= 0) return 'Hampir selesai';
  final duration = Duration(seconds: seconds);
  if (duration.inHours > 0) {
    return '${duration.inHours}j ${duration.inMinutes.remainder(60)}m';
  }
  return '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}d';
}
