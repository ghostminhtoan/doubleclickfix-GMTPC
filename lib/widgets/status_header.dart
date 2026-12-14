import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusHeader extends StatelessWidget {
  const StatusHeader({
    super.key,
    required this.isActive,
    required this.onToggleActive,
  });

  final bool isActive;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final statusColor = isActive ? AppTheme.accentMint : AppTheme.accentCoral;

    return Column(
      children: [
        const Text(
          'Double click fix - GMTPC',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Core Rust • Flutter Framework',
          style: TextStyle(
            fontSize: 12.5,
            color: AppTheme.textSecondary.withValues(alpha: 0.9),
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 16),
        RepaintBoundary(
          child: Container(
            width: 68,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: statusColor.withValues(alpha: 0.28),
                  blurRadius: 26,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 68,
                  color: statusColor,
                ),
                Icon(
                  Icons.mouse_rounded,
                  size: 26,
                  color: statusColor,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        RepaintBoundary(
          child: InkWell(
            onTap: onToggleActive,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isActive ? 'ĐANG HOẠT ĐỘNG' : 'TẠM DỪNG',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor.withValues(alpha: 0.25),
                    ),
                    child: Center(
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
