import 'weather_models.dart';

/// Turns an Open-Meteo forecast payload into the app's weather shape.
///
/// Missing or non-numeric values stay null. Dates in [daily.time] are civil
/// dates for Africa/Addis_Ababa, so the weekday is taken from that date.
WeatherReport normalizeForecast({
  required String cityId,
  required String cityName,
  required Map<String, Object?> json,
  required DateTime updatedAt,
}) {
  final Map<String, Object?> current = _map(json['current']);
  final Map<String, Object?> daily = _map(json['daily']);
  final List<Object?> dates = _list(daily['time']);
  final List<Object?> codes = _list(daily['weather_code']);
  final List<Object?> highs = _list(daily['temperature_2m_max']);
  final List<Object?> lows = _list(daily['temperature_2m_min']);
  final List<Object?> rain = _list(daily['precipitation_probability_max']);

  final Map<String, Object?> hourly = _map(json['hourly']);
  final List<Object?> hourTimes = _list(hourly['time']);
  final List<Object?> hourTemps = _list(hourly['temperature_2m']);
  final List<Object?> hourCodes = _list(hourly['weather_code']);
  final DateTime hourStart = DateTime(
    updatedAt.year,
    updatedAt.month,
    updatedAt.day,
    updatedAt.hour,
  );
  final List<HourlyForecast> hours = <HourlyForecast>[];
  for (int index = 0; index < hourTimes.length && hours.length < 24; index++) {
    final DateTime? time = _civilDateTime(hourTimes[index]);
    if (time == null || time.isBefore(hourStart)) {
      continue;
    }
    hours.add(
      HourlyForecast(
        time: time,
        temperatureC: _round(_at(hourTemps, index)),
        weatherCode: _round(_at(hourCodes, index)),
      ),
    );
  }

  final List<DailyForecast> days = <DailyForecast>[];
  for (int index = 0; index < dates.length && index < 7; index++) {
    final DateTime? date = _civilDate(dates[index]);
    if (date == null) {
      continue;
    }
    days.add(
      DailyForecast(
        date: date,
        dayName: weekdayName(date),
        weatherCode: _round(_at(codes, index)),
        maxC: _round(_at(highs, index)),
        minC: _round(_at(lows, index)),
      ),
    );
  }

  final String? todayKey = _datePrefix(current['time']);
  int? rainPercent;
  if (days.isNotEmpty) {
    int rainIndex = 0;
    if (todayKey != null) {
      final int found = days.indexWhere(
        (DailyForecast day) => _dateKey(day.date) == todayKey,
      );
      if (found >= 0) {
        rainIndex = found;
      }
    }
    rainPercent = _round(_at(rain, rainIndex));
  }

  return WeatherReport(
    cityId: cityId,
    cityName: cityName,
    updatedAt: updatedAt,
    current: CurrentWeather(
      temperatureC: _round(current['temperature_2m']),
      humidityPercent: _round(current['relative_humidity_2m']),
      rainPercent: rainPercent,
      weatherCode: _round(current['weather_code']),
    ),
    daily: days,
    hourly: hours,
  );
}

Map<String, Object?> _map(Object? value) {
  if (value is Map<String, Object?>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (Object? key, Object? item) =>
          MapEntry<String, Object?>(key.toString(), item),
    );
  }
  return <String, Object?>{};
}

List<Object?> _list(Object? value) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return value.cast<Object?>();
  }
  return const <Object?>[];
}

Object? _at(List<Object?> values, int index) {
  if (index < 0 || index >= values.length) {
    return null;
  }
  return values[index];
}

int? _round(Object? value) {
  if (value is num) {
    return value.round();
  }
  return null;
}

DateTime? _civilDateTime(Object? value) {
  final DateTime? date = _civilDate(value);
  if (value is! String || date == null) {
    return date;
  }
  final int split = value.indexOf('T');
  if (split < 0 || split + 3 > value.length) {
    return date;
  }
  final String clock = value.substring(split + 1);
  final List<String> parts = clock.split(':');
  final int hour = int.tryParse(parts.first) ?? 0;
  final int minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  return DateTime(date.year, date.month, date.day, hour, minute);
}

DateTime? _civilDate(Object? value) {
  if (value is! String || value.length < 10) {
    return null;
  }
  final List<String> parts = value.substring(0, 10).split('-');
  if (parts.length != 3) {
    return null;
  }
  final int? year = int.tryParse(parts[0]);
  final int? month = int.tryParse(parts[1]);
  final int? day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) {
    return null;
  }
  return DateTime(year, month, day);
}

String? _datePrefix(Object? value) {
  if (value is String && value.length >= 10) {
    return value.substring(0, 10);
  }
  return null;
}

String _dateKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
