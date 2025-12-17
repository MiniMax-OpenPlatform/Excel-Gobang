@echo off
chcp 65001 >nul
cls

echo ===================================
echo   Excel Web App 启动器
echo ===================================
echo.

REM 检查Python是否安装
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误: 未找到 Python
    echo 请先安装 Python: https://www.python.org/downloads/
    echo.
    pause
    exit /b 1
)

echo ✓ 找到 Python

REM 获取当前目录
set "CURRENT_DIR=%~dp0"

REM 检查是否有预编译的应用程序
echo.
echo 检测到预编译应用程序：
if exist "%CURRENT_DIR%Gomoku.xlsx-Windows.exe" (
    echo   ✓ Gomoku.xlsx-Windows.exe (Windows)
)

REM 询问用户选择启动方式
echo.
echo 请选择启动方式：
echo   1^) 使用预编译应用程序（推荐，避免编译问题）
echo   2^) 使用 Python 启动（需要安装 webview）
echo.

set /p CHOICE="请输入选择 (1 或 2): "

if "%CHOICE%"=="1" (
    REM 选择预编译应用程序
    if exist "%CURRENT_DIR%Gomoku.xlsx-Windows.exe" (
        echo.
        echo 正在启动 Gomoku.xlsx-Windows.exe...
        start "" "%CURRENT_DIR%Gomoku.xlsx-Windows.exe"
        echo.
        echo 应用程序已启动！
        echo.
        pause
        exit /b 0
    ) else (
        echo.
        echo ⚠ 未找到 Gomoku.xlsx-Windows.exe！
        echo 请选择选项 2 使用 Python 启动。
        echo.
        pause
    )
)

echo.
echo 继续使用 Python 启动...

REM 检查是否在虚拟环境中
if "%VIRTUAL_ENV%"=="" (
    echo ℹ 创建虚拟环境...
    python -m venv "%CURRENT_DIR%venv"

    REM 激活虚拟环境
    call "%CURRENT_DIR%venv\Scripts\activate.bat"

    echo ✓ 虚拟环境已创建并激活

    REM 安装依赖
    echo ℹ 安装依赖包...

    REM 升级pip和setuptools
    echo   → 升级 pip...
    pip install --upgrade pip setuptools wheel --quiet

    REM 尝试安装webview
    echo   → 安装 webview...
    pip install webview --quiet

    REM 检查是否成功
    if %errorlevel% neq 0 (
        echo   ⚠ webview安装失败，尝试替代方案...
        echo   → 升级 pip 到最新版...
        pip install --upgrade pip --quiet

        echo   → 尝试安装预编译版本...
        pip install --only-binary=all webview --quiet

        REM 最后检查webview是否安装成功
        python -c "import webview" >nul 2>&1
        if %errorlevel% neq 0 (
            echo.
            echo ✗ webview 安装失败！
            echo.
            echo 请尝试以下解决方案：
            echo 1. 安装 Microsoft C++ Build Tools
            echo 2. 手动安装 webview:
            echo    pip install --upgrade pip
            echo    pip install webview
            echo.
            echo 详细说明请查看: 使用说明.txt -^> 常见问题
            echo.
            pause
            exit /b 1
        )
    )

    echo ✓ 依赖安装完成
) else (
    echo ✓ 已在虚拟环境中
)

echo.
echo 正在启动 Excel Web App...
echo.

REM 启动应用
cd /d "%CURRENT_DIR%"
python app.py

echo.
echo 应用已退出
pause
