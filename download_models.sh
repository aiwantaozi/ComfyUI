#!/bin/bash
# WanVideo Workflow 模型下载脚本
# 自动下载所需的模型文件

set -e

echo "=========================================="
echo "WanVideo Workflow 模型下载脚本"
echo "=========================================="
echo ""
echo "警告: 此脚本将下载约 60-100 GB 的模型文件"
echo "请确保有足够的磁盘空间和网络带宽"
echo ""
read -p "是否继续? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "已取消"
    exit 1
fi

# 检查是否在 ComfyUI 目录
if [ ! -f "main.py" ]; then
    echo "错误: 请在 ComfyUI 根目录下运行此脚本"
    exit 1
fi

# 检查是否安装了 huggingface-cli
if ! command -v huggingface-cli &> /dev/null; then
    echo "安装 huggingface-cli..."
    pip install -U "huggingface_hub[cli]"
fi

# 创建必要的目录
echo ""
echo "[1/8] 创建模型目录..."
mkdir -p models/clip_vision
mkdir -p models/WanVideo/Wan22Animate
mkdir -p models/WanVideo/SteadyDancer
mkdir -p models/WanVideo/SCAIL
mkdir -p models/WanVideo/loras
mkdir -p models/WanVideo/controlnet
mkdir -p models/WanVideo/vae
mkdir -p models/onnx
mkdir -p models/t5
mkdir -p models/nlf

echo "✓ 目录创建完成"

# 下载 CLIP Vision 模型
echo ""
echo "[2/8] 下载 CLIP Vision 模型..."
if [ ! -f "models/clip_vision/clip_vision_h.safetensors" ]; then
    huggingface-cli download h94/IP-Adapter \
        --include "models/image_encoder/model.safetensors" \
        --local-dir models/clip_vision_temp
    mv models/clip_vision_temp/models/image_encoder/model.safetensors \
        models/clip_vision/clip_vision_h.safetensors
    rm -rf models/clip_vision_temp
    echo "✓ CLIP Vision 下载完成"
else
    echo "✓ CLIP Vision 已存在，跳过"
fi

# 下载 WanVideo 主仓库（包含 VAE、主模型、LoRA 等）
echo ""
echo "[3/8] 下载 WanVideo 模型仓库..."
echo "这可能需要很长时间（60+ GB）..."

# 选择性下载
echo ""
echo "请选择要下载的模型："
echo "1) 全部下载（推荐，约 60 GB）"
echo "2) 仅下载 Wan2.2-Animate（约 20 GB）"
echo "3) 仅下载 SteadyDancer（约 20 GB）"
echo "4) 仅下载 SCAIL（约 20 GB）"
echo "5) 跳过主模型下载"
read -p "请选择 (1-5): " choice

case $choice in
    1)
        echo "下载全部 WanVideo 模型..."
        huggingface-cli download Kijai/WanVideo_comfy \
            --local-dir models/WanVideo/ \
            --local-dir-use-symlinks False
        ;;
    2)
        echo "下载 Wan2.2-Animate..."
        huggingface-cli download Kijai/WanVideo_comfy \
            --include "Wan22Animate/*" "vae/*" "text_encoders/*" \
            --local-dir models/WanVideo/ \
            --local-dir-use-symlinks False
        ;;
    3)
        echo "下载 SteadyDancer..."
        huggingface-cli download Kijai/WanVideo_comfy \
            --include "SteadyDancer/*" "vae/*" "text_encoders/*" \
            --local-dir models/WanVideo/ \
            --local-dir-use-symlinks False
        ;;
    4)
        echo "下载 SCAIL..."
        huggingface-cli download Kijai/WanVideo_comfy \
            --include "SCAIL/*" "vae/*" "text_encoders/*" \
            --local-dir models/WanVideo/ \
            --local-dir-use-symlinks False
        ;;
    5)
        echo "跳过主模型下载"
        ;;
    *)
        echo "无效选择，跳过"
        ;;
esac

# 下载 T5 文本编码器（如果还没有）
echo ""
echo "[4/8] 检查 T5 文本编码器..."
if [ ! -f "models/WanVideo/text_encoders/umt5-xxl-enc-bf16.safetensors" ] && \
   [ ! -f "models/t5/umt5-xxl-enc-bf16.safetensors" ]; then
    echo "下载 T5 编码器..."
    huggingface-cli download Kijai/WanVideo_comfy \
        --include "text_encoders/*" \
        --local-dir models/WanVideo/ \
        --local-dir-use-symlinks False
    # 创建软链接到 t5 目录
    ln -sf ../WanVideo/text_encoders/umt5-xxl-enc-bf16.safetensors \
        models/t5/umt5-xxl-enc-bf16.safetensors 2>/dev/null || true
    echo "✓ T5 编码器下载完成"
else
    echo "✓ T5 编码器已存在"
fi

# 下载 VAE
echo ""
echo "[5/8] 检查 VAE 模型..."
if [ ! -f "models/WanVideo/vae/Wan2_1_VAE_bf16.safetensors" ]; then
    echo "下载 VAE..."
    huggingface-cli download Kijai/WanVideo_comfy \
        --include "vae/*" \
        --local-dir models/WanVideo/ \
        --local-dir-use-symlinks False
    echo "✓ VAE 下载完成"
else
    echo "✓ VAE 已存在"
fi

# 下载姿态检测模型
echo ""
echo "[6/8] 下载姿态检测模型..."
if [ ! -f "models/onnx/vitpose_h_wholebody_model.onnx" ]; then
    echo "下载 ViTPose 模型..."
    huggingface-cli download yzd-v/DWPose \
        --include "dw-ll_ucoco_384.onnx" \
        --local-dir models/onnx_temp
    mv models/onnx_temp/dw-ll_ucoco_384.onnx \
        models/onnx/vitpose_h_wholebody_model.onnx
    rm -rf models/onnx_temp
    echo "✓ ViTPose 下载完成"
else
    echo "✓ ViTPose 已存在"
fi

if [ ! -f "models/onnx/yolov10m.onnx" ]; then
    echo "警告: yolov10m.onnx 需要手动下载"
    echo "请访问: https://github.com/THU-MIG/yolov10/releases"
fi

# 下载 NLF 模型
echo ""
echo "[7/8] 下载 NLF 模型..."
if [ ! -f "models/nlf/nlf_l_multi_0.3.2.torchscript" ]; then
    echo "下载 NLF 模型..."
    huggingface-cli download kijai/ComfyUI-SCAIL-Pose_pruned \
        --include "nlf_l_multi_0.3.2.torchscript" \
        --local-dir models/nlf/
    echo "✓ NLF 下载完成"
else
    echo "✓ NLF 已存在"
fi

# 下载 ControlNet
echo ""
echo "[8/8] 检查 ControlNet 模型..."
if [ ! -f "models/WanVideo/controlnet/Wan21_Uni3C_controlnet_fp16.safetensors" ]; then
    echo "下载 ControlNet..."
    huggingface-cli download Kijai/WanVideo_comfy \
        --include "controlnet/*" \
        --local-dir models/WanVideo/ \
        --local-dir-use-symlinks False
    echo "✓ ControlNet 下载完成"
else
    echo "✓ ControlNet 已存在"
fi

# 创建软链接（兼容不同的模型路径配置）
echo ""
echo "创建软链接..."
cd models

# VAE 软链接
[ ! -d "vae" ] && mkdir -p vae
ln -sf ../WanVideo/vae/Wan2_1_VAE_bf16.safetensors \
    vae/Wan2_1_VAE_bf16.safetensors 2>/dev/null || true

# LoRA 软链接
[ ! -d "loras" ] && mkdir -p loras
if [ -d "WanVideo/loras" ]; then
    for lora in WanVideo/loras/*.safetensors; do
        [ -f "$lora" ] && ln -sf ../$lora loras/$(basename $lora) 2>/dev/null || true
    done
fi

# ControlNet 软链接
[ ! -d "controlnet" ] && mkdir -p controlnet
if [ -d "WanVideo/controlnet" ]; then
    for cn in WanVideo/controlnet/*.safetensors; do
        [ -f "$cn" ] && ln -sf ../$cn controlnet/$(basename $cn) 2>/dev/null || true
    done
fi

cd ..

echo ""
echo "=========================================="
echo "✓ 模型下载完成！"
echo "=========================================="
echo ""
echo "已下载的模型："
echo "- CLIP Vision: models/clip_vision/"
echo "- WanVideo: models/WanVideo/"
echo "- 姿态检测: models/onnx/"
echo "- NLF: models/nlf/"
echo ""
echo "请重启 ComfyUI 并加载工作流"
echo "=========================================="
