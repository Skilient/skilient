/// Times as web writes them (apps/web/lib/format/time.ts): Pakistan time, whatever the phone is set to. Services send
/// RFC 3339 strings, and an empty one means there is no time.
library;

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Pakistan is five hours ahead of UTC all year.
DateTime toPkt(DateTime time) => time.toUtc().add(const Duration(hours: 5));

String _two(int n) => '$n'.padLeft(2, '0');
String _clock(DateTime pkt) => '${_two(pkt.hour)}:${_two(pkt.minute)}';
String _day(DateTime pkt) => '${pkt.day} ${_months[pkt.month - 1]}';

/// "just now", "5m", "3h", then "12 Sept, 14:30", then "12 Sept 2025" after a year.
String shortTime(DateTime then, {DateTime? now}) {
  final age = (now ?? DateTime.now()).difference(then);
  if (age.inSeconds < 60) return 'just now';
  if (age.inMinutes < 60) return '${age.inMinutes}m';
  if (age.inHours < 24) return '${age.inHours}h';
  return age.inDays < 365 ? dayAndTime(then) : dayLabel(then);
}

/// "12 Sept, 14:30".
String dayAndTime(DateTime time) {
  final pkt = toPkt(time);
  return '${_day(pkt)}, ${_clock(pkt)}';
}

/// "Sat 12 Sept, 18:00 (PKT)", for events.
String eventTime(DateTime time) {
  final pkt = toPkt(time);
  return '${_days[pkt.weekday - 1]} ${_day(pkt)}, ${_clock(pkt)} (PKT)';
}

/// "14:30", for chat bubbles.
String clockTime(DateTime time) => _clock(toPkt(time));

/// "12 Sept 2026".
String dayLabel(DateTime time) {
  final pkt = toPkt(time);
  return '${_day(pkt)} ${pkt.year}';
}

/// "Today", "Yesterday", "Saturday" within the week, then "12 Sept", with the year when it isn't this one.
String dayHeading(DateTime time, {DateTime? now}) {
  final pkt = toPkt(time), today = toPkt(now ?? DateTime.now());
  final days = DateTime.utc(today.year, today.month, today.day).difference(DateTime.utc(pkt.year, pkt.month, pkt.day)).inDays;
  if (days == 0) return 'Today';
  if (days == 1) return 'Yesterday';
  const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  if (days > 1 && days < 7) return names[pkt.weekday - 1];
  return pkt.year == today.year ? _day(pkt) : dayLabel(time);
}

/// A service's time; null for an empty or unreadable one.
DateTime? parseTime(String value) => value.isEmpty ? null : DateTime.tryParse(value);
