use std::env;
use std::ffi::OsStr;
use std::os::windows::ffi::OsStrExt;
use windows_sys::Win32::Foundation::ERROR_SUCCESS;
use windows_sys::Win32::System::Registry::{
    RegCloseKey, RegDeleteValueW, RegOpenKeyExW, RegQueryValueExW, RegSetValueExW, HKEY,
    HKEY_CURRENT_USER, KEY_READ, KEY_WRITE, REG_SZ,
};

const RUN_SUBKEY: &str = "Software\\Microsoft\\Windows\\CurrentVersion\\Run";
const APP_VALUE_NAME: &str = "DoubleClickFixGMTPC";

fn to_wide(s: &str) -> Vec<u16> {
    OsStr::new(s)
        .encode_wide()
        .chain(std::iter::once(0))
        .collect()
}

pub fn is_startup_enabled() -> bool {
    unsafe {
        let subkey = to_wide(RUN_SUBKEY);
        let value_name = to_wide(APP_VALUE_NAME);
        let mut hkey: HKEY = std::ptr::null_mut();

        if RegOpenKeyExW(HKEY_CURRENT_USER, subkey.as_ptr(), 0, KEY_READ, &mut hkey) != ERROR_SUCCESS
        {
            return false;
        }

        let mut data_type: u32 = 0;
        let mut data_size: u32 = 0;
        let status = RegQueryValueExW(
            hkey,
            value_name.as_ptr(),
            std::ptr::null_mut(),
            &mut data_type,
            std::ptr::null_mut(),
            &mut data_size,
        );

        RegCloseKey(hkey);
        status == ERROR_SUCCESS && data_type == REG_SZ && data_size > 0
    }
}

pub fn set_startup_enabled(enabled: bool) -> bool {
    unsafe {
        let subkey = to_wide(RUN_SUBKEY);
        let value_name = to_wide(APP_VALUE_NAME);
        let mut hkey: HKEY = std::ptr::null_mut();

        if RegOpenKeyExW(
            HKEY_CURRENT_USER,
            subkey.as_ptr(),
            0,
            KEY_WRITE,
            &mut hkey,
        ) != ERROR_SUCCESS
        {
            return false;
        }

        let ok = if enabled {
            if let Ok(exe_path) = env::current_exe() {
                let quoted = format!("\"{}\"", exe_path.to_string_lossy());
                let wide_val = to_wide(&quoted);
                let byte_len = (wide_val.len() * std::mem::size_of::<u16>()) as u32;
                RegSetValueExW(
                    hkey,
                    value_name.as_ptr(),
                    0,
                    REG_SZ,
                    wide_val.as_ptr() as *const u8,
                    byte_len,
                ) == ERROR_SUCCESS
            } else {
                false
            }
        } else {
            let status = RegDeleteValueW(hkey, value_name.as_ptr());
            status == ERROR_SUCCESS || status == 2 // ERROR_FILE_NOT_FOUND
        };

        RegCloseKey(hkey);
        ok
    }
}
