@echo off
setlocal
title Larp - Apply NVIDIA Shader Heap (2048 MiB)
set "LARP_ROOT=%~dp0"
set "LARP_EXE=%LARP_ROOT%bin\larp.exe"

if not exist "%LARP_EXE%" (
    echo ERROR: Cannot find "%LARP_EXE%".
    echo Copy this file into the Larp runtime folder next to the bin folder.
    echo.
    pause
    exit /b 2
)

rem Re-launch this batch file with UAC when it was not started as Administrator.
fltmc >nul 2>&1
if errorlevel 1 (
    if /i "%~1"=="--elevated" (
        echo ERROR: Windows did not grant Administrator permissions.
        exit /b 1
    )
    set "LARP_BATCH=%~f0"
    powershell.exe -NoProfile -Command "$ErrorActionPreference = 'Stop'; try { $child = Start-Process -FilePath $env:LARP_BATCH -ArgumentList '--elevated' -WorkingDirectory $env:LARP_ROOT -Verb RunAs -Wait -PassThru -ErrorAction Stop; exit $child.ExitCode } catch { if ($_.Exception.HResult -eq -2147023673) { Write-Output 'Administrator permission was not granted.'; exit 1223 }; Write-Error $_; exit 1 }"
    if errorlevel 1 (
        echo.
        echo ERROR: The elevated setup did not complete. Check the message above.
        pause
        exit /b 1
    )
    exit /b 0
)

echo ====================================================================
echo  Set NVIDIA Driver Shader Heap for larp.exe
echo ====================================================================
echo.
echo Applying 2048 MiB to "%LARP_EXE%"...
"%LARP_EXE%" nv-profile --mb 2048
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" (
    echo.
    echo ERROR: nv-profile failed with exit code %RESULT%.
    pause
    exit /b %RESULT%
)

echo.
echo Verifying the saved NVIDIA profile:
set "VERIFIED="
for /f "delims=" %%L in ('""%LARP_EXE%" nv-profile 2^>^&1"') do (
    echo(%%L
    echo(%%L | findstr /c:"2048 MiB" >nul && set "VERIFIED=1"
)
if not defined VERIFIED (
    echo.
    echo ERROR: The profile query did not report 2048 MiB.
    echo Check that this PC has an NVIDIA GPU and run the helper again.
    pause
    exit /b 3
)

echo.
echo SUCCESS: The NVIDIA shader heap is set to 2048 MiB.
echo Restart Larp for the new driver profile to take effect.
echo.
pause
exit /b 0
