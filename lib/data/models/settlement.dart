/// A recorded payment from one person to another that clears debt.
class Settlement {
  const Settlement({
    required this.id,
    required this.groupId,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
    this.method = 'Cash',
  });

  final String id;
  final String groupId;
  final String fromId;
  final String toId;
  final double amount;
  final DateTime date;
  final String method;
}
