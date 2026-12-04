import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';

/// Shows "you are owed" / "you owe" / "settled up" with the right colour.
class BalanceLabel extends StatelessWidget {
  const BalanceLabel({
    super.key,
    required this.amount,
    this.align = CrossAxisAlignment.end,
    this.owedText = 'you are owed',
    this.oweText = 'you owe',
  });

  final double amount;
  final CrossAxisAlignment align;
  final String owedText;
  final String oweText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (amount.abs() < 0.01) {
      return Text('settled up',
          style: theme.textTheme.labelMedium
              ?.copyWith(color: theme.colorScheme.outline));
    }
    final positive = amount > 0;
    final color = positive ? AppColors.positive : AppColors.negative;
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(positive ? owedText : oweText,
            style: theme.textTheme.labelSmall?.copyWith(color: color)),
        Text(formatMoney(amount),
            style: theme.textTheme.titleSmall
                ?.copyWith(color: color, fontWeight: FontWeight.w800)),
      ],
    );
  }
}
