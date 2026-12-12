@echo off
REM Restores countdown-cli's dependencies.
REM
REM Installs into the active Python environment when that environment is
REM CPython 3.13 or newer. Otherwise falls back to .\.venv, creating it with
REM the newest interpreter the py launcher can find.
REM Works from any directory and from PowerShell, because it never relies on
REM activation having happened first.

setlocal
cd /d "%~dp0"

set "PY="
python -c "import sys; sys.exit(0 if sys.version_info >= (3,13) else 1)" >nul 2>&1
if not errorlevel 1 set "PY=python"

REM A venv whose base interpreter was uninstalled still has a python.exe that
REM fails to start. Detect that instead of installing into a dead environment.
if not defined PY if exist ".venv\Scripts\python.exe" (
    ".venv\Scripts\python.exe" -c "import sys; sys.exit(0 if sys.version_info >= (3,13) else 1)" >nul 2>&1
    if not errorlevel 1 (
        set "PY=.venv\Scripts\python.exe"
    ) else (
        echo Existing .venv is stale ^(its base interpreter is gone^). Rebuilding...
        rmdir /s /q ".venv"
    )
)

if not defined PY (
    for %%V in (3.15 3.14 3.13) do (
        if not defined PY (
            py -%%V -c "import sys" >nul 2>&1
            if not errorlevel 1 (
                echo Creating .venv on Python %%V...
                py -%%V -m venv .venv
                if not errorlevel 1 set "PY=.venv\Scripts\python.exe"
            )
        )
    )
)

if not defined PY (
    echo.
    echo ERROR: no CPython 3.13 or newer found.
    echo Install the latest Python from https://www.python.org/downloads/ and retry.
    echo If it is already installed, run "py -0p" to see what the launcher finds.
    exit /b 1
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
echo Done. Run: countdown-timer ^<minutes^> [info]
exit /b 0

:fail
echo.
echo Restore failed. Scroll up for the actual error.
exit /b 1
