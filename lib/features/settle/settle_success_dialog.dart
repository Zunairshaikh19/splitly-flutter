import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

Future<void> showSettleSuccess(
  BuildContext context, {
  required double amount,
  required String name,
  required bool iPaid,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close',
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, __, ___) => _SuccessDialog(
      amount: amount,
      message: iPaid ? 'You paid $name' : '$name paid you',
    ),
    transitionBuilder: (_, anim, __, child) => ScaleTransition(
      scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
      child: FadeTransition(opacity: anim, child: child),
    ),
  );
}

class _SuccessDialog extends StatefulWidget {
  const _SuccessDialog({required this.amount, required this.message});

  final double amount;
  final String message;

  @override
  State<_SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<_SuccessDialog>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Material(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          width: 300,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) => CustomPaint(
                      painter: _ConfettiPainter(_controller.value),
                      child: Center(
                        child: Transform.scale(
                          scale: Curves.elasticOut.transform(
                              (_controller.value * 1.6).clamp(0, 1)),
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: const BoxDecoration(
                              color: AppColors.positive,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded,
                                color: Colors.white, size: 44),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(formatMoney(widget.amount),
                    style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(widget.message, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);

  final double t;

  static const _colors = [
    Color(0xFF00BFA6),
    Color(0xFF1D7CF2),
    Color(0xFFFFC107),
    Color(0xFFEC407A),
    Color(0xFF7E57C2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint();
    const count = 18;
    final eased = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2;
      final dist = 30 + eased * 40;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * dist;
      paint.color = _colors[i % _colors.length].withValues(alpha: 1 - t * 0.8);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + t * 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4, -2, 8, 4), const Radius.circular(1)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
