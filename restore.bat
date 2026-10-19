@echo off
REM Restores countdown-cli's dependencies.
REM
REM Installs into the active Python environment when that environment is
REM CPython 3.13. Otherwise falls back to .\.venv, creating it if needed.
REM Works from any directory and from PowerShell, because it never relies on
REM activation having happened first.

setlocal
cd /d "%~dp0"

set "PY="
python -c "import sys; sys.exit(0 if sys.version_info[:2] == (3,13) else 1)" >nul 2>&1
if not errorlevel 1 set "PY=python"

if not defined PY (
    if exist ".venv\Scripts\python.exe" (
        set "PY=.venv\Scripts\python.exe"
    ) else (
        echo No CPython 3.13 active. Creating .venv...
        py -3.13 -m venv .venv
        if errorlevel 1 (
            echo.
            echo ERROR: could not create .venv.
            echo Run "py -0p" to confirm Python 3.13 is installed.
            exit /b 1
        )
        set "PY=.venv\Scripts\python.exe"
    )
)

echo Using interpreter: %PY%
%PY% -m pip install --upgrade pip
if errorlevel 1 goto :fail

%PY% -m pip install -e .
if errorlevel 1 goto :fail

REM Verified for real, with stderr visible, so a genuine failure is readable.
%PY% -c "import countdown, tqdm, pygame"
if errorlevel 1 goto :fail

echo.
echo Done. Run: countdown-timer ^<minutes^> ^<info^>
exit /b 0

:fail
echo.
echo Restore failed. Scroll up for the actual error.
exit /b 1