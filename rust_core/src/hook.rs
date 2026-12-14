use std::cell::RefCell;
use std::sync::atomic::{AtomicBool, AtomicU32, AtomicU64, Ordering};
use std::thread::{self, JoinHandle};
use std::time::Instant;
use windows_sys::Win32::Foundation::{HINSTANCE, LPARAM, LRESULT, WPARAM};
use windows_sys::Win32::System::LibraryLoader::GetModuleHandleW;
use windows_sys::Win32::System::Threading::GetCurrentThreadId;
use windows_sys::Win32::UI::WindowsAndMessaging::{
    CallNextHookEx, DispatchMessageW, GetMessageW, PostThreadMessageW, SetWindowsHookExW,
    TranslateMessage, UnhookWindowsHookEx, HHOOK, LLMHF_INJECTED, MSG, MSLLHOOKSTRUCT,
    WH_MOUSE_LL, WM_LBUTTONDOWN, WM_LBUTTONUP, WM_MBUTTONDOWN, WM_MBUTTONUP, WM_QUIT,
    WM_RBUTTONDOWN, WM_RBUTTONUP,
};

pub static ENGINE_ENABLED: AtomicBool = AtomicBool::new(true);
pub static IGNORE_INJECTED: AtomicBool = AtomicBool::new(true);

pub static LEFT_THRESHOLD_MS: AtomicU32 = AtomicU32::new(60);
pub static RIGHT_THRESHOLD_MS: AtomicU32 = AtomicU32::new(60);
pub static MIDDLE_THRESHOLD_MS: AtomicU32 = AtomicU32::new(50);

pub static BLOCKED_COUNT: AtomicU64 = AtomicU64::new(0);

static HOOK_RUNNING: AtomicBool = AtomicBool::new(false);
static HOOK_THREAD_ID: AtomicU32 = AtomicU32::new(0);

#[derive(Default)]
struct ButtonTracker {
    last_valid_down: Option<Instant>,
    suppressed_down: bool,
}

#[derive(Default)]
struct MouseTrackers {
    left: ButtonTracker,
    right: ButtonTracker,
    middle: ButtonTracker,
}

thread_local! {
    static TRACKERS: RefCell<MouseTrackers> = RefCell::new(MouseTrackers::default());
}

fn handle_button_down(tracker: &mut ButtonTracker, threshold_ms: u32) -> bool {
    if threshold_ms == 0 {
        tracker.suppressed_down = false;
        tracker.last_valid_down = Some(Instant::now());
        return false;
    }

    let now = Instant::now();
    if let Some(prev) = tracker.last_valid_down {
        let elapsed_ms = now.saturating_duration_since(prev).as_millis();
        if elapsed_ms < threshold_ms as u128 {
            tracker.suppressed_down = true;
            BLOCKED_COUNT.fetch_add(1, Ordering::Relaxed);
            return true;
        }
    }

    tracker.suppressed_down = false;
    tracker.last_valid_down = Some(now);
    false
}

fn handle_button_up(tracker: &mut ButtonTracker) -> bool {
    if tracker.suppressed_down {
        tracker.suppressed_down = false;
        return true;
    }
    false
}

unsafe extern "system" fn mouse_proc(code: i32, wparam: WPARAM, lparam: LPARAM) -> LRESULT {
    if code >= 0 && ENGINE_ENABLED.load(Ordering::Relaxed) {
        let info = &*(lparam as *const MSLLHOOKSTRUCT);
        let is_injected = (info.flags & LLMHF_INJECTED) != 0;

        if !(IGNORE_INJECTED.load(Ordering::Relaxed) && is_injected) {
            let msg = wparam as u32;
            let should_block = TRACKERS.with(|cell| {
                let mut t = cell.borrow_mut();
                match msg {
                    WM_LBUTTONDOWN => {
                        handle_button_down(&mut t.left, LEFT_THRESHOLD_MS.load(Ordering::Relaxed))
                    }
                    WM_LBUTTONUP => handle_button_up(&mut t.left),
                    WM_RBUTTONDOWN => {
                        handle_button_down(&mut t.right, RIGHT_THRESHOLD_MS.load(Ordering::Relaxed))
                    }
                    WM_RBUTTONUP => handle_button_up(&mut t.right),
                    WM_MBUTTONDOWN => handle_button_down(
                        &mut t.middle,
                        MIDDLE_THRESHOLD_MS.load(Ordering::Relaxed),
                    ),
                    WM_MBUTTONUP => handle_button_up(&mut t.middle),
                    _ => false,
                }
            });

            if should_block {
                return 1;
            }
        }
    }

    CallNextHookEx(std::ptr::null_mut(), code, wparam, lparam)
}

pub fn start_hook() -> Option<JoinHandle<()>> {
    if HOOK_RUNNING.swap(true, Ordering::SeqCst) {
        return None;
    }

    let handle = thread::spawn(|| unsafe {
        let tid = GetCurrentThreadId();
        HOOK_THREAD_ID.store(tid, Ordering::SeqCst);

        let hmod: HINSTANCE = GetModuleHandleW(std::ptr::null());
        let hook: HHOOK = SetWindowsHookExW(WH_MOUSE_LL, Some(mouse_proc), hmod, 0);

        if hook.is_null() {
            HOOK_RUNNING.store(false, Ordering::SeqCst);
            HOOK_THREAD_ID.store(0, Ordering::SeqCst);
            return;
        }

        let mut msg: MSG = std::mem::zeroed();
        while GetMessageW(&mut msg, std::ptr::null_mut(), 0, 0) > 0 {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }

        UnhookWindowsHookEx(hook);
        HOOK_RUNNING.store(false, Ordering::SeqCst);
        HOOK_THREAD_ID.store(0, Ordering::SeqCst);
    });

    Some(handle)
}

pub fn stop_hook() {
    let tid = HOOK_THREAD_ID.load(Ordering::SeqCst);
    if tid != 0 {
        unsafe {
            PostThreadMessageW(tid, WM_QUIT, 0, 0);
        }
    }
}
