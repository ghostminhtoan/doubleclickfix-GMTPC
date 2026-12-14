import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

class BlockedStatsCard extends StatelessWidget {
  const BlockedStatsCard({
    super.key,
    required this.blockedCount,
  });

  final int blockedCount;

  @override
  Widget build(BuildContext context) {
    final formatted = NumberFormat('#,##0', 'en_US').format(blockedCount);

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      borderRadius: 16,
      tintOpacity: 0.11,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đã chặn:',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textSecondary.withValues(alpha: 0.95),
                  ),
                ),
                const SizedBox(height: 2),
                RepaintBoundary(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: formatted,
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.accentMint,
                            fontFamily: 'Segoe UI',
                          ),
                        ),
                        const TextSpan(
                          text: ' click lỗi',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                            fontFamily: 'Segoe UI',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Clicks prevented',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textSecondary.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const SizedBox(
            width: 48,
            height: 68,
            child: CustomPaint(
              painter: _WireframeMousePainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _WireframeMousePainter extends CustomPainter {
  const _WireframeMousePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final w = size.width;
    final h = size.height;

    // Dây chuột phía trên
    canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, 10), stroke);

    // Thân chuột bo tròn
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 10, w - 8, h - 12),
      const Radius.circular(18),
    );
    canvas.drawRRect(bodyRect, stroke);

    // Đường chia nút trái/phải
    canvas.drawLine(Offset(4, 30), Offset(w - 4, 30), stroke);
    canvas.drawLine(Offset(w / 2, 10), Offset(w / 2, 30), stroke);

    // Con lăn giữa phát sáng nhẹ
    final wheelPaint = Paint()
      ..color = AppTheme.accentMint
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w / 2, 20), width: 6, height: 11),
        const Radius.circular(3),
      ),
      wheelPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
