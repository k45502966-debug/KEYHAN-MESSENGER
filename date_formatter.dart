import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

class DateFormatter {
  DateFormatter._();

  static String formatMessageTime(DateTime dt) {
    final local = dt.toLocal();
    return DateFormat('HH:mm').format(local);
  }

  static String formatLastSeen(DateTime? dt, {bool isFa = true}) {
    if (dt == null) return isFa ? 'نامشخص' : 'Unknown';
    final local = dt.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);

    if (diff.inMinutes < 1) {
      return isFa ? 'لحظاتی پیش' : 'Just now';
    }
    if (diff.inHours < 1) {
      return isFa ? '${diff.inMinutes} دقیقه پیش' : '${diff.inMinutes}m ago';
    }
    if (local.year == now.year && local.month == now.month && local.day == now.day) {
      final time = DateFormat('HH:mm').format(local);
      return isFa ? 'امروز ساعت $time' : 'Today at $time';
    }

    if (isFa) {
      final jalali = Jalali.fromDateTime(local);
      return '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')}';
    }
    return DateFormat('MMM d, HH:mm').format(local);
  }

  static String formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }
}
