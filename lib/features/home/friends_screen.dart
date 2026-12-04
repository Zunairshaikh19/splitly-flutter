import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/amount_text.dart';
import '../../widgets/person_avatar.dart';
import '../settle/settle_up_screen.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final balances = state.friendBalances();
    final friends = state.friends
      ..sort((a, b) => (balances[b.id] ?? 0)
          .abs()
          .compareTo((balances[a.id] ?? 0).abs()));

    return Scaffold(
      appBar: AppBar(title: const Text('Friends')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        itemCount: friends.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final f = friends[i];
          final bal = balances[f.id] ?? 0;
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: PersonAvatar(person: f, size: 44),
              title: Text(f.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                '${state.groups.where((g) => g.memberIds.contains(f.id)).length} shared groups',
              ),
              trailing: BalanceLabel(
                amount: bal,
                owedText: 'owes you',
                oweText: 'you owe',
              ),
              onTap: bal.abs() < 0.01
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => SettleUpScreen(friendId: f.id))),
            ),
          );
        },
      ),
    );
  }
}
