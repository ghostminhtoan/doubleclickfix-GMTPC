use std::sync::atomic::{AtomicBool, AtomicU32, Ordering};
use std::thread::{self, JoinHandle};
use windows_sys::Win32::System::Threading::GetCurrentThreadId;
use windows_sys::Win32::UI::Input::KeyboardAndMouse::{
    RegisterHotKey, UnregisterHotKey, MOD_ALT, MOD_CONTROL, MOD_NOREPEAT, VK_F10,
};
use windows_sys::Win32::UI::WindowsAndMessaging::{
    GetMessageW, PostThreadMessageW, MSG, WM_HOTKEY, WM_QUIT,
};

const HOTKEY_ID_TOGGLE: i32 = 1;

static HOTKEY_RUNNING: AtomicBool = AtomicBool::new(false);
static HOTKEY_THREAD_ID: AtomicU32 = AtomicU32::new(0);
static TOGGLE_REQUESTED: AtomicBool = AtomicBool::new(false);

pub fn start_hotkey_listener() -> Option<JoinHandle<()>> {
    if HOTKEY_RUNNING.swap(true, Ordering::SeqCst) {
        return None;
    }

    let handle = thread::spawn(|| unsafe {
        let tid = GetCurrentThreadId();
        HOTKEY_THREAD_ID.store(tid, Ordering::SeqCst);

        let registered = RegisterHotKey(
            std::ptr::null_mut(),
            HOTKEY_ID_TOGGLE,
            MOD_CONTROL | MOD_ALT | MOD_NOREPEAT,
            VK_F10 as u32,
        );

        if registered == 0 {
            HOTKEY_RUNNING.store(false, Ordering::SeqCst);
            HOTKEY_THREAD_ID.store(0, Ordering::SeqCst);
            return;
        }

        let mut msg: MSG = std::mem::zeroed();
        while GetMessageW(&mut msg, std::ptr::null_mut(), 0, 0) > 0 {
            if msg.message == WM_HOTKEY && msg.wParam as i32 == HOTKEY_ID_TOGGLE {
                TOGGLE_REQUESTED.store(true, Ordering::SeqCst);
            }
        }

        UnregisterHotKey(std::ptr::null_mut(), HOTKEY_ID_TOGGLE);
        HOTKEY_RUNNING.store(false, Ordering::SeqCst);
        HOTKEY_THREAD_ID.store(0, Ordering::SeqCst);
    });

    Some(handle)
}

pub fn stop_hotkey_listener() {
    let tid = HOTKEY_THREAD_ID.load(Ordering::SeqCst);
    if tid != 0 {
        unsafe {
            PostThreadMessageW(tid, WM_QUIT, 0, 0);
        }
    }
}

pub fn poll_toggle_requested() -> bool {
    TOGGLE_REQUESTED.swap(false, Ordering::SeqCst)
}
