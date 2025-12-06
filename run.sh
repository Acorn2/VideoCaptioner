#!/bin/bash
# VideoCaptioner Launcher for macOS/Linux

# Check Python installation - 优先使用 Python 3.11
# 优先查找 python3.11，如果不存在则使用 python3
if command -v python3.11 &> /dev/null; then
    PYTHON_CMD="python3.11"
    PIP_CMD="pip3.11"
elif command -v python3 &> /dev/null; then
    PYTHON_CMD="python3"
    PIP_CMD="pip3"
    # 检查 Python 版本
    PYTHON_VERSION=$($PYTHON_CMD --version 2>&1 | awk '{print $2}' | cut -d. -f1,2)
    if [ "$PYTHON_VERSION" != "3.11" ]; then
        echo "警告: 检测到 Python 版本为 $PYTHON_VERSION，建议使用 Python 3.11"
        echo "如果遇到兼容性问题，请安装 Python 3.11:"
        echo "  macOS: brew install python@3.11"
        echo ""
        read -p "是否继续使用 Python $PYTHON_VERSION? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "已取消。请先安装 Python 3.11 或手动指定 Python 版本。"
            exit 1
        fi
    fi
elif command -v python &> /dev/null; then
    PYTHON_CMD="python"
    PIP_CMD="pip"
else
    echo "Error: Python not found. Please install Python 3.11"
    echo "macOS: brew install python@3.11"
    echo "Linux: sudo apt install python3.11 python3.11-venv python3.11-pip"
    exit 1
fi

# Check if main.py exists
if [ ! -f "main.py" ]; then
    echo "Error: main.py not found. Please run from project root."
    exit 1
fi

# 优先使用 .venv，如果不存在则创建
# 如果存在 venv 但不存在 .venv，提示用户
VENV_DIR=".venv"
CREATE_VENV_PYTHON="$PYTHON_CMD"  # 保存用于创建虚拟环境的 Python 命令

if [ -d "venv" ] && [ ! -d ".venv" ]; then
    echo "检测到旧的 venv 目录（可能使用错误的 Python 版本）"
    echo "建议删除 venv 目录并使用 .venv:"
    echo "  rm -rf venv"
    echo ""
    read -p "是否删除旧的 venv 目录并创建新的 .venv? (Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        rm -rf venv
        echo "已删除旧的 venv 目录"
    fi
fi

# Create virtual environment if not exists
if [ ! -d "$VENV_DIR" ]; then
    echo "正在使用 $CREATE_VENV_PYTHON 创建虚拟环境 (.venv)..."
    $CREATE_VENV_PYTHON -m venv "$VENV_DIR"
    if [ $? -ne 0 ]; then
        echo "错误: 创建虚拟环境失败"
        exit 1
    fi
fi

# Activate virtual environment
source "$VENV_DIR/bin/activate"

# 激活虚拟环境后，使用虚拟环境中的 Python 和 pip
# 这样可以确保使用正确的 Python 版本
PYTHON_CMD="python"
PIP_CMD="pip"

# 验证虚拟环境中的 Python 版本
VENV_PYTHON_VERSION=$(python --version 2>&1 | awk '{print $2}' | cut -d. -f1,2)
echo "虚拟环境 Python 版本: $VENV_PYTHON_VERSION"

# Check and install dependencies
if ! python -c "import PyQt5" 2>/dev/null; then
    echo "正在安装依赖..."
    pip install -r requirements.txt
fi

# macOS specific checks
if [[ "$OSTYPE" == "darwin"* ]]; then
    if ! command -v ffmpeg &> /dev/null; then
        echo "Warning: ffmpeg not found. Install with: brew install ffmpeg"
    fi
    if ! command -v aria2c &> /dev/null; then
        echo "Warning: aria2 not found. Install with: brew install aria2"
    fi
fi

# Run the application
echo "正在启动 VideoCaptioner..."
python main.py