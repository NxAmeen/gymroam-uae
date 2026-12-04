/// Asia/Dubai is UTC+4 all year (no daylight saving).
DateTime dubaiDate(DateTime instant) {
  final local = instant.toUtc().add(const Duration(hours: 4));
  return DateTime.utc(local.year, local.month, local.day);
}

/// True from the 18th birthday, by the Dubai calendar. A 29 February birthday
/// counts from 28 February in common years, matching PostgreSQL.
bool isAdult(DateTime dob, DateTime now) {
  final lastDay = DateTime.utc(dob.year + 18, dob.month + 1, 0).day;
  final birthday = DateTime.utc(
    dob.year + 18,
    dob.month,
    dob.day > lastDay ? lastDay : dob.day,
  );
  return !dubaiDate(now).isBefore(birthday);
}
