@echo off
setlocal
chcp 65001 >nul

echo ============================================
echo   UPLOAD BETA: Double click fix - GMTPC
echo ============================================

set "RELEASE_DIR=%~dp0build\windows\x64\runner\Release"
set "ZIP_FILE=%~dp0build\DoubleClickFix-GMTPC-beta.zip"

if not exist "%RELEASE_DIR%\double_click_fix_gmtpc.exe" (
    echo [INFO] Release binary not found. Running build.bat first...
    call "%~dp0build.bat"
    if errorlevel 1 exit /b 1
)

if exist "%ZIP_FILE%" del /f /q "%ZIP_FILE%"
powershell -NoProfile -Command "Compress-Archive -Path '%RELEASE_DIR%\*' -DestinationPath '%ZIP_FILE%' -Force"
if errorlevel 1 (
    echo [ERROR] Failed to create zip archive!
    exit /b 1
)

gh release view beta >nul 2>&1
if errorlevel 1 (
    gh release create beta "%ZIP_FILE%" --prerelease --title "Beta Release" --notes "Automated beta build for Double click fix - GMTPC"
) else (
    gh release upload beta "%ZIP_FILE%" --clobber
)

if errorlevel 1 (
    echo [ERROR] GitHub CLI upload failed!
    exit /b 1
)

echo [SUCCESS] Uploaded beta release: %ZIP_FILE%
endlocal
