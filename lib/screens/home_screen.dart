import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/legacy.dart';
import '../ffi/rust_bridge.dart';
import '../models/mouse_config.dart';
import '../services/config_service.dart';
import '../theme/app_theme.dart';
import '../widgets/blocked_stats_card.dart';
import '../widgets/bottom_controls.dart';
import '../widgets/mouse_button_card.dart';
import '../widgets/status_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WindowListener, TrayListener {
  final RustBridge _rust = RustBridge.instance;

  MouseConfig _savedConfig = const MouseConfig();
  MouseConfig _pendingConfig = const MouseConfig();
  bool _isActive = true;
  bool _startupEnabled = false;
  int _blockedCount = 0;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    trayManager.addListener(this);
    _initAll();
  }

  Future<void> _initAll() async {
    final loaded = await ConfigService.load();
    _rust.startEngine();
    _rust.setThresholds(
      leftMs: loaded.leftMs,
      rightMs: loaded.rightMs,
      middleMs: loaded.middleMs,
    );
    _rust.setIgnoreInjected(loaded.ignoreInjected);

    final startup = _rust.isStartupEnabled();
    await _initTray();

    if (mounted) {
      setState(() {
        _savedConfig = loaded;
        _pendingConfig = loaded;
        _startupEnabled = startup;
        _isActive = _rust.isEnabled();
        _blockedCount = _rust.getBlockedCount();
      });
    }

    _pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final count = _rust.getBlockedCount();
      if (count != _blockedCount && mounted) {
        setState(() => _blockedCount = count);
      }
      if (_rust.pollHotkeyToggle()) {
        _toggleWindowVisibility();
      }
    });
  }

  Future<void> _initTray() async {
    await trayManager.setIcon('windows/runner/resources/app_icon.ico');
    await trayManager.setToolTip('Double click fix - GMTPC');
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(key: 'show', label: 'Hiện cửa sổ'),
          MenuItem(key: 'toggle', label: 'Bật / Tạm dừng'),
          MenuItem.separator(),
          MenuItem(key: 'exit', label: 'Thoát'),
        ],
      ),
    );
  }

  Future<void> _toggleWindowVisibility() async {
    final visible = await windowManager.isVisible();
    if (visible) {
      await windowManager.hide();
    } else {
      await windowManager.show();
      await windowManager.focus();
    }
  }

  @override
  void onTrayIconMouseDown() {
    _toggleWindowVisibility();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        windowManager.show();
        windowManager.focus();
      case 'toggle':
        _toggleActive();
      case 'exit':
        _rust.stopEngine();
        windowManager.destroy();
    }
  }

  @override
  void onWindowClose() async {
    await windowManager.hide();
  }

  void _toggleActive() {
    final next = !_isActive;
    _rust.setEnabled(next);
    setState(() => _isActive = next);
  }

  Future<void> _applyConfig() async {
    _rust.setThresholds(
      leftMs: _pendingConfig.leftMs,
      rightMs: _pendingConfig.rightMs,
      middleMs: _pendingConfig.middleMs,
    );
    _rust.setIgnoreInjected(_pendingConfig.ignoreInjected);
    await ConfigService.save(_pendingConfig);

    if (!mounted) return;
    setState(() => _savedConfig = _pendingConfig);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã áp dụng và lưu cấu hình mới!'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleStartup(bool value) {
    final ok = _rust.setStartupEnabled(value);
    if (ok) {
      setState(() => _startupEnabled = value);
    }
  }

  Future<void> _openSettingsDialog() async {
    var ignoreInjected = _pendingConfig.ignoreInjected;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.deepTeal,
              title: const Text('Cài đặt nâng cao'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Bỏ qua sự kiện chuột giả lập'),
                    subtitle: const Text(
                      'Không chặn click từ macro / phần mềm điều khiển (LLMHF_INJECTED)',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: ignoreInjected,
                    activeThumbColor: AppTheme.accentMint,
                    onChanged: (v) => setDialogState(() => ignoreInjected = v),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        _rust.resetBlockedCount();
                        setState(() => _blockedCount = 0);
                        Navigator.of(ctx).pop();
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Đặt lại bộ đếm click lỗi về 0'),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Đóng'),
                ),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _pendingConfig = _pendingConfig.copyWith(
                        ignoreInjected: ignoreInjected,
                      );
                    });
                    _applyConfig();
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    windowManager.removeListener(this);
    trayManager.removeListener(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPendingChanges = _pendingConfig != _savedConfig;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Column(
          children: [
            _TitleBar(onMinimizeToTray: () => windowManager.hide()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                child: Column(
                  children: [
                    StatusHeader(
                      isActive: _isActive,
                      onToggleActive: _toggleActive,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: MouseButtonCard(
                            title: 'Chuột trái',
                            subtitle: '(Left)',
                            valueMs: _pendingConfig.leftMs,
                            accentColor: AppTheme.accentMint,
                            onChanged: (v) => setState(() {
                              _pendingConfig =
                                  _pendingConfig.copyWith(leftMs: v);
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MouseButtonCard(
                            title: 'Chuột phải',
                            subtitle: '(Right)',
                            valueMs: _pendingConfig.rightMs,
                            accentColor: AppTheme.accentCoral,
                            onChanged: (v) => setState(() {
                              _pendingConfig =
                                  _pendingConfig.copyWith(rightMs: v);
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MouseButtonCard(
                            title: 'Chuột giữa',
                            subtitle: '(Middle)',
                            valueMs: _pendingConfig.middleMs,
                            accentColor: const Color(0xFF7FA6C9),
                            onChanged: (v) => setState(() {
                              _pendingConfig =
                                  _pendingConfig.copyWith(middleMs: v);
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    BlockedStatsCard(blockedCount: _blockedCount),
                    const Spacer(),
                    BottomControls(
                      startupEnabled: _startupEnabled,
                      hasPendingChanges: hasPendingChanges,
                      onToggleStartup: _toggleStartup,
                      onApply: _applyConfig,
                      onMinimizeToTray: () => windowManager.hide(),
                      onOpenSettings: _openSettingsDialog,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.onMinimizeToTray});

  final VoidCallback onMinimizeToTray;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (_) => windowManager.startDragging(),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        color: Colors.black.withValues(alpha: 0.16),
        child: Row(
          children: [
            const Icon(Icons.mouse_rounded, size: 18, color: AppTheme.accentMint),
            const SizedBox(width: 8),
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Double click fix - GMTPC',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  'v1.0.0 • Core Rust + Flutter',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.remove_rounded, size: 16),
              color: AppTheme.textPrimary,
              tooltip: 'Thu nhỏ',
              onPressed: () => windowManager.minimize(),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 16),
              color: AppTheme.textPrimary,
              tooltip: 'Ẩn xuống khay hệ thống',
              onPressed: onMinimizeToTray,
            ),
          ],
        ),
      ),
    );
  }
}
