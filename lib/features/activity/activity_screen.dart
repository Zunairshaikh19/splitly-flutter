import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/app_state.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/section_header.dart';
import '../expense/expense_detail_sheet.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: const ActivityList(padding: EdgeInsets.fromLTRB(20, 0, 20, 120)),
    );
  }
}

/// Timeline of expenses and payments, grouped by day.
class ActivityList extends StatelessWidget {
  const ActivityList({super.key, this.groupId, this.padding = EdgeInsets.zero});

  final String? groupId;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.activity(groupId: groupId);
    if (items.isEmpty) {
      return const EmptyState(
        emoji: '🧾',
        title: 'No activity yet',
        subtitle: 'Add an expense and it will show up here.',
      );
    }
    final children = <Widget>[];
    String? lastDay;
    for (final item in items) {
      final day = formatRelativeDate(item.date);
      if (day != lastDay) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(day,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                  fontWeight: FontWeight.w700)),
        ));
        lastDay = day;
      }
      children.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _ActivityTile(item: item, showGroup: groupId == null),
      ));
    }
    return ListView(padding: padding, children: children);
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item, required this.showGroup});

  final ActivityItem item;
  final bool showGroup;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final theme = Theme.of(context);
    final group = state.group(item.groupId);

    if (item.settlement != null) {
      final s = item.settlement!;
      final from = s.fromId == state.meId ? 'You' : state.person(s.fromId).firstName;
      final to = s.toId == state.meId ? 'you' : state.person(s.toId).firstName;
      return Card(
        child: ListTile(
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.positive.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.check_circle_rounded,
                color: AppColors.positive),
          ),
          title: Text('$from paid $to',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
              '${s.method}${showGroup ? ' · ${group.name}' : ''}'),
          trailing: Text(formatMoney(s.amount),
              style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.positive, fontWeight: FontWeight.w800)),
        ),
      );
    }

    final e = item.expense!;
    final paidByMe = e.paidById == state.meId;
    final myShare = e.shares[state.meId] ?? 0;
    final impact = paidByMe ? e.amount - myShare : -myShare;
    final payer = paidByMe ? 'You' : state.person(e.paidById).firstName;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () => showExpenseDetail(context, e.id),
        leading: CategoryIcon(category: e.category),
        title: Text(e.title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
            '$payer paid ${formatMoney(e.amount)}${showGroup ? ' · ${group.name}' : ''}'),
        trailing: impact.abs() < 0.01
            ? Text('not involved',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: theme.colorScheme.outline))
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(impact > 0 ? 'you lent' : 'you borrowed',
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: impact > 0
                              ? AppColors.positive
                              : AppColors.negative)),
                  Text(formatMoney(impact),
                      style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: impact > 0
                              ? AppColors.positive
                              : AppColors.negative)),
                ],
              ),
      ),
    );
  }
}
