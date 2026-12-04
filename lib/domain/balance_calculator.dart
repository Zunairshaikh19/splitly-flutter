import '../data/models/expense.dart';
import '../data/models/settlement.dart';
import 'debt.dart';

/// Pure functions that turn expenses and settlements into balances and a
/// minimal list of payments. Kept free of Flutter so it is easy to unit test.
class BalanceCalculator {
  const BalanceCalculator._();

  static const double _epsilon = 0.005;

  /// Net balance per person. Positive means the group owes them money,
  /// negative means they owe the group.
  static Map<String, double> netBalances({
    required Iterable<Expense> expenses,
    required Iterable<Settlement> settlements,
  }) {
    final net = <String, double>{};
    void add(String id, double v) => net[id] = (net[id] ?? 0) + v;

    for (final e in expenses) {
      add(e.paidById, e.amount);
      e.shares.forEach((id, share) => add(id, -share));
    }
    for (final s in settlements) {
      add(s.fromId, s.amount);
      add(s.toId, -s.amount);
    }
    net.updateAll((_, v) => _round(v));
    return net;
  }

  /// Greedy debt simplification: repeatedly match the biggest debtor with the
  /// biggest creditor. Produces at most n - 1 payments for n people.
  static List<Debt> simplify(Map<String, double> balances) {
    final creditors = <MapEntry<String, double>>[];
    final debtors = <MapEntry<String, double>>[];
    balances.forEach((id, v) {
      if (v > _epsilon) creditors.add(MapEntry(id, v));
      if (v < -_epsilon) debtors.add(MapEntry(id, -v));
    });

    final result = <Debt>[];
    while (creditors.isNotEmpty && debtors.isNotEmpty) {
      creditors.sort((a, b) => b.value.compareTo(a.value));
      debtors.sort((a, b) => b.value.compareTo(a.value));
      final c = creditors.removeAt(0);
      final d = debtors.removeAt(0);
      final pay = _round(c.value < d.value ? c.value : d.value);
      result.add(Debt(fromId: d.key, toId: c.key, amount: pay));

      final cLeft = _round(c.value - pay);
      final dLeft = _round(d.value - pay);
      if (cLeft > _epsilon) creditors.add(MapEntry(c.key, cLeft));
      if (dLeft > _epsilon) debtors.add(MapEntry(d.key, dLeft));
    }
    return result;
  }

  /// Splits [amount] equally between [ids], putting leftover paisa on the
  /// first people so the shares always add up exactly.
  static Map<String, double> equalShares(double amount, List<String> ids) {
    if (ids.isEmpty) return {};
    final totalCents = (amount * 100).round();
    final base = totalCents ~/ ids.length;
    var remainder = totalCents - base * ids.length;
    final shares = <String, double>{};
    for (final id in ids) {
      final cents = base + (remainder > 0 ? 1 : 0);
      if (remainder > 0) remainder--;
      shares[id] = cents / 100;
    }
    return shares;
  }

  /// Converts percentages (0-100) into amounts that add up to [amount].
  static Map<String, double> percentShares(
      double amount, Map<String, double> percents) {
    final totalCents = (amount * 100).round();
    final shares = <String, double>{};
    var assigned = 0;
    final ids = percents.keys.toList();
    for (var i = 0; i < ids.length; i++) {
      final id = ids[i];
      final cents = i == ids.length - 1
          ? totalCents - assigned
          : (totalCents * percents[id]! / 100).round();
      assigned += cents;
      shares[id] = cents / 100;
    }
    return shares;
  }

  static double _round(double v) => (v * 100).roundToDouble() / 100;
}
