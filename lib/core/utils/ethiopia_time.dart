/// East Africa Time. Ethiopia does not use daylight saving.
const Duration ethiopiaOffset = Duration(hours: 3);

/// Wall-clock time in Ethiopia for [instant].
DateTime ethiopiaTime(DateTime instant) {
  final DateTime shifted = instant.toUtc().add(ethiopiaOffset);
  return DateTime(
    shifted.year,
    shifted.month,
    shifted.day,
    shifted.hour,
    shifted.minute,
    shifted.second,
  );
}

/// 12-hour clock, for example `09:20 PM`.
String formatEthiopiaClock(DateTime instant) {
  final DateTime wall = ethiopiaTime(instant);
  final int hour12 = wall.hour % 12 == 0 ? 12 : wall.hour % 12;
  final String hours = hour12.toString().padLeft(2, '0');
  final String minutes = wall.minute.toString().padLeft(2, '0');
  final String suffix = wall.hour >= 12 ? 'PM' : 'AM';
  return '$hours:$minutes $suffix';
}
