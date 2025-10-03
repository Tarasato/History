@echo off
setlocal enabledelayedexpansion

rem --- Folder where this .bat file is located ---
set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
echo Script folder: "%SCRIPT_DIR%"
echo.

rem --- Chrome User Data folder ---
set "CHROME_USERDATA=%LOCALAPPDATA%\Google\Chrome\User Data"
if not exist "%CHROME_USERDATA%" (
    echo ERROR: Chrome User Data folder not found.
    pause
    goto :EOF
)

rem --- Check if Chrome is running ---
tasklist /FI "IMAGENAME eq chrome.exe" 2>NUL | findstr /I "chrome.exe" >NUL
if %ERRORLEVEL%==0 (
    echo Chrome is currently running! Please close all Chrome windows before proceeding.
    pause
)

rem --- Function: Safe copy file ---
:SafeCopy
set "SRC=%~1"
set "DST=%~2"

if "!SRC!"=="" (
    echo WARNING: Source file variable is empty! Skipping...
)

if exist "!SRC!" (
    set "TMP=!DST!.tmp"
    copy /Y "!SRC!" "!TMP!" >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        move /Y "!TMP!" "!DST!" >nul 2>&1
        if !ERRORLEVEL! equ 0 (
            if exist "!DST!" (
                echo SUCCESS: Copied "!SRC!" to "!DST!"
                exit /b
            )
        ) else (
            echo WARNING: Could not move temp file to "!DST!"
        )
        if exist "!TMP!" del /f /q "!TMP!" >nul 2>&1
    ) else (
        echo WARNING: Could not copy "!SRC!" to temp
        if exist "!TMP!" del /f /q "!TMP!" >nul 2>&1
    )
) else (
    echo WARNING: Source file "!SRC!" does not exist.
)

rem --- Step 1: Copy Default profile ---
if exist "%CHROME_USERDATA%\Default\History" (
    set "DEST=%SCRIPT_DIR%\Default_History"
    echo Copying Default profile History...
    call :SafeCopy "%CHROME_USERDATA%\Default\History" "%DEST%"
) else (
    echo WARNING: Default History file does not exist.
)

rem --- Step 2: Find other profiles first ---
set "PROFILE_LIST="
for /d %%D in ("%CHROME_USERDATA%\Profile *") do (
    if exist "%%D\History" (
        set "PROFILE_LIST=!PROFILE_LIST!%%D;"
    )
)

rem --- Step 3: Loop through profiles and copy ---
if "!PROFILE_LIST!"=="" (
    echo No additional Profile History files found.
) else (
    for %%P in (!PROFILE_LIST!) do (
        set "PROFILE_NAME=%%~nxP"
        set "DEST=%SCRIPT_DIR%\!PROFILE_NAME!_History"
        echo Copying !PROFILE_NAME! History...
        call :SafeCopy "%%P\History" "!DEST!"
    )
)

echo ------------------------
echo Done! All available Chrome History files have been copied next to this .bat
pause
exit
endlocal