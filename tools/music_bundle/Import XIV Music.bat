@echo off
cd /d "%~dp0"
if not exist "files\python\python.exe" (
    echo Extract the whole zip first, then run Import XIV Music.bat from the extracted folder.
    pause
    exit /b 1
)
"files\python\python.exe" "files\music_import.py" %*
echo.
pause
