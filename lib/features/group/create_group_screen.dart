import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/person_avatar.dart';
import 'group_detail_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  static const _emojis = ['🏖️', '🏠', '🍕', '🎉', '✈️', '⚽', '🎮', '💼'];
  static const _colors = [
    Color(0xFF4FC3F7),
    Color(0xFF9575CD),
    Color(0xFFFF8A65),
    Color(0xFF81C784),
    Color(0xFFF06292),
    Color(0xFFFFD54F),
    Color(0xFF4DB6AC),
    Color(0xFF90A4AE),
  ];

  final _name = TextEditingController();
  int _emoji = 0;
  final _members = <String>{};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty && _members.isNotEmpty;

  void _create() {
    final state = context.read<AppState>();
    final g = state.createGroup(
      name: _name.text.trim(),
      emoji: _emojis[_emoji],
      memberIds: _members.toList(),
      color: _colors[_emoji],
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => GroupDetailScreen(groupId: g.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('New group')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _colors[_emoji].withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(_emojis[_emoji],
                  style: const TextStyle(fontSize: 44)),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _emojis.length; i++)
                ChoiceChip(
                  label: Text(_emojis[i], style: const TextStyle(fontSize: 18)),
                  selected: _emoji == i,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _emoji = i),
                ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Group name',
              hintText: 'e.g. Murree weekend',
              prefixIcon: Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Text('Add friends', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final f in state.friends)
                  CheckboxListTile(
                    value: _members.contains(f.id),
                    onChanged: (v) => setState(() =>
                        v! ? _members.add(f.id) : _members.remove(f.id)),
                    secondary: PersonAvatar(person: f, size: 36),
                    title: Text(f.name),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _valid ? _create : null,
            child: const Text('Create group'),
          ),
        ],
      ),
    );
  }
}
