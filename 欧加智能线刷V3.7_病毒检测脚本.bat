@echo off
title XRed RAT Killer - v1.0
color 0A

echo ================================================================
echo        XRed RAT Killer - One-Click Removal Tool
echo        Target: XRed57 (oujia flash tool V3.7)
echo        Family: Worm:Win32/AutoRun!pz
echo ================================================================
echo.

:: Check admin rights
net session >/dev/null 2>&1
if %errorlevel% neq 0 (
    echo [!] Admin required. Requesting elevation...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo [OK] Running as administrator
echo.
echo ================================================================
echo   STEP 1: Killing malicious processes
echo ================================================================
echo.

set "KILL_COUNT=0"

for %%p in (Synaptics.exe Synaptics.dll Synaptics2X xred.exe cachex.exe) do (
    tasklist /FI "IMAGENAME eq %%p" 2>nul | find /I "%%p" >nul
    if not errorlevel 1 (
        echo   [KILL] %%p
        taskkill /F /IM %%p /T >nul 2>&1
        set /a KILL_COUNT+=1
    )
)

if %KILL_COUNT% equ 0 (
    echo   [OK] No malicious processes found
) else (
    echo   [OK] Killed %KILL_COUNT% process(es)
)

echo.
echo ================================================================
echo   STEP 2: Deleting malicious files
echo ================================================================
echo.

set "DEL_COUNT=0"

:: System directories
if exist "C:\Windows\Synaptics.exe" (
    echo   [DEL] C:\Windows\Synaptics.exe
    attrib -h -s -r "C:\Windows\Synaptics.exe" >nul 2>&1
    del /F /Q "C:\Windows\Synaptics.exe" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "C:\Windows\Synaptics.dll" (
    echo   [DEL] C:\Windows\Synaptics.dll
    attrib -h -s -r "C:\Windows\Synaptics.dll" >nul 2>&1
    del /F /Q "C:\Windows\Synaptics.dll" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "C:\Windows\Synaptics2X" (
    echo   [DEL] C:\Windows\Synaptics2X
    attrib -h -s -r "C:\Windows\Synaptics2X" >nul 2>&1
    del /F /Q "C:\Windows\Synaptics2X" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "C:\Windows\System32\Synaptics.exe" (
    echo   [DEL] C:\Windows\System32\Synaptics.exe
    attrib -h -s -r "C:\Windows\System32\Synaptics.exe" >nul 2>&1
    del /F /Q "C:\Windows\System32\Synaptics.exe" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "C:\Windows\System32\cachex.ini" (
    echo   [DEL] C:\Windows\System32\cachex.ini
    attrib -h -s -r "C:\Windows\System32\cachex.ini" >nul 2>&1
    del /F /Q "C:\Windows\System32\cachex.ini" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "C:\Windows\Temp\Synaptics.exe" (
    echo   [DEL] C:\Windows\Temp\Synaptics.exe
    attrib -h -s -r "C:\Windows\Temp\Synaptics.exe" >nul 2>&1
    del /F /Q "C:\Windows\Temp\Synaptics.exe" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "C:\Windows\Temp\Synaptics.dll" (
    echo   [DEL] C:\Windows\Temp\Synaptics.dll
    attrib -h -s -r "C:\Windows\Temp\Synaptics.dll" >nul 2>&1
    del /F /Q "C:\Windows\Temp\Synaptics.dll" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "C:\Windows\Temp\cachex.ini" (
    echo   [DEL] C:\Windows\Temp\cachex.ini
    attrib -h -s -r "C:\Windows\Temp\cachex.ini" >nul 2>&1
    del /F /Q "C:\Windows\Temp\cachex.ini" >nul 2>&1
    set /a DEL_COUNT+=1
)

:: User temp directories
if exist "%TEMP%\Synaptics.exe" (
    echo   [DEL] %TEMP%\Synaptics.exe
    attrib -h -s -r "%TEMP%\Synaptics.exe" >nul 2>&1
    del /F /Q "%TEMP%\Synaptics.exe" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%TEMP%\Synaptics.dll" (
    echo   [DEL] %TEMP%\Synaptics.dll
    attrib -h -s -r "%TEMP%\Synaptics.dll" >nul 2>&1
    del /F /Q "%TEMP%\Synaptics.dll" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%TEMP%\Synaptics2X" (
    echo   [DEL] %TEMP%\Synaptics2X
    attrib -h -s -r "%TEMP%\Synaptics2X" >nul 2>&1
    del /F /Q "%TEMP%\Synaptics2X" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%TEMP%\cachex.ini" (
    echo   [DEL] %TEMP%\cachex.ini
    attrib -h -s -r "%TEMP%\cachex.ini" >nul 2>&1
    del /F /Q "%TEMP%\cachex.ini" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%TEMP%\SUpdate.ini" (
    echo   [DEL] %TEMP%\SUpdate.ini
    attrib -h -s -r "%TEMP%\SUpdate.ini" >nul 2>&1
    del /F /Q "%TEMP%\SUpdate.ini" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%TEMP%\SSLLibrary.dll" (
    echo   [DEL] %TEMP%\SSLLibrary.dll
    attrib -h -s -r "%TEMP%\SSLLibrary.dll" >nul 2>&1
    del /F /Q "%TEMP%\SSLLibrary.dll" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%APPDATA%\Synaptics.exe" (
    echo   [DEL] %APPDATA%\Synaptics.exe
    attrib -h -s -r "%APPDATA%\Synaptics.exe" >nul 2>&1
    del /F /Q "%APPDATA%\Synaptics.exe" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%APPDATA%\cachex.ini" (
    echo   [DEL] %APPDATA%\cachex.ini
    attrib -h -s -r "%APPDATA%\cachex.ini" >nul 2>&1
    del /F /Q "%APPDATA%\cachex.ini" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%APPDATA%\SUpdate.ini" (
    echo   [DEL] %APPDATA%\SUpdate.ini
    attrib -h -s -r "%APPDATA%\SUpdate.ini" >nul 2>&1
    del /F /Q "%APPDATA%\SUpdate.ini" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%LOCALAPPDATA%\Synaptics.exe" (
    echo   [DEL] %LOCALAPPDATA%\Synaptics.exe
    attrib -h -s -r "%LOCALAPPDATA%\Synaptics.exe" >nul 2>&1
    del /F /Q "%LOCALAPPDATA%\Synaptics.exe" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%LOCALAPPDATA%\cachex.ini" (
    echo   [DEL] %LOCALAPPDATA%\cachex.ini
    attrib -h -s -r "%LOCALAPPDATA%\cachex.ini" >nul 2>&1
    del /F /Q "%LOCALAPPDATA%\cachex.ini" >nul 2>&1
    set /a DEL_COUNT+=1
)

:: Delete original sample from desktop
if exist "%USERPROFILE%\Desktop\oujia_flash_V3.7.zip" (
    echo   [DEL] Desktop sample (zip)
    del /F /Q "%USERPROFILE%\Desktop\oujia_flash_V3.7.zip" >nul 2>&1
    set /a DEL_COUNT+=1
)
if exist "%USERPROFILE%\Desktop\oujia_flash_V3.7.exe" (
    echo   [DEL] Desktop sample (exe)
    del /F /Q "%USERPROFILE%\Desktop\oujia_flash_V3.7.exe" >nul 2>&1
    set /a DEL_COUNT+=1
)

if %DEL_COUNT% equ 0 (
    echo   [OK] No malicious files found
) else (
    echo   [OK] Deleted %DEL_COUNT% file(s)
)

echo.
echo ================================================================
echo   STEP 3: Cleaning registry auto-start entries
echo ================================================================
echo.

set "REG_COUNT=0"

:: HKLM Run
for %%v in (Synaptics Synaptics2X cachex XRed xred) do (
    reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v %%v >nul 2>&1
    if not errorlevel 1 (
        echo   [REG] Deleting HKLM\...\Run\%%v
        reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v %%v /f >nul 2>&1
        set /a REG_COUNT+=1
    )
)

:: HKCU Run
for %%v in (Synaptics Synaptics2X cachex XRed xred) do (
    reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v %%v >nul 2>&1
    if not errorlevel 1 (
        echo   [REG] Deleting HKCU\...\Run\%%v
        reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v %%v /f >nul 2>&1
        set /a REG_COUNT+=1
    )
)

:: WOW6432Node Run
for %%v in (Synaptics Synaptics2X cachex XRed xred) do (
    reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run" /v %%v >nul 2>&1
    if not errorlevel 1 (
        echo   [REG] Deleting WOW6432Node\...\Run\%%v
        reg delete "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run" /v %%v /f >nul 2>&1
        set /a REG_COUNT+=1
    )
)

:: RunOnce
for %%v in (Synaptics Synaptics2X cachex XRed xred) do (
    reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce" /v %%v >nul 2>&1
    if not errorlevel 1 (
        echo   [REG] Deleting RunOnce\%%v
        reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce" /v %%v /f >nul 2>&1
        set /a REG_COUNT+=1
    )
)

if %REG_COUNT% equ 0 (
    echo   [OK] Registry is clean
) else (
    echo   [OK] Removed %REG_COUNT% registry entries
)

echo.
echo ================================================================
echo   STEP 4: Removing malicious services
echo ================================================================
echo.

set "SVC_COUNT=0"

for %%s in (Synaptics SynapticsService cachex XRedService) do (
    sc query %%s >nul 2>&1
    if not errorlevel 1 (
        echo   [SVC] Deleting service: %%s
        sc stop %%s >nul 2>&1
        sc delete %%s >nul 2>&1
        set /a SVC_COUNT+=1
    )
)

if %SVC_COUNT% equ 0 (
    echo   [OK] No malicious services found
) else (
    echo   [OK] Removed %SVC_COUNT% service(s)
)

echo.
echo ================================================================
echo   STEP 5: Removing scheduled tasks
echo ================================================================
echo.

set "TSK_COUNT=0"

for %%t in (Synaptics SynapticsUpdate cachex XRedUpdate) do (
    schtasks /Query /TN %%t >nul 2>&1
    if not errorlevel 1 (
        echo   [TSK] Deleting task: %%t
        schtasks /Delete /TN %%t /F >nul 2>&1
        set /a TSK_COUNT+=1
    )
)

if %TSK_COUNT% equ 0 (
    echo   [OK] No malicious tasks found
) else (
    echo   [OK] Removed %TSK_COUNT% task(s)
)

echo.
echo ================================================================
echo   STEP 6: Cleaning USB drive infections
echo ================================================================
echo.

set "USB_COUNT=0"

for %%d in (D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist %%d:\ (
        if exist %%d:\autorun.inf (
            echo   [USB] Cleaning autorun.inf on %%d:\
            attrib -h -s -r %%d:\autorun.inf >nul 2>&1
            del /F /Q %%d:\autorun.inf >nul 2>&1
            set /a USB_COUNT+=1
        )
        if exist %%d:\Synaptics.exe (
            echo   [USB] Cleaning Synaptics.exe on %%d:\
            attrib -h -s -r %%d:\Synaptics.exe >nul 2>&1
            del /F /Q %%d:\Synaptics.exe >nul 2>&1
            set /a USB_COUNT+=1
        )
        if exist %%d:\Synaptics.dll (
            echo   [USB] Cleaning Synaptics.dll on %%d:\
            attrib -h -s -r %%d:\Synaptics.dll >nul 2>&1
            del /F /Q %%d:\Synaptics.dll >nul 2>&1
            set /a USB_COUNT+=1
        )
    )
)

if %USB_COUNT% equ 0 (
    echo   [OK] No USB infections found
) else (
    echo   [OK] Cleaned %USB_COUNT% USB file(s)
)

echo.
echo ================================================================
echo   STEP 7: Adding firewall rules to block C2
echo ================================================================
echo.

netsh advfirewall firewall add rule name="Block_XRed_C2_1199" dir=out action=block remoteport=1199 protocol=tcp >nul 2>&1
echo   [FW] Blocked outbound TCP port 1199 (C2)

netsh advfirewall firewall add rule name="Block_XRed_C2_8080" dir=out action=block remoteport=8080 protocol=tcp >nul 2>&1
echo   [FW] Blocked outbound TCP port 8080 (alt C2)

echo.
echo ================================================================
echo   STEP 8: Disabling AutoRun (anti-worm)
echo ================================================================
echo.

reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoDriveTypeAutoRun /t REG_DWORD /d 0xFF /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoDriveTypeAutoRun /t REG_DWORD /d 0xFF /f >nul 2>&1
echo   [OK] AutoRun disabled for all drives

echo.
echo ================================================================
echo   STEP 9: Verifying cleanup
echo ================================================================
echo.

set "FOUND=0"

:: Check if any malicious processes still running
for %%p in (Synaptics.exe Synaptics.dll Synaptics2X xred.exe cachex.exe) do (
    tasklist /FI "IMAGENAME eq %%p" 2>nul | find /I "%%p" >nul
    if not errorlevel 1 (
        echo   [WARN] Process still running: %%p
        set /a FOUND+=1
    )
)

:: Check if any malicious files still exist
for %%f in (
    "C:\Windows\Synaptics.exe"
    "C:\Windows\Synaptics.dll"
    "C:\Windows\Synaptics2X"
    "C:\Windows\System32\Synaptics.exe"
    "C:\Windows\System32\cachex.ini"
) do (
    if exist %%f (
        echo   [WARN] File still exists: %%f
        set /a FOUND+=1
    )
)

:: Check if any malicious services still exist
for %%s in (Synaptics SynapticsService cachex XRedService) do (
    sc query %%s >nul 2>&1
    if not errorlevel 1 (
        echo   [WARN] Service still exists: %%s
        set /a FOUND+=1
    )
)

if %FOUND% equ 0 (
    echo   [OK] System is clean! No traces found.
) else (
    echo   [!] %FOUND% item(s) may need manual removal
)

echo.
echo ================================================================
echo                    CLEANUP COMPLETE
echo ================================================================
echo.
echo   Summary:
echo   - Processes killed:    %KILL_COUNT%
echo   - Files deleted:       %DEL_COUNT%
echo   - Registry cleaned:    %REG_COUNT%
echo   - Services removed:    %SVC_COUNT%
echo   - Tasks removed:       %TSK_COUNT%
echo   - USB files cleaned:   %USB_COUNT%
echo.
echo   Additional actions:
echo   - Firewall rules added (block C2 ports 1199, 8080)
echo   - AutoRun disabled
echo.
echo ================================================================
echo   Recommendations:
echo   1. Run Windows Defender full scan
echo   2. Change Gmail and other important passwords
echo   3. Check browser saved passwords
echo   4. Monitor email for suspicious activity
echo ================================================================
echo.
pause
