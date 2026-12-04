import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/group.dart';
import '../../domain/debt.dart';
import '../../state/app_state.dart';
import '../../widgets/person_avatar.dart';
import '../../widgets/section_header.dart';
import 'settle_success_dialog.dart';

/// Lists debts that involve the current user. Can be filtered to one group
/// or one friend.
class SettleUpScreen extends StatelessWidget {
  const SettleUpScreen({super.key, this.groupId, this.friendId});

  final String? groupId;
  final String? friendId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final debts = state.myDebts().where((pair) {
      final (g, d) = pair;
      if (groupId != null && g.id != groupId) return false;
      if (friendId != null && d.fromId != friendId && d.toId != friendId) {
        return false;
      }
      return true;
    }).toList();

    final iOwe = debts.where((p) => p.$2.fromId == state.meId).toList();
    final owedToMe = debts.where((p) => p.$2.toId == state.meId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Settle up')),
      body: debts.isEmpty
          ? const Center(
              child: EmptyState(
                emoji: '🎉',
                title: 'All settled up!',
                subtitle: 'Nobody owes anybody here. Nice.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 40),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Text(
                    'Balances are simplified so everyone pays as few people as possible.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.outline),
                  ),
                ),
                if (iOwe.isNotEmpty) ...[
                  const SectionHeader(title: 'You owe'),
                  for (final (g, d) in iOwe) _DebtCard(group: g, debt: d),
                ],
                if (owedToMe.isNotEmpty) ...[
                  const SectionHeader(title: 'Owed to you'),
                  for (final (g, d) in owedToMe) _DebtCard(group: g, debt: d),
                ],
              ],
            ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.group, required this.debt});

  final Group group;
  final Debt debt;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final theme = Theme.of(context);
    final iPay = debt.fromId == state.meId;
    final other = state.person(iPay ? debt.toId : debt.fromId);
    final color = iPay ? AppColors.negative : AppColors.positive;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              PersonAvatar(person: other, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      iPay ? 'You owe ${other.firstName}' : '${other.firstName} owes you',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text('${group.emoji} ${group.name}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.colorScheme.outline)),
                    const SizedBox(height: 4),
                    Text(formatMoney(debt.amount),
                        style: theme.textTheme.titleMedium?.copyWith(
                            color: color, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                onPressed: () => _openPaySheet(context, iPay, other.firstName),
                child: Text(iPay ? 'Pay' : 'Record'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPaySheet(BuildContext context, bool iPay, String otherName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _PaySheet(
        title: iPay ? 'Pay $otherName' : '$otherName paid you',
        maxAmount: debt.amount,
        onConfirm: (amount, method) {
          context.read<AppState>().settleUp(
                groupId: group.id,
                fromId: debt.fromId,
                toId: debt.toId,
                amount: amount,
                method: method,
              );
          Navigator.of(sheetContext).pop();
          showSettleSuccess(context, amount: amount, name: otherName, iPaid: iPay);
        },
      ),
    );
  }
}

class _PaySheet extends StatefulWidget {
  const _PaySheet({
    required this.title,
    required this.maxAmount,
    required this.onConfirm,
  });

  final String title;
  final double maxAmount;
  final void Function(double amount, String method) onConfirm;

  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> {
  static const _methods = {
    'Cash': Icons.payments_rounded,
    'JazzCash': Icons.phone_android_rounded,
    'Easypaisa': Icons.account_balance_wallet_rounded,
    'Bank transfer': Icons.account_balance_rounded,
  };

  late final _amount =
      TextEditingController(text: widget.maxAmount.toStringAsFixed(0));
  String _method = 'Cash';

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = double.tryParse(_amount.text) ?? 0;
    final valid = amount > 0 && amount <= widget.maxAmount + 0.01;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 0, 20, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title,
              textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
            decoration: InputDecoration(
              prefixText: 'Rs ',
              helperText: 'Up to ${formatMoney(widget.maxAmount)}',
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final m in _methods.entries)
                ChoiceChip(
                  avatar: Icon(m.value, size: 18),
                  label: Text(m.key),
                  selected: _method == m.key,
                  onSelected: (_) => setState(() => _method = m.key),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: valid ? () => widget.onConfirm(amount, _method) : null,
            child: Text('Confirm ${formatMoney(amount)}'),
          ),
        ],
      ),
    );
  }
}
