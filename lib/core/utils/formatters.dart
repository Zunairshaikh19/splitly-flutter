import 'package:intl/intl.dart';

final _money = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs ', decimalDigits: 0);
final _moneyPrecise = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs ', decimalDigits: 2);

String formatMoney(double value, {bool precise = false}) {
  final v = value.abs();
  if (precise) return _moneyPrecise.format(v);
  return _money.format(v.roundToDouble());
}

String formatRelativeDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final d = DateTime(date.year, date.month, date.day);
  final diff = today.difference(d).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return DateFormat.EEEE().format(date);
  if (date.year == now.year) return DateFormat.MMMd().format(date);
  return DateFormat.yMMMd().format(date);
}
