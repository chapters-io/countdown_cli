@echo off
REM Activates the project virtual environment on CPython 3.13.
REM Creates .venv on first run.
REM
REM Usage: from an existing cmd prompt, run
REM     call activate.bat
REM Also use "call" when invoking this from another .bat file. Without it cmd
REM transfers control into this script permanently and the caller's remaining
REM lines are silently skipped (verified: "line 2 after" never printed).
REM From a plain prompt the bare "activate.bat" is fine.
REM Double-clicking this file does nothing useful: the window closes and the
REM activated PATH/VIRTUAL_ENV die with it.

set "VENV_DIR=%~dp0.venv"

if not exist "%VENV_DIR%\Scripts\python.exe" (
    echo Creating virtual environment on Python 3.13...
    py -3.13 -m venv "%VENV_DIR%"
    if errorlevel 1 (
        echo.
        echo ERROR: could not create the virtual environment.
        echo Run "py -0p" to check that Python 3.13 is installed.
        exit /b 1
    )
    echo Virtual environment created.
    echo.
)

call "%VENV_DIR%\Scripts\activate.bat"
if errorlevel 1 (
    echo.
    echo ERROR: failed to activate %VENV_DIR%
    exit /b 1
)

REM Safety net: confirm we really are on 3.13 before anyone installs anything.
python -c "import sys; sys.exit(0 if sys.version_info[:2] == (3,13) else 1)" >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: activated environment is not Python 3.13.
    echo Delete the .venv folder and run this script again.
    exit /b 1
)

echo Active Python: 3.13  ^(env: %VIRTUAL_ENV%^)
echo Now run: restore.bat
exit /b 0