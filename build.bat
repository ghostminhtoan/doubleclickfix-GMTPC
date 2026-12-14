@echo off
setlocal
chcp 65001 >nul

echo ============================================
echo   BUILD: Double click fix - GMTPC (Release)
echo ============================================

echo [1/2] Building Rust core engine...
pushd "%~dp0rust_core"
cargo build --release
if errorlevel 1 (
    echo [ERROR] Rust build failed!
    popd
    exit /b 1
)
popd

echo [2/2] Building Flutter Windows Release...
pushd "%~dp0"
call flutter build windows --release
if errorlevel 1 (
    echo [ERROR] Flutter build failed!
    popd
    exit /b 1
)
popd

echo.
echo [SUCCESS] Build completed!
echo EXE: %~dp0build\windows\x64\runner\Release\double_click_fix_gmtpc.exe
echo DLL: %~dp0build\windows\x64\runner\Release\double_click_fix_core.dll
endlocal
