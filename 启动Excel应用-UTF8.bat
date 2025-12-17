@echo off
chcp 65001 >nul 2>&1
cls

echo ===================================
echo   Excel Web App Launcher
echo ===================================
echo.

REM Check Python installation
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python not found
    echo Please install Python 3.8+ from: https://www.python.org/downloads/
    echo.
    pause
    exit /b 1
)

echo [OK] Python found

REM Get current directory
set "CURRENT_DIR=%~dp0"

REM Check virtual environment
if "%VIRTUAL_ENV%"=="" (
    echo [INFO] Creating virtual environment...
    python -m venv "%CURRENT_DIR%venv"

    REM Activate virtual environment
    call "%CURRENT_DIR%venv\Scripts\activate.bat"

    echo [OK] Virtual environment created and activated

    REM Install dependencies
    echo [INFO] Installing dependencies...

    REM Upgrade pip
    echo   [1/4] Upgrading pip...
    pip install --upgrade pip setuptools wheel --quiet --disable-pip-version-check

    REM Try to install pywebview
    echo   [2/4] Installing pywebview...
    pip install pywebview --quiet --disable-pip-version-check

    REM Check if successful
    if %errorlevel% neq 0 (
        echo   [WARNING] pywebview installation failed, trying alternative...
        echo   [3/4] Upgrading pip to latest...
        pip install --upgrade pip --quiet --disable-pip-version-check

        echo   [4/4] Trying precompiled version...
        pip install --only-binary=all pywebview --quiet --disable-pip-version-check

        REM Final check
        python -c "import webview" >nul 2>&1
        if %errorlevel% neq 0 (
            echo.
            echo [ERROR] pywebview installation failed!
            echo.
            echo Solutions:
            echo 1. Install Microsoft C++ Build Tools
            echo 2. Install Visual Studio Community (free)
            echo 3. Use conda: conda install -c conda-forge pywebview -y
            echo 4. Try manual installation:
            echo    pip install --upgrade pip
            echo    pip install pywebview
            echo.
            pause
            exit /b 1
        )
    )

    echo [OK] Dependencies installed
) else (
    echo [OK] Already in virtual environment
)

echo.
echo Starting Excel Web App...
echo.

REM Launch application
cd /d "%CURRENT_DIR%"
python app.py

echo.
echo Application exited
pause
