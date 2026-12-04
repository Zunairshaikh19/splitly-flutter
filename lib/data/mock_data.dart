import 'package:flutter/material.dart';

import 'models/expense.dart';
import 'models/group.dart';
import 'models/person.dart';
import 'models/settlement.dart';

/// Seed data so the app looks alive on first launch. Everything is in memory.
class MockData {
  const MockData._();

  static const String meId = 'me';

  static const people = <Person>[
    Person(id: meId, name: 'Zunair Shaikh', color: Color(0xFF00BFA6)),
    Person(id: 'ali', name: 'Ali Raza', color: Color(0xFF5C6BC0)),
    Person(id: 'sara', name: 'Sara Khan', color: Color(0xFFEC407A)),
    Person(id: 'hamza', name: 'Hamza Malik', color: Color(0xFFFFA726)),
    Person(id: 'ayesha', name: 'Ayesha Noor', color: Color(0xFF26A69A)),
    Person(id: 'bilal', name: 'Bilal Ahmed', color: Color(0xFF8D6E63)),
  ];

  static DateTime _daysAgo(int d) =>
      DateTime.now().subtract(Duration(days: d, hours: d * 3 % 11));

  static final groups = <Group>[
    Group(
      id: 'g_trip',
      name: 'Hunza Trip',
      emoji: '🏔️',
      memberIds: const [meId, 'ali', 'sara', 'hamza'],
      color: const Color(0xFF4FC3F7),
      createdAt: _daysAgo(40),
    ),
    Group(
      id: 'g_flat',
      name: 'Flat 4B',
      emoji: '🏠',
      memberIds: const [meId, 'bilal', 'hamza'],
      color: const Color(0xFF9575CD),
      createdAt: _daysAgo(120),
    ),
    Group(
      id: 'g_office',
      name: 'Office Lunch',
      emoji: '🍔',
      memberIds: const [meId, 'ayesha', 'ali', 'sara'],
      color: const Color(0xFFFF8A65),
      createdAt: _daysAgo(20),
    ),
  ];

  static Map<String, double> _eq(double amount, List<String> ids) {
    final each = amount / ids.length;
    final m = {for (final id in ids) id: (each * 100).floorToDouble() / 100};
    final diff = ((amount - m.values.fold(0.0, (a, b) => a + b)) * 100).round();
    m[ids.first] = (m[ids.first]! * 100 + diff) / 100;
    return m;
  }

  static final expenses = <Expense>[
    // Hunza Trip
    Expense(
      id: 'e1', groupId: 'g_trip', title: 'Hotel in Karimabad',
      amount: 36000, paidById: meId,
      shares: _eq(36000, [meId, 'ali', 'sara', 'hamza']),
      date: _daysAgo(30), category: ExpenseCategory.travel,
    ),
    Expense(
      id: 'e2', groupId: 'g_trip', title: 'Fuel & tolls',
      amount: 14800, paidById: 'ali',
      shares: _eq(14800, [meId, 'ali', 'sara', 'hamza']),
      date: _daysAgo(31), category: ExpenseCategory.travel,
    ),
    Expense(
      id: 'e3', groupId: 'g_trip', title: 'Dinner at Cafe de Hunza',
      amount: 7600, paidById: 'sara',
      shares: _eq(7600, [meId, 'ali', 'sara', 'hamza']),
      date: _daysAgo(29), category: ExpenseCategory.food,
    ),
    Expense(
      id: 'e4', groupId: 'g_trip', title: 'Jeep to Attabad Lake',
      amount: 6000, paidById: 'hamza',
      shares: _eq(6000, [meId, 'ali', 'sara', 'hamza']),
      date: _daysAgo(28), category: ExpenseCategory.travel,
    ),
    // Flat 4B
    Expense(
      id: 'e5', groupId: 'g_flat', title: 'December rent',
      amount: 75000, paidById: 'bilal',
      shares: _eq(75000, [meId, 'bilal', 'hamza']),
      date: _daysAgo(3), category: ExpenseCategory.rent,
    ),
    Expense(
      id: 'e6', groupId: 'g_flat', title: 'Electricity bill',
      amount: 12450, paidById: 'bilal',
      shares: _eq(12450, [meId, 'bilal', 'hamza']),
      date: _daysAgo(6), category: ExpenseCategory.utilities,
    ),
    Expense(
      id: 'e7', groupId: 'g_flat', title: 'Weekly groceries',
      amount: 8200, paidById: 'hamza',
      shares: _eq(8200, [meId, 'bilal', 'hamza']),
      date: _daysAgo(2), category: ExpenseCategory.groceries,
    ),
    Expense(
      id: 'e8', groupId: 'g_flat', title: 'Internet',
      amount: 4500, paidById: meId,
      shares: _eq(4500, [meId, 'bilal', 'hamza']),
      date: _daysAgo(10), category: ExpenseCategory.utilities,
    ),
    // Office Lunch
    Expense(
      id: 'e9', groupId: 'g_office', title: 'Biryani Friday',
      amount: 3200, paidById: 'ayesha',
      shares: _eq(3200, [meId, 'ayesha', 'ali', 'sara']),
      date: _daysAgo(1), category: ExpenseCategory.food,
    ),
    Expense(
      id: 'e10', groupId: 'g_office', title: 'Movie night',
      amount: 4800, paidById: 'ali',
      shares: _eq(4800, [meId, 'ayesha', 'ali', 'sara']),
      date: _daysAgo(4), category: ExpenseCategory.fun,
    ),
    Expense(
      id: 'e11', groupId: 'g_office', title: 'Chai & samosay',
      amount: 900, paidById: 'sara',
      shares: _eq(900, [meId, 'ayesha', 'ali', 'sara']),
      date: _daysAgo(0), category: ExpenseCategory.food,
    ),
  ];

  static final settlements = <Settlement>[
    Settlement(
      id: 's1', groupId: 'g_trip', fromId: 'sara', toId: meId,
      amount: 5000, date: _daysAgo(20), method: 'JazzCash',
    ),
  ];
}
