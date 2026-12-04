/// "[fromId] owes [toId] [amount]".
class Debt {
  const Debt({required this.fromId, required this.toId, required this.amount});

  final String fromId;
  final String toId;
  final double amount;

  @override
  String toString() => 'Debt($fromId -> $toId: $amount)';
}
