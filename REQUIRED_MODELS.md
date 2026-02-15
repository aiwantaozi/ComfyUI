# WanVideo Workflow 所需模型文件清单

根据工作流验证错误，需要下载以下模型文件：

## 1. CLIP Vision 模型
**目录**: `models/clip_vision/`
- `clip_vision_h.safetensors`
  - 下载链接: https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors
  - 重命名为: `clip_vision_h.safetensors`

## 2. WanVideo VAE 模型
**目录**: `models/vae/` 或 `models/WanVideo/vae/`
- `Wan2_1_VAE_bf16.safetensors`
  - 下载链接: https://huggingface.co/Kijai/WanVideo_comfy/tree/main/vae
  - 或搜索: WanVideo VAE bf16

## 3. WanVideo 主模型
**目录**: `models/WanVideo/` 或 `models/diffusion_models/`

### Wan2.2-Animate (动画模型)
- `Wan22Animate/Wan2_2-Animate-14B_fp8_e4m3fn_scaled_KJ.safetensors`
  - 下载链接: https://huggingface.co/Kijai/WanVideo_comfy/tree/main
  - 需要创建子目录: `models/WanVideo/Wan22Animate/`

### SteadyDancer (舞蹈模型)
- `SteadyDancer/Wan21_SteadyDancer_fp8_e4m3fn_scaled_KJ.safetensors`
  - 下载链接: https://huggingface.co/Kijai/WanVideo_comfy/tree/main
  - 需要创建子目录: `models/WanVideo/SteadyDancer/`

### SCAIL (姿态控制模型)
- `SCAIL/Wan21-14B-SCAIL-preview_fp8_e4m3fn_scaled_KJ.safetensors`
  - 下载链接: https://huggingface.co/Kijai/WanVideo_comfy/tree/main
  - 需要创建子目录: `models/WanVideo/SCAIL/`

## 4. 姿态检测模型 (ONNX)
**目录**: `models/onnx/` 或 `models/vitpose/`
- `vitpose_h_wholebody_model.onnx`
  - 下载链接: https://huggingface.co/yzd-v/DWPose/tree/main
  - 或: https://github.com/ViTAE-Transformer/ViTPose

- `yolov10m.onnx`
  - 下载链接: https://github.com/THU-MIG/yolov10/releases
  - 需要转换为 ONNX 格式

## 5. T5 文本编码器
**目录**: `models/t5/` 或 `models/text_encoders/`
- `umt5-xxl-enc-bf16.safetensors`
  - 下载链接: https://huggingface.co/Kijai/WanVideo_comfy/tree/main/text_encoders
  - 或搜索: UMT5-XXL encoder

## 6. LoRA 模型
**目录**: `models/loras/` 或 `models/WanVideo/loras/`

- `lightx2v_elite_it2v_animate_face.safetensors`
- `FastWan_T2V_14B_480p_lora_rank_128_bf16.safetensors`
- `WanAnimate_relight_lora_fp16.safetensors`
- `FullDynamic_Ultimate_Fusion_Elite.safetensors`
- `Wan2.2-Fun-A14B-InP-Fusion-Elite.safetensors`
- `lightx2v_I2V_14B_480p_cfg_step_distill_rank64_bf16.safetensors`

**下载位置**:
- https://huggingface.co/Kijai/WanVideo_comfy/tree/main/loras
- 或相关 WanVideo LoRA 仓库

## 7. NLF 模型 (Neural Lift Field)
**目录**: `models/nlf/` 或 `models/SCAIL/`
- `nlf_l_multi_0.3.2.torchscript`
  - 下载链接: https://huggingface.co/kijai/ComfyUI-SCAIL-Pose_pruned/tree/main

## 8. Uni3C ControlNet
**目录**: `models/controlnet/` 或 `models/WanVideo/controlnet/`
- `Wan21_Uni3C_controlnet_fp16.safetensors`
  - 下载链接: https://huggingface.co/Kijai/WanVideo_comfy/tree/main/controlnet

---

## 快速下载指南

### 方法 1: 使用 huggingface-cli (推荐)

```bash
# 安装 huggingface-cli
pip install huggingface-hub[cli]

# 下载整个 WanVideo 模型仓库
huggingface-cli download Kijai/WanVideo_comfy --local-dir models/WanVideo/

# 下载 SCAIL-Pose 模型
huggingface-cli download kijai/ComfyUI-SCAIL-Pose_pruned --local-dir models/SCAIL/
```

### 方法 2: 使用 wget/curl

```bash
# 创建必要的目录
mkdir -p models/clip_vision
mkdir -p models/WanVideo/{Wan22Animate,SteadyDancer,SCAIL,loras,controlnet,vae}
mkdir -p models/onnx
mkdir -p models/t5
mkdir -p models/nlf

# 下载 CLIP Vision
wget -O models/clip_vision/clip_vision_h.safetensors \
  https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors
```

### 方法 3: 通过 ComfyUI Manager

1. 启动 ComfyUI
2. 打开 Manager
3. 点击 "Model Manager"
4. 搜索 "WanVideo" 并下载相关模型

---

## 存储空间需求

- **CLIP Vision**: ~2.5 GB
- **WanVideo 主模型** (每个): ~14-28 GB
- **LoRA 模型** (全部): ~5-10 GB
- **T5 编码器**: ~10 GB
- **其他模型**: ~5 GB

**总计**: 约 **60-100 GB**

---

## 验证模型安装

运行以下命令检查模型是否正确安装：

```bash
# 检查 CLIP Vision
ls -lh models/clip_vision/clip_vision_h.safetensors

# 检查 WanVideo 模型
ls -lh models/WanVideo/Wan22Animate/
ls -lh models/WanVideo/SteadyDancer/
ls -lh models/WanVideo/SCAIL/

# 检查 LoRA
ls -lh models/loras/ | grep -i wan

# 检查姿态检测模型
ls -lh models/onnx/
```

---

## 常见问题

### Q: 模型下载太慢怎么办？
**A**:
1. 使用国内镜像站（如 hf-mirror.com）
2. 使用下载工具如 aria2c 多线程下载
3. 考虑使用 VPN

### Q: 磁盘空间不足怎么办？
**A**:
1. 只下载你需要的模型（如只下载 Wan22Animate）
2. 使用 fp8 量化版本（文件更小）
3. 删除不用的其他模型

### Q: 模型放在哪个目录？
**A**:
ComfyUI 会在以下位置查找模型：
- `models/` 下的标准目录
- `models/WanVideo/` 自定义目录
- 通过 `extra_model_paths.yaml` 配置的额外路径

---

## 更新日志

- 2026-02-14: 初始版本，基于工作流验证错误创建
