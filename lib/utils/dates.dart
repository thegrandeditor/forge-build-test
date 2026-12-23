const List<String> kWeekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> kMonths = [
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

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Uses calendar arithmetic so daylight-saving changes cannot skip a day.
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime startOfWeek(DateTime d) => addDays(d, 1 - d.weekday);

String dateKey(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

String shortDate(DateTime d) => '${d.day} ${kMonths[d.month - 1]}';

String longDate(DateTime d) => '${kWeekdays[d.weekday - 1]}, ${shortDate(d)}';
