#!/bin/bash

# 获取脚本所在目录
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo "==================================="
echo "  Excel Web App 启动器"
echo "==================================="
echo ""

# 检查Python3是否安装
if ! command -v python3 &> /dev/null; then
    echo "错误: 未找到 Python3"
    echo "请先安装 Python3: https://www.python.org/downloads/"
    echo ""
    read -p "按任意键退出..."
    exit 1
fi

echo "✓ 找到 Python3"

# 检查是否有预编译的应用程序
echo ""
echo "检测到预编译应用程序："
if [ -d "$DIR/Gomoku.xlsx-AppleSilicon.app" ]; then
    echo "  ✓ Gomoku.xlsx-AppleSilicon.app (Apple Silicon Mac)"
fi
if [ -d "$DIR/Gomoku.xlsx-Intel.app" ]; then
    echo "  ✓ Gomoku.xlsx-Intel.app (Intel Mac)"
fi

# 获取系统架构
ARCH=$(uname -m)
echo ""
echo "您的系统架构: $ARCH"

# 询问用户选择启动方式
echo ""
echo "请选择启动方式："
echo "  1) 使用预编译应用程序（推荐，避免编译问题）"
echo "  2) 使用 Python 启动（需要安装 webview）"

read -p "请输入选择 (1 或 2): " CHOICE

if [ "$CHOICE" = "1" ]; then
    # 选择预编译应用程序
    if [ "$ARCH" = "arm64" ] && [ -d "$DIR/Gomoku.xlsx-AppleSilicon.app" ]; then
        echo ""
        echo "正在启动 Gomoku.xlsx-AppleSilicon.app..."
        open "$DIR/Gomoku.xlsx-AppleSilicon.app"
        echo ""
        echo "应用程序已启动！"
        read -p "按任意键退出..."
        exit 0
    elif [ "$ARCH" = "x86_64" ] && [ -d "$DIR/Gomoku.xlsx-Intel.app" ]; then
        echo ""
        echo "正在启动 Gomoku.xlsx-Intel.app..."
        open "$DIR/Gomoku.xlsx-Intel.app"
        echo ""
        echo "应用程序已启动！"
        read -p "按任意键退出..."
        exit 0
    else
        echo ""
        echo "⚠ 未找到匹配的预编译应用程序！"
        echo ""
        if [ "$ARCH" = "arm64" ]; then
            echo "检测到 Apple Silicon Mac，但只有 Intel 版本可用。"
            echo "您可以："
            echo "  1. 尝试使用 Rosetta 2 运行 Intel 版本"
            echo "  2. 或选择选项 2 使用 Python 启动"
            echo ""
            read -p "按任意键继续..."
        else
            echo "检测到 Intel Mac，但只有 Apple Silicon 版本可用。"
            echo "请选择选项 2 使用 Python 启动。"
            echo ""
            read -p "按任意键继续..."
        fi
    fi
fi

echo ""
echo "继续使用 Python 启动..."

# 检查是否在虚拟环境中
if [[ "$VIRTUAL_ENV" == "" ]]; then
    echo "ℹ 创建虚拟环境..."
    python3 -m venv "$DIR/venv"

    # 激活虚拟环境
    source "$DIR/venv/bin/activate"

    echo "✓ 虚拟环境已创建并激活"

    # 安装依赖
    echo "ℹ 安装依赖包..."

    # 升级pip和setuptools
    echo "  → 升级 pip..."
    pip install --upgrade pip setuptools wheel --quiet

    # 尝试安装webview
    echo "  → 安装 webview..."
    pip install webview --quiet

    # 如果失败，尝试预编译版本
    if [ $? -ne 0 ]; then
        echo "  ⚠ webview安装失败，尝试替代方案..."
        echo "  → 升级 pip 到最新版..."
        pip install --upgrade pip --quiet

        echo "  → 尝试安装预编译版本..."
        pip install --only-binary=all webview --quiet

        # 如果还是失败，使用conda
        if [ $? -ne 0 ] && command -v conda &> /dev/null; then
            echo "  ⚠ 尝试使用 conda 安装..."
            conda install -c conda-forge pywebview -y --quiet
        fi

        # 最后检查webview是否安装成功
        if ! python3 -c "import webview" 2>/dev/null; then
            echo ""
            echo "✗ webview 安装失败！"
            echo ""
            echo "请尝试以下解决方案："
            echo "1. 安装 Xcode Command Line Tools:"
            echo "   xcode-select --install"
            echo ""
            echo "2. 或者使用 Homebrew 安装 Python:"
            echo "   brew install python"
            echo ""
            echo "3. 或者手动安装 webview:"
            echo "   pip install --upgrade pip"
            echo "   pip install webview"
            echo ""
            echo "详细说明请查看: 使用说明.txt -> 常见问题"
            echo ""
            read -p "按任意键退出..."
            exit 1
        fi
    fi

    echo "✓ 依赖安装完成"
else
    echo "✓ 已在虚拟环境中"
fi

echo ""
echo "正在启动 Excel Web App..."
echo ""

# 启动应用
cd "$DIR"
python3 app.py

echo ""
echo "应用已退出"
read -p "按任意键退出..."
