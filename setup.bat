@echo off
REM Setup script for Windows (Command Prompt)

echo ============================================================
echo EMR Setup Script (Windows)
echo ============================================================
echo.

REM Try to find Python (check multiple commands)
set PYTHON_CMD=
py --version >nul 2>&1
if not errorlevel 1 (
    set PYTHON_CMD=py
    goto :found_python
)

python --version >nul 2>&1
if not errorlevel 1 (
    set PYTHON_CMD=python
    goto :found_python
)

python3 --version >nul 2>&1
if not errorlevel 1 (
    set PYTHON_CMD=python3
    goto :found_python
)

REM No Python found - try to install it
echo Python is not installed or not in PATH.
echo.

REM Check if winget is available
winget --version >nul 2>&1
if not errorlevel 1 (
    echo Windows Package Manager (winget) detected.
    echo This will install Python 3.12 from the Microsoft Store.
    echo.
    set /p INSTALL_PYTHON="Install Python now? (Y/N): "
    
    if /i "%INSTALL_PYTHON%"=="Y" (
        echo.
        echo Installing Python via winget...
        echo This may take a few minutes. Please wait...
        echo.
        
        winget install Python.Python.3.12 --silent --accept-package-agreements --accept-source-agreements
        
        if not errorlevel 1 (
            echo.
            echo [OK] Python installed successfully!
            echo.
            echo Please close and reopen this window, then run setup.bat again.
            echo Alternatively, restart your computer for PATH changes to take effect.
            pause
            exit /b 0
        ) else (
            echo.
            echo Failed to install Python via winget.
            echo Please install Python manually from: https://www.python.org/downloads/
            echo Make sure to check 'Add Python to PATH' during installation.
            pause
            exit /b 1
        )
    ) else (
        echo.
        echo Installation cancelled.
        echo Please install Python manually from: https://www.python.org/downloads/
        echo Make sure to check 'Add Python to PATH' during installation.
        pause
        exit /b 1
    )
) else (
    echo Windows Package Manager (winget) is not available.
    echo.
    echo Please install Python manually:
    echo   1. Download from: https://www.python.org/downloads/
    echo   2. Run the installer
    echo   3. Make sure to check 'Add Python to PATH' during installation
    echo   4. Restart Command Prompt and run this script again
    pause
    exit /b 1
)

:found_python
echo [OK] Python detected:
%PYTHON_CMD% --version
echo Using command: %PYTHON_CMD%
echo.

REM Run the Python setup script
%PYTHON_CMD% setup.py
if errorlevel 1 (
    echo.
    echo Error: Setup script failed. Please check the error messages above.
    pause
    exit /b 1
)

REM Automatically activate the virtual environment
echo.
if exist "venv\Scripts\activate.bat" (
    echo Activating virtual environment...
    call venv\Scripts\activate.bat
    echo.
    echo [OK] Setup complete and virtual environment activated!
    echo You can now use Python. Type 'deactivate' to exit the virtual environment.
) else (
    echo Warning: Virtual environment not found. Setup may have failed.
    echo To activate manually, run: venv\Scripts\activate.bat
)

pause

