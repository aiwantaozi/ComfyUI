#!/bin/bash
# ComfyUI WanVideo Workflow 环境配置脚本
# 用于修复 "动作迁移合集-图生视频-wan_Animate、SteadyDancer、SCAIL.json" 工作流的缺失节点问题
# 日期: 2026-02-14

set -e  # 遇到错误立即退出

echo "=========================================="
echo "ComfyUI WanVideo Workflow 环境配置"
echo "=========================================="

# 检查是否在 ComfyUI 目录
if [ ! -f "main.py" ]; then
    echo "错误: 请在 ComfyUI 根目录下运行此脚本"
    exit 1
fi

# 1. 安装 Python 依赖包
echo ""
echo "[1/4] 安装 Python 依赖包..."
echo "----------------------------------------"

# 检测 conda 环境
if [ -n "$CONDA_DEFAULT_ENV" ]; then
    echo "检测到 conda 环境: $CONDA_DEFAULT_ENV"
    PIP_CMD="pip"
else
    echo "未检测到 conda 环境，尝试激活 comfy 环境..."
    if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
        source "$HOME/miniconda3/etc/profile.d/conda.sh"
        conda activate comfy
        PIP_CMD="pip"
    else
        echo "警告: 无法找到 conda，使用系统 pip"
        PIP_CMD="pip"
    fi
fi

# 安装核心依赖
echo "安装 onnx 和 onnxruntime..."
$PIP_CMD install onnx onnxruntime-gpu

echo "安装 opencv-contrib-python..."
$PIP_CMD install --upgrade opencv-contrib-python

echo "安装 taichi (用于 SCAIL-Pose)..."
$PIP_CMD install taichi>=1.7.4 pillow

# 2. 克隆缺失的自定义节点包
echo ""
echo "[2/4] 安装自定义节点包..."
echo "----------------------------------------"

cd custom_nodes

# 安装 ComfyUI-WanAnimatePreprocess (提供姿态检测节点)
if [ ! -d "ComfyUI-WanAnimatePreprocess" ]; then
    echo "克隆 ComfyUI-WanAnimatePreprocess..."
    git clone https://github.com/kijai/ComfyUI-WanAnimatePreprocess.git
    cd ComfyUI-WanAnimatePreprocess
    $PIP_CMD install -r requirements.txt
    cd ..
else
    echo "ComfyUI-WanAnimatePreprocess 已存在，跳过"
fi

# 检查其他必需的节点包
echo ""
echo "检查其他必需的节点包..."
REQUIRED_NODES=(
    "ComfyUI-WanVideoWrapper"
    "ComfyUI-SCAIL-Pose"
    "sdpose-ood"
    "comfyui-videohelpersuite"
    "comfyui-kjnodes"
    "comfyui_layerstyle"
    "comfyui-easy-use"
    "comfyui-impact-pack"
    "comfyui_controlnet_aux"
)

MISSING_NODES=()
for node in "${REQUIRED_NODES[@]}"; do
    if [ ! -d "$node" ]; then
        MISSING_NODES+=("$node")
    fi
done

if [ ${#MISSING_NODES[@]} -gt 0 ]; then
    echo "警告: 以下节点包未安装，请通过 ComfyUI-Manager 安装:"
    for node in "${MISSING_NODES[@]}"; do
        echo "  - $node"
    done
fi

cd ..

# 禁用有问题的节点包
echo ""
echo "禁用有问题的节点包..."
if [ -d "ComfyUI-Groudingdino-Sam" ]; then
    mv ComfyUI-Groudingdino-Sam ComfyUI-Groudingdino-Sam.disabled
    echo "已禁用 ComfyUI-Groudingdino-Sam (缺少 clip 依赖)"
fi

cd ..

# 3. 配置 ComfyUI-Manager 安全级别
echo ""
echo "[3/4] 配置 ComfyUI-Manager..."
echo "----------------------------------------"

CONFIG_FILE="user/__manager/config.ini"
if [ -f "$CONFIG_FILE" ]; then
    # 备份原配置
    cp "$CONFIG_FILE" "${CONFIG_FILE}.backup"
    echo "已备份原配置到 ${CONFIG_FILE}.backup"

    # 修改安全级别为 weak (允许安装非默认频道的节点)
    if grep -q "security_level" "$CONFIG_FILE"; then
        sed -i 's/security_level = .*/security_level = weak/' "$CONFIG_FILE"
        echo "已将 security_level 设置为 weak"
    else
        echo "security_level = weak" >> "$CONFIG_FILE"
        echo "已添加 security_level = weak"
    fi
else
    echo "警告: 未找到 ComfyUI-Manager 配置文件"
fi

# 4. 总结
echo ""
echo "[4/4] 安装完成"
echo "=========================================="
echo "✓ 已安装 Python 依赖包:"
echo "  - onnx, onnxruntime-gpu"
echo "  - opencv-contrib-python"
echo "  - taichi"
echo ""
echo "✓ 已安装自定义节点:"
echo "  - ComfyUI-WanAnimatePreprocess (提供姿态检测节点)"
echo ""
echo "✓ 已配置 ComfyUI-Manager 安全级别为 weak"
echo ""
echo "=========================================="
echo "下一步操作:"
echo "1. 重启 ComfyUI"
echo "2. 加载工作流文件"
echo "3. 如果还有缺失节点，请通过 ComfyUI-Manager 安装"
echo "=========================================="
