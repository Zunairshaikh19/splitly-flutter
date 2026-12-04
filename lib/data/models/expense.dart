import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food & Drinks', Icons.restaurant_rounded, Color(0xFFFF8A65)),
  travel('Travel', Icons.flight_takeoff_rounded, Color(0xFF4FC3F7)),
  rent('Rent', Icons.home_rounded, Color(0xFF9575CD)),
  groceries('Groceries', Icons.shopping_basket_rounded, Color(0xFF81C784)),
  fun('Entertainment', Icons.movie_rounded, Color(0xFFF06292)),
  utilities('Utilities', Icons.bolt_rounded, Color(0xFFFFD54F)),
  other('Other', Icons.receipt_long_rounded, Color(0xFF90A4AE));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum SplitType { equal, exact, percent }

/// A single shared bill. [shares] maps person id to the amount that person
/// owes for this bill. The values always add up to [amount].
class Expense {
  const Expense({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.paidById,
    required this.shares,
    required this.date,
    this.category = ExpenseCategory.other,
    this.splitType = SplitType.equal,
    this.note,
  });

  final String id;
  final String groupId;
  final String title;
  final double amount;
  final String paidById;
  final Map<String, double> shares;
  final DateTime date;
  final ExpenseCategory category;
  final SplitType splitType;
  final String? note;
}
