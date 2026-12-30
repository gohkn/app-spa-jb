class SgJbHoliday {
  const SgJbHoliday({
    required this.date,
    required this.name,
    required this.region,
    this.isLongWeekend = false,
  });

  final DateTime date;
  final String name;

  /// 'SG', 'MY/Johor', or 'SG & MY'
  final String region;
  final bool isLongWeekend;

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class SgJbHolidayCalendar {
  const SgJbHolidayCalendar._();

  static final List<SgJbHoliday> _holidays = [
    // Late 2026
    SgJbHoliday(
      date: DateTime(2026, 12, 25),
      name: 'Christmas Day',
      region: 'SG & MY',
      isLongWeekend: true,
    ),
    // 2027 Singapore & Johor Public Holidays
    SgJbHoliday(
      date: DateTime(2027, 1, 1),
      name: "New Year's Day",
      region: 'SG & MY',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 1, 22),
      name: 'Thaipusam (Johor)',
      region: 'MY/Johor',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 2, 6),
      name: 'Chinese New Year (Day 1–2)',
      region: 'SG & MY',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 3, 10),
      name: 'Hari Raya Puasa / Aidilfitri',
      region: 'SG & MY',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 3, 23),
      name: 'Sultan of Johor Birthday',
      region: 'MY/Johor',
    ),
    SgJbHoliday(
      date: DateTime(2027, 3, 26),
      name: 'Good Friday',
      region: 'SG',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 5, 1),
      name: 'Labour Day',
      region: 'SG & MY',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 5, 17),
      name: 'Hari Raya Haji',
      region: 'SG & MY',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 5, 20),
      name: 'Vesak Day',
      region: 'SG & MY',
    ),
    SgJbHoliday(
      date: DateTime(2027, 6, 7),
      name: 'Yang di-Pertuan Agong Birthday',
      region: 'MY/Johor',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 6, 16),
      name: 'Awal Muharram',
      region: 'MY/Johor',
    ),
    SgJbHoliday(
      date: DateTime(2027, 7, 23),
      name: 'Hari Hol Almarhum Sultan Iskandar',
      region: 'MY/Johor',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 8, 9),
      name: 'Singapore National Day',
      region: 'SG',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 8, 31),
      name: 'Malaysia National Day (Merdeka)',
      region: 'MY/Johor',
    ),
    SgJbHoliday(
      date: DateTime(2027, 9, 16),
      name: 'Malaysia Day',
      region: 'MY/Johor',
    ),
    SgJbHoliday(
      date: DateTime(2027, 10, 29),
      name: 'Deepavali',
      region: 'SG & MY',
      isLongWeekend: true,
    ),
    SgJbHoliday(
      date: DateTime(2027, 12, 25),
      name: 'Christmas Day',
      region: 'SG & MY',
      isLongWeekend: true,
    ),
  ];

  static List<SgJbHoliday> upcoming(DateTime now, {int limit = 4}) {
    final today = DateTime(now.year, now.month, now.day);
    final matches = _holidays
        .where((h) => !h.date.isBefore(today))
        .take(limit)
        .toList(growable: false);
    if (matches.isNotEmpty) return matches;
    return _holidays.reversed.take(limit).toList(growable: false);
  }

  static bool isHighJamSoon(SgJbHoliday holiday, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final diff = holiday.date.difference(today).inDays;
    return diff >= 0 && diff <= 14;
  }
}
