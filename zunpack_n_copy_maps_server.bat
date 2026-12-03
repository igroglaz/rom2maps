@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || goto error

set "ZIP=%~dp0_rom2maps.zip"
set "SEVENZIP=C:\Program Files\7-Zip\7z.exe"
set "ROOT=C:\Allods2"
set "MAPS=1_a2 2_kids 3_nival 4_med 5_hard 6_horror 7_t1 8_t2 9_t3 10_t4"

if not exist "%SEVENZIP%" (
    echo ERROR: 7-Zip not found: "%SEVENZIP%"
    goto error
)
if not exist "%ZIP%" (
    echo ERROR: Archive not found: "%ZIP%"
    goto error
)

:make_temp
set "EXTRACT=%~dp0new_maps_%RANDOM%_%RANDOM%"
if exist "%EXTRACT%" goto make_temp
mkdir "%EXTRACT%" || goto error

"%SEVENZIP%" x -y -o"%EXTRACT%" "%ZIP%"
if errorlevel 1 goto error

REM Check all source and destination directories before copying
for %%M in (%MAPS%) do (
    for /f "tokens=1 delims=_" %%N in ("%%M") do (
        if not exist "%EXTRACT%\%%M\" (
            echo ERROR: Missing archive directory: %%M
            goto error
        )
        dir /b /s /a:-d "%EXTRACT%\%%M\*" >nul 2>&1
        if errorlevel 1 (
            echo ERROR: No files found in archive directory: %%M
            goto error
        )
        if not exist "%ROOT%\Server%%N\maps\" (
            echo ERROR: Missing destination: "%ROOT%\Server%%N\maps"
            goto error
        )
    )
)

REM Copy maps to their corresponding servers
for %%M in (%MAPS%) do (
    for /f "tokens=1 delims=_" %%N in ("%%M") do (
        echo Updating Server%%N...
        xcopy /s /y /i "%EXTRACT%\%%M\*" "%ROOT%\Server%%N\maps\"
        if errorlevel 1 (
            echo ERROR: Failed to copy maps to Server%%N.
            goto error
        )
    )
)

REM Delete temporary files and archive only after successful copying
rd /s /q "%EXTRACT%"
if exist "%EXTRACT%" goto error
del /q /f "%ZIP%"
if exist "%ZIP%" goto error

echo done!
exit /b 0

:error
echo.
echo ERROR: Update or cleanup failed.
echo The archive was not deleted by the error handler.
if defined EXTRACT if exist "%EXTRACT%" echo Remaining extracted files: "%EXTRACT%"
echo Some servers may already have been updated.
pause
exit /b 1
