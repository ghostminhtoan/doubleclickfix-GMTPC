mod hook;
mod hotkey;
mod startup;

use std::sync::atomic::Ordering;

#[no_mangle]
pub extern "C" fn engine_start() -> bool {
    let _ = hook::start_hook();
    let _ = hotkey::start_hotkey_listener();
    true
}

#[no_mangle]
pub extern "C" fn engine_stop() {
    hook::stop_hook();
    hotkey::stop_hotkey_listener();
}

#[no_mangle]
pub extern "C" fn engine_set_thresholds(left_ms: u32, right_ms: u32, middle_ms: u32) {
    hook::LEFT_THRESHOLD_MS.store(left_ms, Ordering::Relaxed);
    hook::RIGHT_THRESHOLD_MS.store(right_ms, Ordering::Relaxed);
    hook::MIDDLE_THRESHOLD_MS.store(middle_ms, Ordering::Relaxed);
}

#[no_mangle]
pub extern "C" fn engine_get_blocked_count() -> u64 {
    hook::BLOCKED_COUNT.load(Ordering::Relaxed)
}

#[no_mangle]
pub extern "C" fn engine_reset_blocked_count() {
    hook::BLOCKED_COUNT.store(0, Ordering::Relaxed);
}

#[no_mangle]
pub extern "C" fn engine_set_enabled(enabled: bool) {
    hook::ENGINE_ENABLED.store(enabled, Ordering::Relaxed);
}

#[no_mangle]
pub extern "C" fn engine_is_enabled() -> bool {
    hook::ENGINE_ENABLED.load(Ordering::Relaxed)
}

#[no_mangle]
pub extern "C" fn engine_set_ignore_injected(ignore: bool) {
    hook::IGNORE_INJECTED.store(ignore, Ordering::Relaxed);
}

#[no_mangle]
pub extern "C" fn hotkey_poll_toggle() -> bool {
    hotkey::poll_toggle_requested()
}

#[no_mangle]
pub extern "C" fn startup_is_enabled() -> bool {
    startup::is_startup_enabled()
}

#[no_mangle]
pub extern "C" fn startup_set_enabled(enabled: bool) -> bool {
    startup::set_startup_enabled(enabled)
}
