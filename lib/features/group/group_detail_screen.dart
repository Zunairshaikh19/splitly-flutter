import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/app_state.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/person_avatar.dart';
import '../../widgets/section_header.dart';
import '../expense/add_expense_screen.dart';
import '../expense/expense_detail_sheet.dart';
import '../settle/settle_up_screen.dart';

class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final g = state.group(groupId);
    final theme = Theme.of(context);
    final expenses = state.expensesFor(groupId);
    final debts = state.groupDebts(groupId);
    final myBalance = state.myBalanceIn(groupId);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-expense',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => AddExpenseScreen(initialGroupId: groupId),
        )),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add expense'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            title: Text(g.name),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Hero(
                            tag: 'group-${g.id}',
                            child: Container(
                              width: 56,
                              height: 56,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: g.color.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(g.emoji,
                                  style: const TextStyle(fontSize: 28)),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Total spent',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                            color: theme.colorScheme.outline)),
                                Text(formatMoney(state.groupTotal(groupId)),
                                    style: theme.textTheme.titleLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          AvatarStack(
                            people: g.memberIds.map(state.person).toList(),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              myBalance.abs() < 0.01
                                  ? 'You are all settled up 🎉'
                                  : myBalance > 0
                                      ? 'You are owed ${formatMoney(myBalance)}'
                                      : 'You owe ${formatMoney(myBalance)}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: myBalance.abs() < 0.01
                                    ? theme.colorScheme.outline
                                    : myBalance > 0
                                        ? AppColors.positive
                                        : AppColors.negative,
                              ),
                            ),
                          ),
                          FilledButton.tonal(
                            style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40)),
                            onPressed: debts.isEmpty
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => SettleUpScreen(
                                            groupId: groupId))),
                            child: const Text('Settle up'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (debts.isNotEmpty) ...[
            const SliverToBoxAdapter(
                child: SectionHeader(title: 'Who owes whom')),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Card(
                  child: Column(
                    children: [
                      for (final d in debts)
                        ListTile(
                          leading: PersonAvatar(
                              person: state.person(d.fromId), size: 36),
                          title: Text.rich(
                            TextSpan(children: [
                              TextSpan(
                                text: d.fromId == state.meId
                                    ? 'You'
                                    : state.person(d.fromId).firstName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              TextSpan(
                                  text: d.fromId == state.meId
                                      ? ' owe '
                                      : ' owes '),
                              TextSpan(
                                text: d.toId == state.meId
                                    ? 'you'
                                    : state.person(d.toId).firstName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            ]),
                          ),
                          trailing: Text(formatMoney(d.amount),
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SectionHeader(title: 'Expenses')),
          if (expenses.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                emoji: '🪙',
                title: 'No expenses yet',
                subtitle: 'Tap "Add expense" to log the first bill.',
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverList.separated(
              itemCount: expenses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final e = expenses[i];
                final payer = e.paidById == state.meId
                    ? 'You'
                    : state.person(e.paidById).firstName;
                return Dismissible(
                  key: ValueKey(e.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: AppColors.negative,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.delete_rounded,
                        color: Colors.white),
                  ),
                  onDismissed: (_) {
                    final removed = state.removeExpense(e.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        behavior: SnackBarBehavior.floating,
                        content: Text('Deleted "${e.title}"'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () {
                            if (removed != null) state.restoreExpense(removed);
                          },
                        ),
                      ));
                  },
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      onTap: () => showExpenseDetail(context, e.id),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 4),
                      leading: CategoryIcon(category: e.category),
                      title: Text(e.title,
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          '$payer paid · ${formatRelativeDate(e.date)}'),
                      trailing: Text(formatMoney(e.amount),
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
