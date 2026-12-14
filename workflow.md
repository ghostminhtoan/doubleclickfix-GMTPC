# Quy chuẩn & Luồng xử lý — Double click fix - GMTPC

## 1. Kiến trúc tổng thể
- **Nền tảng:** Chỉ Windows (`windows` target). Không cấu hình iOS, Android, macOS, Linux, Web.
- **Core Engine (Rust):** `rust_core/` biên dịch thành `double_click_fix_core.dll` (`cdylib`), chạy `WH_MOUSE_LL` trên thread riêng (`hook.rs`), global hotkey `Ctrl + Alt + F10` (`hotkey.rs`), và Windows Startup Registry (`startup.rs`).
- **UI (Flutter):** `lib/` giao tiếp với Rust qua `dart:ffi` (`lib/ffi/rust_bridge.dart`), lưu cấu hình JSON tại `%APPDATA%\GMTPC\DoubleClickFix\config.json`.

## 2. Quy tắc code & UI
- Không chặn UI thread; mọi thao tác hook chuột chạy trên thread riêng của Rust với `thread_local!` + `Atomic*`.
- Bọc `RepaintBoundary` quanh bộ đếm click lỗi, badge trạng thái và `Slider` để giữ FPS mượt mà.
- Tránh lồng nhiều `BackdropFilter` lên nhau.
- Kéo `Slider` chỉ cập nhật UI tạm thời; chỉ ghi file JSON và đẩy ngưỡng xuống Rust khi bấm nút **Áp dụng**.

## 3. Quy trình Build & Release
1. Chạy `build.bat` để build `rust_core` (`cargo build --release`) và `flutter build windows --release`.
2. Kiểm tra `build\windows\x64\runner\Release\double_click_fix_gmtpc.exe` và `double_click_fix_core.dll`.
3. Khi cần phát hành bản Beta lên GitHub Release, chạy `upload beta.bat`.
