import 'package:flutter_test/flutter_test.dart';
import 'package:splitly/data/models/expense.dart';
import 'package:splitly/data/models/settlement.dart';
import 'package:splitly/domain/balance_calculator.dart';

Expense _expense(double amount, String payer, Map<String, double> shares) =>
    Expense(
      id: 'x',
      groupId: 'g',
      title: 't',
      amount: amount,
      paidById: payer,
      shares: shares,
      date: DateTime(2026),
    );

void main() {
  group('equalShares', () {
    test('splits evenly and keeps every paisa', () {
      final s = BalanceCalculator.equalShares(100, ['a', 'b', 'c']);
      expect(s.values.reduce((a, b) => a + b), closeTo(100, 0.001));
      expect(s['a'], 33.34);
      expect(s['b'], 33.33);
      expect(s['c'], 33.33);
    });
  });

  group('percentShares', () {
    test('turns percents into amounts that add up', () {
      final s = BalanceCalculator.percentShares(999, {'a': 50, 'b': 30, 'c': 20});
      expect(s.values.reduce((a, b) => a + b), closeTo(999, 0.001));
      expect(s['a'], 499.5);
    });
  });

  group('netBalances', () {
    test('payer is owed, others owe', () {
      final net = BalanceCalculator.netBalances(
        expenses: [
          _expense(300, 'a', {'a': 100, 'b': 100, 'c': 100}),
        ],
        settlements: const [],
      );
      expect(net, {'a': 200, 'b': -100, 'c': -100});
    });

    test('settlements reduce debt', () {
      final net = BalanceCalculator.netBalances(
        expenses: [
          _expense(300, 'a', {'a': 100, 'b': 100, 'c': 100}),
        ],
        settlements: [
          Settlement(
              id: 's',
              groupId: 'g',
              fromId: 'b',
              toId: 'a',
              amount: 100,
              date: DateTime(2026)),
        ],
      );
      expect(net['b'], 0);
      expect(net['a'], 100);
    });
  });

  group('simplify', () {
    test('chain of debts collapses to a single payment', () {
      // a owes b 50, b owes c 50  ->  a pays c 50
      final debts = BalanceCalculator.simplify({'a': -50, 'b': 0, 'c': 50});
      expect(debts.length, 1);
      expect(debts.first.fromId, 'a');
      expect(debts.first.toId, 'c');
      expect(debts.first.amount, 50);
    });

    test('uses at most n - 1 payments and clears every balance', () {
      final balances = {'a': 120.0, 'b': -45.5, 'c': -30.25, 'd': -44.25};
      final debts = BalanceCalculator.simplify(balances);
      expect(debts.length, lessThanOrEqualTo(3));
      final after = Map.of(balances);
      for (final d in debts) {
        after[d.fromId] = after[d.fromId]! + d.amount;
        after[d.toId] = after[d.toId]! - d.amount;
      }
      for (final v in after.values) {
        expect(v, closeTo(0, 0.01));
      }
    });

    test('nothing to do when everyone is even', () {
      expect(BalanceCalculator.simplify({'a': 0, 'b': 0}), isEmpty);
    });
  });
}
