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

rem --- Function: Safe copy file/folder ---
:SafeCopy
set "SRC=%~1"
set "DST=%~2"

if "!SRC!"=="" (
    echo WARNING: Source path is empty! Skipping...
)

if exist "!SRC!" (
    set "TMP=!DST!.tmp"
    xcopy "!SRC!" "!TMP!" /E /I /H /C /Y >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        move /Y "!TMP!" "!DST!" >nul 2>&1
        if !ERRORLEVEL! equ 0 (
            if exist "!DST!" (
                echo SUCCESS: Copied "!SRC!" to "!DST!"
            )
        ) else (
            echo WARNING: Could not move temp "!TMP!" to "!DST!"
        )
        if exist "!TMP!" del /F /Q "!TMP!" >nul 2>&1
    ) else (
        echo WARNING: Could not copy "!SRC!" to temp "!TMP!"
        if exist "!TMP!" del /F /Q "!TMP!" >nul 2>&1
    )
) else (
    echo WARNING: Source "!SRC!" does not exist.
)

rem --- Count profiles ---
set /a PROFILE_COUNT=0
set "PROFILE_LIST="

rem Default profile
if exist "%CHROME_USERDATA%\Default" (
    set /a PROFILE_COUNT+=1
    set "PROFILES[!PROFILE_COUNT!]=Default"
)

rem Other profiles
for /d %%D in ("%CHROME_USERDATA%\Profile *") do (
    set /a PROFILE_COUNT+=1
    set "PROFILES[!PROFILE_COUNT!]=%%~nxD"
)

if %PROFILE_COUNT%==0 (
    echo No Chrome profiles found!
    pause
    goto :EOF
)

rem --- Show menu ---
echo ==============================
echo Chrome Profile Backup Utility
echo ==============================
echo.
echo [A] Backup ALL profiles
for /L %%i in (1,1,%PROFILE_COUNT%) do (
    echo [%%i] Backup profile: !PROFILES[%%i]!
)
echo.

set /p CHOICE=Enter your choice: 

rem --- Handle ALL ---
if /I "%CHOICE%"=="A" (
    for /L %%i in (1,1,%PROFILE_COUNT%) do (
        set "PROFILE_NAME=!PROFILES[%%i]!"
        set "SRC=%CHROME_USERDATA%\!PROFILE_NAME!"
        set "DST=%SCRIPT_DIR%\ChromeProfile_!PROFILE_NAME!"
        echo Copying !PROFILE_NAME!...
        call :SafeCopy "!SRC!" "!DST!"
    )
    goto :END
)

rem --- Handle numeric choice ---
set "PROFILE_INDEX=%CHOICE%"
if %PROFILE_INDEX% gtr %PROFILE_COUNT% (
    echo ERROR: Invalid choice.
    pause
    goto :EOF
)

set "PROFILE_NAME=!PROFILES[%PROFILE_INDEX%]!"
set "SRC=%CHROME_USERDATA%\%PROFILE_NAME%"
set "DST=%SCRIPT_DIR%\ChromeProfile_%PROFILE_NAME%"
echo Copying %PROFILE_NAME%...
call :SafeCopy "!SRC!" "!DST!"

:END
echo ------------------------
echo Done! All selected Chrome profiles have been copied.
pause
endlocal