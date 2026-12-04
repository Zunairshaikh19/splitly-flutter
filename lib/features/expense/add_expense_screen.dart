import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/expense.dart';
import '../../domain/balance_calculator.dart';
import '../../state/app_state.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/person_avatar.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({
    super.key,
    this.initialGroupId,
    this.initialTitle,
    this.initialAmount,
  });

  final String? initialGroupId;
  final String? initialTitle;
  final double? initialAmount;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _inputs = <String, TextEditingController>{};

  late String _groupId;
  late String _paidById;
  late Set<String> _included;
  ExpenseCategory _category = ExpenseCategory.food;
  SplitType _split = SplitType.equal;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _groupId = widget.initialGroupId ?? state.groups.first.id;
    _paidById = state.meId;
    _title.text = widget.initialTitle ?? '';
    if (widget.initialAmount != null) {
      _amount.text = widget.initialAmount!.toStringAsFixed(0);
    }
    _resetMembers();
  }

  void _resetMembers() {
    final members = context.read<AppState>().group(_groupId).memberIds;
    _included = members.toSet();
    for (final c in _inputs.values) {
      c.dispose();
    }
    _inputs
      ..clear()
      ..addAll({for (final id in members) id: TextEditingController()});
    if (!members.contains(_paidById)) _paidById = members.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    for (final c in _inputs.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _total => double.tryParse(_amount.text) ?? 0;

  double _input(String id) => double.tryParse(_inputs[id]!.text) ?? 0;

  /// Returns the computed shares, or null with an error message.
  (Map<String, double>?, String?) _computeShares() {
    if (_total <= 0) return (null, 'Enter an amount');
    switch (_split) {
      case SplitType.equal:
        if (_included.isEmpty) return (null, 'Pick at least one person');
        return (BalanceCalculator.equalShares(_total, _included.toList()), null);
      case SplitType.exact:
        final shares = {
          for (final id in _inputs.keys)
            if (_input(id) > 0) id: _input(id),
        };
        final sum = shares.values.fold<double>(0, (a, b) => a + b);
        final left = _total - sum;
        if (left.abs() >= 0.01) {
          return (
            null,
            left > 0
                ? '${formatMoney(left, precise: true)} left to assign'
                : '${formatMoney(left, precise: true)} over the total'
          );
        }
        return (shares, null);
      case SplitType.percent:
        final pct = {
          for (final id in _inputs.keys)
            if (_input(id) > 0) id: _input(id),
        };
        final sum = pct.values.fold<double>(0, (a, b) => a + b);
        if ((sum - 100).abs() > 0.001) {
          return (null, '${(100 - sum).toStringAsFixed(1)}% left to assign');
        }
        return (BalanceCalculator.percentShares(_total, pct), null);
    }
  }

  void _save() {
    final (shares, error) = _computeShares();
    if (_title.text.trim().isEmpty) {
      _snack('Add a description');
      return;
    }
    if (shares == null) {
      _snack(error!);
      return;
    }
    context.read<AppState>().addExpense(
          groupId: _groupId,
          title: _title.text.trim(),
          amount: _total,
          paidById: _paidById,
          shares: shares,
          category: _category,
          splitType: _split,
        );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Text('Added "${_title.text.trim()}"'),
    ));
  }

  void _snack(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final group = state.group(_groupId);
    final (preview, hint) = _computeShares();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add expense'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          // Group picker
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final g in state.groups)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${g.emoji}  ${g.name}'),
                      selected: g.id == _groupId,
                      onSelected: (_) => setState(() {
                        _groupId = g.id;
                        _resetMembers();
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              CategoryIcon(category: _category, size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration:
                      const InputDecoration(hintText: 'What was it for?'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall
                ?.copyWith(fontWeight: FontWeight.w800),
            decoration: InputDecoration(
              hintText: '0',
              prefixText: 'Rs ',
              prefixStyle: theme.textTheme.titleLarge
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in ExpenseCategory.values)
                ChoiceChip(
                  avatar: Icon(c.icon, size: 18, color: c.color),
                  label: Text(c.label),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Paid by', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final id in group.memberIds)
                  _PayerOption(
                    selected: _paidById == id,
                    label: id == state.meId
                        ? 'You'
                        : state.person(id).firstName,
                    avatar: PersonAvatar(person: state.person(id), size: 44),
                    onTap: () => setState(() => _paidById = id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Split', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<SplitType>(
            segments: const [
              ButtonSegment(
                  value: SplitType.equal,
                  label: Text('Equally'),
                  icon: Icon(Icons.drag_handle_rounded)),
              ButtonSegment(
                  value: SplitType.exact,
                  label: Text('Exact'),
                  icon: Icon(Icons.pin_rounded)),
              ButtonSegment(
                  value: SplitType.percent,
                  label: Text('Percent'),
                  icon: Icon(Icons.percent_rounded)),
            ],
            selected: {_split},
            onSelectionChanged: (s) => setState(() {
              _split = s.first;
              for (final c in _inputs.values) {
                c.clear();
              }
            }),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                for (final id in group.memberIds)
                  _SplitRow(
                    key: ValueKey('$id-$_split'),
                    avatar: PersonAvatar(person: state.person(id), size: 36),
                    name: id == state.meId
                        ? 'You'
                        : state.person(id).name,
                    split: _split,
                    included: _included.contains(id),
                    share: preview?[id] ?? 0,
                    controller: _inputs[id]!,
                    onToggle: (v) => setState(() =>
                        v ? _included.add(id) : _included.remove(id)),
                    onChanged: () => setState(() {}),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: hint == null
                ? Row(
                    key: const ValueKey('ok'),
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.positive, size: 18),
                      const SizedBox(width: 6),
                      Text('Split adds up to ${formatMoney(_total)}',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: AppColors.positive)),
                    ],
                  )
                : Row(
                    key: ValueKey(hint),
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: theme.colorScheme.outline, size: 18),
                      const SizedBox(width: 6),
                      Text(hint,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: theme.colorScheme.outline)),
                    ],
                  ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Save expense'),
          ),
        ],
      ),
    );
  }
}

class _PayerOption extends StatelessWidget {
  const _PayerOption({
    required this.selected,
    required this.label,
    required this.avatar,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final Widget avatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2.5,
                  color: selected ? scheme.primary : Colors.transparent,
                ),
              ),
              child: avatar,
            ),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected ? scheme.primary : null,
                )),
          ],
        ),
      ),
    );
  }
}

class _SplitRow extends StatelessWidget {
  const _SplitRow({
    super.key,
    required this.avatar,
    required this.name,
    required this.split,
    required this.included,
    required this.share,
    required this.controller,
    required this.onToggle,
    required this.onChanged,
  });

  final Widget avatar;
  final String name;
  final SplitType split;
  final bool included;
  final double share;
  final TextEditingController controller;
  final ValueChanged<bool> onToggle;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget trailing;
    if (split == SplitType.equal) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(included ? formatMoney(share, precise: share % 1 != 0) : '-',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          Checkbox(value: included, onChanged: (v) => onToggle(v!)),
        ],
      );
    } else {
      trailing = SizedBox(
        width: 110,
        child: TextField(
          controller: controller,
          onChanged: (_) => onChanged(),
          textAlign: TextAlign.end,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          decoration: InputDecoration(
            isDense: true,
            hintText: '0',
            prefixText: split == SplitType.exact ? 'Rs ' : null,
            suffixText: split == SplitType.percent ? '%' : null,
            fillColor: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.5),
          ),
        ),
      );
    }
    return ListTile(
      leading: avatar,
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: split == SplitType.percent && share > 0
          ? Text(formatMoney(share, precise: share % 1 != 0))
          : null,
      trailing: trailing,
    );
  }
}
