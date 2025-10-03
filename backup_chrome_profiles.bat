@echo off
setlocal enabledelayedexpansion

rem --- Folder where this .bat file is located ---
set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

rem --- Chrome User Data path ---
set "CHROME_USERDATA=%LOCALAPPDATA%\Google\Chrome\User Data"

if not exist "%CHROME_USERDATA%" (
    echo ERROR: Chrome User Data folder not found at:
    echo    "%CHROME_USERDATA%"
    pause
    goto :EOF
)

rem --- Check if Chrome is running ---
tasklist /FI "IMAGENAME eq chrome.exe" 2>NUL | findstr /I "chrome.exe" >NUL
if %ERRORLEVEL%==0 (
    echo Chrome process detected. Please close all Chrome windows first.
    echo After closing, press any key to continue...
    pause >nul
)

rem --- Count profiles ---
set /a PROFILE_COUNT=0
for /d %%D in ("%CHROME_USERDATA%\Default" "%CHROME_USERDATA%\Profile *") do (
    set /a PROFILE_COUNT+=1
    set "PROFILES[!PROFILE_COUNT!]=%%~nxD"
)

if %PROFILE_COUNT%==0 (
    echo No Chrome profiles found!
    pause
    goto :EOF
)

if %PROFILE_COUNT%==1 (
    set "ONLY_PROFILE=!PROFILES[1]!"
    set "SOURCE=%CHROME_USERDATA%\!ONLY_PROFILE!"
    set "DEST=%SCRIPT_DIR%\ChromeProfile_!ONLY_PROFILE!"
    echo Only one profile found: !ONLY_PROFILE!. Copying automatically...
    xcopy "%SOURCE%" "%DEST%" /E /I /H /Y >nul 2>&1
    if %ERRORLEVEL%==0 (
        echo SUCCESS: Profile "!ONLY_PROFILE!" copied to "%DEST%"
    ) else (
        echo WARNING: Failed to copy profile.
    )
    goto :END
)

rem --- More than one profile → show menu ---
echo.
echo ==============================
echo Chrome Profile Backup Utility
echo ==============================
echo.
echo [A] Backup ALL profiles (User Data)
echo [D] Backup Default profile only
set /a idx=1
for /L %%i in (1,1,%PROFILE_COUNT%) do (
    echo [%%i] Backup profile: !PROFILES[%%i]!
)

echo.
set /p CHOICE=Enter your choice: 

if /I "%CHOICE%"=="A" (
    set "SOURCE=%CHROME_USERDATA%"
    set "DEST=%SCRIPT_DIR%\ChromeProfiles_ALL"
    echo Copying ALL profiles...
    xcopy "%SOURCE%" "%DEST%" /E /I /H /Y >nul 2>&1
    if %ERRORLEVEL%==0 (
        echo SUCCESS: All profiles copied to "%DEST%"
    ) else (
        echo WARNING: Failed to copy ALL profiles.
    )
    goto :END
)

if /I "%CHOICE%"=="D" (
    set "SOURCE=%CHROME_USERDATA%\Default"
    set "DEST=%SCRIPT_DIR%\ChromeProfile_Default"
    echo Copying Default profile...
    xcopy "%SOURCE%" "%DEST%" /E /I /H /Y >nul 2>&1
    if %ERRORLEVEL%==0 (
        echo SUCCESS: Default profile copied to "%DEST%"
    ) else (
        echo WARNING: Failed to copy Default profile.
    )
    goto :END
)

rem --- Numeric choice ---
set "PROFILE=!PROFILES[%CHOICE%]!"
if "%PROFILE%"=="" (
    echo ERROR: Invalid choice.
    pause
    goto :EOF
)

set "SOURCE=%CHROME_USERDATA%\%PROFILE%"
set "DEST=%SCRIPT_DIR%\ChromeProfile_%PROFILE%"

echo Copying profile "%PROFILE%"...
xcopy "%SOURCE%" "%DEST%" /E /I /H /Y >nul 2>&1

if %ERRORLEVEL%==0 (
    echo SUCCESS: Profile "%PROFILE%" copied to "%DEST%"
) else (
    echo WARNING: Failed to copy profile.
)

:END
echo ------------------------
echo Done!
pause

endlocal