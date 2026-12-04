import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/models/expense.dart';
import '../data/models/group.dart';
import '../data/models/person.dart';
import '../data/models/settlement.dart';
import '../domain/balance_calculator.dart';
import '../domain/debt.dart';

/// An entry in the activity feed: either an expense or a settlement.
class ActivityItem {
  ActivityItem.expense(Expense this.expense)
      : settlement = null,
        date = expense.date,
        groupId = expense.groupId;

  ActivityItem.settlement(Settlement this.settlement)
      : expense = null,
        date = settlement.date,
        groupId = settlement.groupId;

  final Expense? expense;
  final Settlement? settlement;
  final DateTime date;
  final String groupId;
}

/// Single source of truth for the app. In-memory only, seeded from [MockData].
class AppState extends ChangeNotifier {
  AppState()
      : _people = {for (final p in MockData.people) p.id: p},
        _groups = [...MockData.groups],
        _expenses = [...MockData.expenses],
        _settlements = [...MockData.settlements];

  final Map<String, Person> _people;
  final List<Group> _groups;
  final List<Expense> _expenses;
  final List<Settlement> _settlements;
  ThemeMode _themeMode = ThemeMode.light;
  int _idSeq = 1000;

  String get meId => MockData.meId;
  Person get me => _people[meId]!;
  ThemeMode get themeMode => _themeMode;

  List<Person> get friends =>
      _people.values.where((p) => p.id != meId).toList();
  List<Group> get groups => List.unmodifiable(_groups);

  Person person(String id) => _people[id]!;
  Group group(String id) => _groups.firstWhere((g) => g.id == id);

  String _nextId(String prefix) => '${prefix}_${_idSeq++}';

  // ---------- Queries ----------

  List<Expense> expensesFor(String groupId) =>
      _expenses.where((e) => e.groupId == groupId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  List<Settlement> settlementsFor(String groupId) =>
      _settlements.where((s) => s.groupId == groupId).toList();

  Map<String, double> groupBalances(String groupId) =>
      BalanceCalculator.netBalances(
        expenses: _expenses.where((e) => e.groupId == groupId),
        settlements: _settlements.where((s) => s.groupId == groupId),
      );

  List<Debt> groupDebts(String groupId) =>
      BalanceCalculator.simplify(groupBalances(groupId));

  double groupTotal(String groupId) => _expenses
      .where((e) => e.groupId == groupId)
      .fold(0, (sum, e) => sum + e.amount);

  /// My net position inside one group.
  double myBalanceIn(String groupId) => groupBalances(groupId)[meId] ?? 0;

  /// Net amount between me and each friend, across all groups.
  /// Positive: the friend owes me. Negative: I owe the friend.
  Map<String, double> friendBalances() {
    final result = <String, double>{};
    for (final g in _groups) {
      for (final d in groupDebts(g.id)) {
        if (d.toId == meId) {
          result[d.fromId] = (result[d.fromId] ?? 0) + d.amount;
        } else if (d.fromId == meId) {
          result[d.toId] = (result[d.toId] ?? 0) - d.amount;
        }
      }
    }
    return result;
  }

  double get totalOwedToMe => friendBalances()
      .values
      .where((v) => v > 0)
      .fold(0, (a, b) => a + b);

  double get totalIOwe => friendBalances()
      .values
      .where((v) => v < 0)
      .fold(0, (a, b) => a - b);

  /// Debts that involve me, across groups, for the settle up screen.
  List<(Group, Debt)> myDebts() => [
        for (final g in _groups)
          for (final d in groupDebts(g.id))
            if (d.fromId == meId || d.toId == meId) (g, d),
      ];

  List<ActivityItem> activity({String? groupId}) {
    final items = <ActivityItem>[
      for (final e in _expenses)
        if (groupId == null || e.groupId == groupId) ActivityItem.expense(e),
      for (final s in _settlements)
        if (groupId == null || s.groupId == groupId) ActivityItem.settlement(s),
    ]..sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  /// Spending per category, counting only my share.
  Map<ExpenseCategory, double> mySpendingByCategory() {
    final map = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      final mine = e.shares[meId] ?? 0;
      if (mine > 0) map[e.category] = (map[e.category] ?? 0) + mine;
    }
    return map;
  }

  // ---------- Mutations ----------

  void addExpense({
    required String groupId,
    required String title,
    required double amount,
    required String paidById,
    required Map<String, double> shares,
    required ExpenseCategory category,
    required SplitType splitType,
    DateTime? date,
    String? note,
  }) {
    _expenses.add(Expense(
      id: _nextId('e'),
      groupId: groupId,
      title: title,
      amount: amount,
      paidById: paidById,
      shares: shares,
      date: date ?? DateTime.now(),
      category: category,
      splitType: splitType,
      note: note,
    ));
    notifyListeners();
  }

  Expense? removeExpense(String id) {
    final i = _expenses.indexWhere((e) => e.id == id);
    if (i < 0) return null;
    final removed = _expenses.removeAt(i);
    notifyListeners();
    return removed;
  }

  void restoreExpense(Expense e) {
    _expenses.add(e);
    notifyListeners();
  }

  void settleUp({
    required String groupId,
    required String fromId,
    required String toId,
    required double amount,
    required String method,
  }) {
    _settlements.add(Settlement(
      id: _nextId('s'),
      groupId: groupId,
      fromId: fromId,
      toId: toId,
      amount: amount,
      date: DateTime.now(),
      method: method,
    ));
    notifyListeners();
  }

  Group createGroup({
    required String name,
    required String emoji,
    required List<String> memberIds,
    required Color color,
  }) {
    final g = Group(
      id: _nextId('g'),
      name: name,
      emoji: emoji,
      memberIds: {meId, ...memberIds}.toList(),
      color: color,
      createdAt: DateTime.now(),
    );
    _groups.insert(0, g);
    notifyListeners();
    return g;
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}
