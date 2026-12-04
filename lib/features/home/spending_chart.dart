import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/expense.dart';

/// Animated donut chart drawn with a CustomPainter (no chart package).
class SpendingChart extends StatelessWidget {
  const SpendingChart({super.key, required this.data});

  final Map<ExpenseCategory, double> data;

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    final theme = Theme.of(context);

    return Row(
      children: [
        SizedBox(
          width: 130,
          height: 130,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (_, t, __) => CustomPaint(
              painter: _DonutPainter(
                entries: entries,
                total: total,
                progress: t,
                trackColor: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Your share',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: theme.colorScheme.outline)),
                    Text(formatMoney(total),
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            children: [
              for (final e in entries.take(5))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: e.key.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(e.key.label,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall),
                      ),
                      Text(
                        total == 0
                            ? '0%'
                            : '${(e.value / total * 100).round()}%',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.entries,
    required this.total,
    required this.progress,
    required this.trackColor,
  });

  final List<MapEntry<ExpenseCategory, double>> entries;
  final double total;
  final double progress;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - stroke / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = trackColor);
    if (total <= 0) return;

    const gap = 0.04;
    var start = -math.pi / 2;
    final sweepTotal = math.pi * 2 * progress;
    for (final e in entries) {
      final sweep = sweepTotal * (e.value / total);
      if (sweep > gap) {
        canvas.drawArc(
            rect, start, sweep - gap, false, paint..color = e.key.color);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.progress != progress || old.entries != entries;
}
