import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'glass_card.dart';

class BottomControls extends StatelessWidget {
  const BottomControls({
    super.key,
    required this.startupEnabled,
    required this.hasPendingChanges,
    required this.onToggleStartup,
    required this.onApply,
    required this.onMinimizeToTray,
    required this.onOpenSettings,
  });

  final bool startupEnabled;
  final bool hasPendingChanges;
  final ValueChanged<bool> onToggleStartup;
  final VoidCallback onApply;
  final VoidCallback onMinimizeToTray;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          borderRadius: 12,
          useBlur: false,
          tintOpacity: 0.08,
          child: Row(
            children: [
              Icon(
                Icons.keyboard_alt_outlined,
                size: 16,
                color: AppTheme.textSecondary.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Ctrl + Alt + F10: Ẩn/Hiện nhanh',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 14,
                color: Colors.white.withValues(alpha: 0.25),
              ),
              const SizedBox(width: 10),
              Text(
                'Đơn vị: ms',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Icon(
                Icons.power_settings_new_rounded,
                size: 18,
                color: AppTheme.accentMint,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Khởi động cùng Windows',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Transform.scale(
                scale: 0.85,
                child: Switch(
                  value: startupEnabled,
                  onChanged: onToggleStartup,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppTheme.accentMint,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.25),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.check_rounded,
                label: 'Áp dụng',
                highlighted: hasPendingChanges,
                onTap: onApply,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionButton(
                icon: Icons.play_circle_outline_rounded,
                label: 'Chạy ngầm',
                onTap: onMinimizeToTray,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionButton(
                icon: Icons.settings_outlined,
                label: 'Cài đặt',
                onTap: onOpenSettings,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted
          ? AppTheme.accentMint.withValues(alpha: 0.25)
          : Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: highlighted
                  ? AppTheme.accentMint
                  : Colors.white.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: highlighted ? AppTheme.accentMint : AppTheme.textPrimary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: highlighted ? AppTheme.accentMint : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
