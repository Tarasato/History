@echo off
setlocal

rem --- Folder where this .bat file is located ---
set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

echo Script folder: "%SCRIPT_DIR%"

rem --- Chrome History file path (Default profile) ---
set "CHROME_HISTORY=%LOCALAPPDATA%\Google\Chrome\User Data\Default\History"

if not exist "%CHROME_HISTORY%" (
    echo ERROR: Chrome History file not found at:
    echo    "%CHROME_HISTORY%"
    echo Please make sure Chrome is installed in the default location and using the Default profile.
    pause
    goto :EOF
)

rem --- Check if chrome.exe is running ---
tasklist /FI "IMAGENAME eq chrome.exe" 2>NUL | findstr /I "chrome.exe" >NUL
if %ERRORLEVEL%==0 (
    echo Chrome process detected. Please close all Chrome windows before proceeding.
    echo Press any key to continue after closing Chrome...
    pause >nul
)

rem --- Copy History file to the same folder as this .bat ---
set "DEST=%SCRIPT_DIR%\History"

echo Copying Chrome History...
copy /Y "%CHROME_HISTORY%" "%DEST%" >nul 2>&1

if %ERRORLEVEL%==0 (
    echo SUCCESS: History file copied to "%DEST%"
) else (
    echo WARNING: Could not copy the History file. It may be in use by Chrome or you may lack permission.
    pause
    goto :EOF
)

echo ------------------------
echo Done! History file is now next to this .bat
echo (To export as CSV: python export_history.py "%DEST%" output.csv)
pause

endlocal
