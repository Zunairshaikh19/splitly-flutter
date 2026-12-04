import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../state/app_state.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/person_avatar.dart';

Future<void> showExpenseDetail(BuildContext context, String expenseId) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _ExpenseDetailSheet(expenseId: expenseId),
  );
}

class _ExpenseDetailSheet extends StatelessWidget {
  const _ExpenseDetailSheet({required this.expenseId});

  final String expenseId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final matches = state.activity().where((a) => a.expense?.id == expenseId);
    if (matches.isEmpty) return const SizedBox(height: 120);
    final e = matches.first.expense!;
    final theme = Theme.of(context);
    final payer = state.person(e.paidById);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryIcon(category: e.category, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.title, style: theme.textTheme.titleLarge),
                    Text(
                      '${state.group(e.groupId).name} · ${DateFormat.yMMMd().format(e.date)}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.outline),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(formatMoney(e.amount),
              style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Row(
            children: [
              PersonAvatar(person: payer, size: 22),
              const SizedBox(width: 8),
              Text(
                '${e.paidById == state.meId ? 'You' : payer.name} paid the full amount',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          const Divider(height: 32),
          Text('Split ${e.splitType.name}',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.outline)),
          const SizedBox(height: 8),
          for (final entry in e.shares.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  PersonAvatar(person: state.person(entry.key), size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      entry.key == state.meId
                          ? 'You'
                          : state.person(entry.key).name,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  Text(
                    entry.key == e.paidById
                        ? 'paid, share ${formatMoney(entry.value)}'
                        : 'owes ${formatMoney(entry.value)}',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
