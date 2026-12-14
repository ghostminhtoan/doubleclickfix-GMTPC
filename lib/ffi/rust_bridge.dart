import 'dart:ffi';
import 'dart:io';
import 'package:path/path.dart' as p;

typedef _EngineStartNative = Bool Function();
typedef _EngineStartDart = bool Function();

typedef _EngineStopNative = Void Function();
typedef _EngineStopDart = void Function();

typedef _EngineSetThresholdsNative = Void Function(Uint32, Uint32, Uint32);
typedef _EngineSetThresholdsDart = void Function(int, int, int);

typedef _EngineGetBlockedCountNative = Uint64 Function();
typedef _EngineGetBlockedCountDart = int Function();

typedef _EngineResetBlockedCountNative = Void Function();
typedef _EngineResetBlockedCountDart = void Function();

typedef _EngineSetBoolNative = Void Function(Bool);
typedef _EngineSetBoolDart = void Function(bool);

typedef _EngineGetBoolNative = Bool Function();
typedef _EngineGetBoolDart = bool Function();

typedef _StartupSetEnabledNative = Bool Function(Bool);
typedef _StartupSetEnabledDart = bool Function(bool);

class RustBridge {
  RustBridge._internal() {
    _lib = _loadLibrary();
    _engineStart = _lib.lookupFunction<_EngineStartNative, _EngineStartDart>('engine_start');
    _engineStop = _lib.lookupFunction<_EngineStopNative, _EngineStopDart>('engine_stop');
    _engineSetThresholds = _lib.lookupFunction<_EngineSetThresholdsNative, _EngineSetThresholdsDart>(
      'engine_set_thresholds',
    );
    _engineGetBlockedCount =
        _lib.lookupFunction<_EngineGetBlockedCountNative, _EngineGetBlockedCountDart>(
      'engine_get_blocked_count',
    );
    _engineResetBlockedCount =
        _lib.lookupFunction<_EngineResetBlockedCountNative, _EngineResetBlockedCountDart>(
      'engine_reset_blocked_count',
    );
    _engineSetEnabled = _lib.lookupFunction<_EngineSetBoolNative, _EngineSetBoolDart>(
      'engine_set_enabled',
    );
    _engineIsEnabled = _lib.lookupFunction<_EngineGetBoolNative, _EngineGetBoolDart>(
      'engine_is_enabled',
    );
    _engineSetIgnoreInjected = _lib.lookupFunction<_EngineSetBoolNative, _EngineSetBoolDart>(
      'engine_set_ignore_injected',
    );
    _hotkeyPollToggle = _lib.lookupFunction<_EngineGetBoolNative, _EngineGetBoolDart>(
      'hotkey_poll_toggle',
    );
    _startupIsEnabled = _lib.lookupFunction<_EngineGetBoolNative, _EngineGetBoolDart>(
      'startup_is_enabled',
    );
    _startupSetEnabled = _lib.lookupFunction<_StartupSetEnabledNative, _StartupSetEnabledDart>(
      'startup_set_enabled',
    );
  }

  static final RustBridge instance = RustBridge._internal();
  late final DynamicLibrary _lib;

  late final _EngineStartDart _engineStart;
  late final _EngineStopDart _engineStop;
  late final _EngineSetThresholdsDart _engineSetThresholds;
  late final _EngineGetBlockedCountDart _engineGetBlockedCount;
  late final _EngineResetBlockedCountDart _engineResetBlockedCount;
  late final _EngineSetBoolDart _engineSetEnabled;
  late final _EngineGetBoolDart _engineIsEnabled;
  late final _EngineSetBoolDart _engineSetIgnoreInjected;
  late final _EngineGetBoolDart _hotkeyPollToggle;
  late final _EngineGetBoolDart _startupIsEnabled;
  late final _StartupSetEnabledDart _startupSetEnabled;

  static DynamicLibrary _loadLibrary() {
    const dllName = 'double_click_fix_core.dll';
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final besideExe = p.join(exeDir, dllName);
    if (File(besideExe).existsSync()) {
      return DynamicLibrary.open(besideExe);
    }

    final devPath = p.join(
      Directory.current.path,
      'rust_core',
      'target',
      'release',
      dllName,
    );
    if (File(devPath).existsSync()) {
      return DynamicLibrary.open(devPath);
    }

    return DynamicLibrary.open(dllName);
  }

  bool startEngine() => _engineStart();
  void stopEngine() => _engineStop();

  void setThresholds({
    required int leftMs,
    required int rightMs,
    required int middleMs,
  }) {
    _engineSetThresholds(leftMs, rightMs, middleMs);
  }

  int getBlockedCount() => _engineGetBlockedCount();
  void resetBlockedCount() => _engineResetBlockedCount();

  void setEnabled(bool enabled) => _engineSetEnabled(enabled);
  bool isEnabled() => _engineIsEnabled();

  void setIgnoreInjected(bool ignore) => _engineSetIgnoreInjected(ignore);
  bool pollHotkeyToggle() => _hotkeyPollToggle();

  bool isStartupEnabled() => _startupIsEnabled();
  bool setStartupEnabled(bool enabled) => _startupSetEnabled(enabled);
}
