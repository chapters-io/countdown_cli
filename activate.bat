@echo off
REM Activates the project virtual environment on CPython 3.13 or newer.
REM Creates .venv on first run, rebuilding it if its base interpreter is gone.
REM
REM Usage: from an existing cmd prompt, run
REM     call activate.bat
REM Also use "call" when invoking this from another .bat file. Without it cmd
REM transfers control into this script permanently and the caller's remaining
REM lines are silently skipped (verified: "line 2 after" never printed).
REM From a plain prompt the bare "activate.bat" is fine.
REM Double-clicking this file does nothing useful: the window closes and the
REM activated PATH/VIRTUAL_ENV die with it.
REM
REM No setlocal here on purpose: PATH/VIRTUAL_ENV must survive into the caller.

set "VENV_DIR=%~dp0.venv"

if exist "%VENV_DIR%\Scripts\python.exe" (
    "%VENV_DIR%\Scripts\python.exe" -c "import sys; sys.exit(0 if sys.version_info >= (3,13) else 1)" >nul 2>&1
    if errorlevel 1 (
        echo Existing virtual environment is stale ^(its base interpreter is gone^).
        echo Rebuilding it...
        rmdir /s /q "%VENV_DIR%"
    )
)

if not exist "%VENV_DIR%\Scripts\python.exe" (
    echo Creating virtual environment with the newest installed Python...
    for %%V in (3.15 3.14 3.13) do (
        if not exist "%VENV_DIR%\Scripts\python.exe" (
            py -%%V -m venv "%VENV_DIR%" >nul 2>&1
        )
    )
    if not exist "%VENV_DIR%\Scripts\python.exe" (
        py -3 -m venv "%VENV_DIR%" >nul 2>&1
    )
    if not exist "%VENV_DIR%\Scripts\python.exe" (
        echo.
        echo ERROR: could not create the virtual environment.
        echo Install the latest Python and run "py -0p" to confirm it is visible.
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

REM Safety net: confirm the environment is new enough before installing anything.
python -c "import sys; sys.exit(0 if sys.version_info >= (3,13) else 1)" >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: activated environment is older than Python 3.13.
    echo Delete the .venv folder and run this script again.
    exit /b 1
)

for /f "delims=" %%v in ('python -c "import sys;print('.'.join(map(str, sys.version_info[:2])))"') do set "PYVER=%%v"
echo Active Python: %PYVER%  ^(env: %VIRTUAL_ENV%^)
echo Now run: restore.bat
exit /b 0
