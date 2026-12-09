import '../localization/app_translator.dart';

/// Shared helper for travel date formatting, schedule intervals, and ticket expiry.
class TravelDateHelper {
  TravelDateHelper._();

  static const int maxAdvanceBookingDays = 15;

  static const List<String> _enWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const List<String> _enMonths = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const List<String> _bnWeekdays = ['সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি', 'রবি'];
  static const List<String> _bnMonths = [
    'জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
    'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে',
  ];

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static String formatStorageDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseStorageDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw.trim());
    return parsed == null ? null : dateOnly(parsed);
  }

  static String formatDisplayDate(DateTime date, {bool? bangla}) {
    final useBangla = bangla ?? AppTranslator.isBangla;
    final weekdays = useBangla ? _bnWeekdays : _enWeekdays;
    final months = useBangla ? _bnMonths : _enMonths;
    final dayName = weekdays[date.weekday - 1];
    final monthName = months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String formatDisplayFromRaw(
    String? rawDate, {
    required DateTime fallback,
    bool? bangla,
  }) {
    final date = parseStorageDate(rawDate) ?? dateOnly(fallback);
    return formatDisplayDate(date, bangla: bangla);
  }

  static bool isWithinBookingWindow(
    DateTime target, {
    DateTime? now,
    int maxDays = maxAdvanceBookingDays,
  }) {
    final effectiveMax = maxDays.clamp(1, maxAdvanceBookingDays);
    final today = dateOnly(now ?? DateTime.now());
    final day = dateOnly(target);
    final maxDay = today.add(Duration(days: effectiveMax));
    return !day.isBefore(today) && !day.isAfter(maxDay);
  }

  static bool busRunsOnDate({
    required DateTime targetDate,
    required int intervalDays,
    int maxAdvanceDays = maxAdvanceBookingDays,
    DateTime? startDate,
    DateTime? now,
  }) {
    if (intervalDays <= 0 || intervalDays > maxAdvanceBookingDays) return false;
    if (!isWithinBookingWindow(targetDate, now: now, maxDays: maxAdvanceDays)) {
      return false;
    }
    if (intervalDays == 1) return true;

    final target = dateOnly(targetDate);
    final base = dateOnly(startDate ?? DateTime(2026, 1, 1));
    final diff = target.difference(base).inDays;
    if (startDate != null && diff < 0) return false;
    return diff.abs() % intervalDays == 0;
  }

  static bool isDeparturePassed({
    required DateTime date,
    required String departureTime,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final targetDay = dateOnly(date);
    final today = dateOnly(current);
    if (targetDay.isBefore(today)) return true;
    if (targetDay.isAfter(today)) return false;

    final depMins = parseTimeMinutes(departureTime);
    if (depMins == null) return false;
    final departureDt = DateTime(
      today.year,
      today.month,
      today.day,
      depMins ~/ 60,
      depMins % 60,
    );
    return !current.isBefore(departureDt);
  }

  static DateTime? nextTripDate({
    required int intervalDays,
    required String departureTime,
    int maxAdvanceDays = maxAdvanceBookingDays,
    DateTime? startDate,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final today = dateOnly(current);
    final effectiveMax = maxAdvanceDays.clamp(1, maxAdvanceBookingDays);

    for (var offset = 0; offset <= effectiveMax; offset++) {
      final candidate = today.add(Duration(days: offset));
      final runs = busRunsOnDate(
        targetDate: candidate,
        intervalDays: intervalDays,
        maxAdvanceDays: effectiveMax,
        startDate: startDate,
        now: current,
      );
      if (!runs) continue;
      if (offset == 0 &&
          isDeparturePassed(
            date: candidate,
            departureTime: departureTime,
            now: current,
          )) {
        continue;
      }
      return candidate;
    }
    return null;
  }

  static int? parseTimeMinutes(String raw) {
    final match = RegExp(
      r'^\s*(\d{1,2})[:.](\d{2})\s*(AM|PM)?\s*$',
      caseSensitive: false,
    ).firstMatch(raw);
    if (match == null) return null;

    var hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || minute < 0 || minute > 59) {
      return null;
    }

    final period = match.group(3)?.toUpperCase();
    if (period != null) {
      if (hour < 1 || hour > 12) return null;
      if (period == 'AM') {
        if (hour == 12) hour = 0;
      } else if (period == 'PM') {
        if (hour != 12) hour += 12;
      }
    } else if (hour < 0 || hour > 23) {
      return null;
    }
    return hour * 60 + minute;
  }

  static DateTime computeArrivalDateTime({
    required String? travelDate,
    required String departureTime,
    required String arrivalTime,
    required DateTime fallbackDate,
  }) {
    final base = parseStorageDate(travelDate) ?? dateOnly(fallbackDate);
    final arrMins = parseTimeMinutes(arrivalTime);
    if (arrMins == null) {
      return DateTime(base.year, base.month, base.day, 23, 59);
    }
    final depMins = parseTimeMinutes(departureTime);
    final arrivalDay = (depMins != null && arrMins < depMins)
        ? base.add(const Duration(days: 1))
        : base;
    return DateTime(
      arrivalDay.year,
      arrivalDay.month,
      arrivalDay.day,
      arrMins ~/ 60,
      arrMins % 60,
    );
  }

  static bool isTicketExpired({
    required String? travelDate,
    required String departureTime,
    required String arrivalTime,
    required DateTime fallbackDate,
    DateTime? now,
  }) {
    final arrivalDt = computeArrivalDateTime(
      travelDate: travelDate,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      fallbackDate: fallbackDate,
    );
    return (now ?? DateTime.now()).isAfter(arrivalDt);
  }
}
