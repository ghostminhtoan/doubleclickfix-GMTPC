import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

class MouseButtonCard extends StatelessWidget {
  const MouseButtonCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.valueMs,
    required this.accentColor,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final int valueMs;
  final Color accentColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ratio = (valueMs / 150.0).clamp(0.0, 1.0);

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      borderRadius: 16,
      tintOpacity: 0.11,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RepaintBoundary(
            child: SizedBox(
              width: 30,
              height: 30,
              child: CustomPaint(
                painter: _DialIndicatorPainter(
                  ratio: ratio,
                  color: accentColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            child: Text(
              '$valueMs ms',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 6),
          RepaintBoundary(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.accentMint,
                inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                thumbColor: AppTheme.accentMint,
                overlayColor: AppTheme.accentMint.withValues(alpha: 0.16),
                trackHeight: 3.2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.5),
              ),
              child: Slider(
                value: valueMs.toDouble(),
                min: 0,
                max: 150,
                divisions: 30,
                onChanged: (v) => onChanged(v.round()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialIndicatorPainter extends CustomPainter {
  const _DialIndicatorPainter({
    required this.ratio,
    required this.color,
  });

  final double ratio;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    final sweepPaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * ratio,
      true,
      sweepPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DialIndicatorPainter oldDelegate) {
    return oldDelegate.ratio != ratio || oldDelegate.color != color;
  }
}
