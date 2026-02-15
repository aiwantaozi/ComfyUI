# WanVideo Workflow 显存需求估算

## 模型分析

根据工作流文件中的模型配置：

### 主模型（3个，但只会同时加载1个）

1. **Wan2.2-Animate-14B_fp8_e4m3fn_scaled_KJ.safetensors**
   - 参数量: 14B (140亿参数)
   - 精度: fp8 (8位浮点)
   - 显存占用: ~14 GB

2. **Wan21_SteadyDancer_fp8_e4m3fn_scaled_KJ.safetensors**
   - 参数量: 14B
   - 精度: fp8
   - 显存占用: ~14 GB

3. **Wan21-14B-SCAIL-preview_fp8_e4m3fn_scaled_KJ.safetensors**
   - 参数量: 14B
   - 精度: fp8
   - 显存占用: ~14 GB

### 其他必需模型

4. **VAE (Wan2_1_VAE_bf16.safetensors)**
   - 显存占用: ~1-2 GB

5. **T5 文本编码器 (umt5-xxl-enc-bf16.safetensors)**
   - 参数量: ~5B
   - 精度: bf16
   - 显存占用: ~10 GB

6. **CLIP Vision (clip_vision_h.safetensors)**
   - 显存占用: ~2 GB

7. **ControlNet (Wan21_Uni3C_controlnet_fp16.safetensors)**
   - 显存占用: ~2-3 GB

8. **LoRA 模型 (6个)**
   - 每个约 100-500 MB
   - 总计: ~2-3 GB

9. **姿态检测模型 (ONNX)**
   - vitpose_h_wholebody_model.onnx: ~500 MB
   - yolov10m.onnx: ~200 MB

## 显存需求估算

### 最小配置（仅加载必需模型）

```
主模型 (fp8):           14 GB
T5 编码器:              10 GB
VAE:                     2 GB
CLIP Vision:             2 GB
ControlNet:              3 GB
LoRA (部分):             2 GB
姿态检测:                1 GB
中间激活值/缓存:          4 GB
-----------------------------------
总计:                   38 GB
```

**推荐显卡**: RTX 4090 (24GB) + 系统内存卸载，或 RTX 6000 Ada (48GB)

### 标准配置（加载所有 LoRA）

```
主模型 (fp8):           14 GB
T5 编码器:              10 GB
VAE:                     2 GB
CLIP Vision:             2 GB
ControlNet:              3 GB
所有 LoRA:               3 GB
姿态检测:                1 GB
中间激活值/缓存:          5 GB
-----------------------------------
总计:                   40 GB
```

**推荐显卡**: RTX 6000 Ada (48GB) 或 A6000 (48GB)

### 高分辨率/长视频配置

如果生成高分辨率（1024x1024）或长视频（>100帧）：

```
主模型 (fp8):           14 GB
T5 编码器:              10 GB
VAE:                     2 GB
CLIP Vision:             2 GB
ControlNet:              3 GB
LoRA:                    3 GB
姿态检测:                1 GB
中间激活值/缓存:         10 GB  ← 显著增加
-----------------------------------
总计:                   45 GB
```

**推荐显卡**: RTX 6000 Ada (48GB) 或 A100 (40GB/80GB)

## 不同显卡的可行性

| 显卡型号 | 显存 | 可行性 | 说明 |
|---------|------|--------|------|
| RTX 3060 | 12GB | ❌ 不可行 | 显存严重不足 |
| RTX 3080 | 10GB | ❌ 不可行 | 显存严重不足 |
| RTX 3090 | 24GB | ⚠️ 勉强 | 需要大量系统内存卸载，速度很慢 |
| RTX 4070 Ti | 12GB | ❌ 不可行 | 显存不足 |
| RTX 4080 | 16GB | ❌ 不可行 | 显存不足 |
| RTX 4090 | 24GB | ⚠️ 可用 | 需要启用模型卸载，低分辨率可用 |
| RTX 6000 Ada | 48GB | ✅ 推荐 | 完全满足需求 |
| A6000 | 48GB | ✅ 推荐 | 完全满足需求 |
| A100 40GB | 40GB | ✅ 可用 | 基本满足，高分辨率可能紧张 |
| A100 80GB | 80GB | ✅ 完美 | 绰绰有余 |

## 优化建议

### 如果显存不足（24GB 以下）

1. **启用模型卸载**
   - 在 WanVideoModelLoader 中设置 `unload_on_finish = True`
   - 牺牲速度换取显存

2. **减少 LoRA 数量**
   - 只加载必需的 LoRA
   - 每个 LoRA 可节省 200-500 MB

3. **降低分辨率**
   - 使用 480p 而不是 720p/1080p
   - 可节省 5-10 GB 显存

4. **减少视频帧数**
   - 生成较短的视频片段
   - 可节省 3-5 GB 显存

5. **使用更激进的量化**
   - 如果有 fp4 版本，可进一步减少显存

### 如果显存充足（48GB+）

1. **预加载所有模型**
   - 设置 `unload_on_finish = False`
   - 显著提升生成速度

2. **增加批次大小**
   - 同时生成多个视频
   - 提高 GPU 利用率

3. **提高分辨率**
   - 生成 1024x1024 或更高
   - 获得更好的视频质量

## 实际测试建议

1. **监控显存使用**
   ```bash
   watch -n 1 nvidia-smi
   ```

2. **从小规模开始**
   - 先生成 16 帧、480p 的短视频
   - 逐步增加帧数和分辨率

3. **记录峰值显存**
   - 注意生成过程中的显存峰值
   - 通常在 VAE 解码阶段最高

## 总结

**最低要求**: RTX 4090 (24GB) + 64GB 系统内存
**推荐配置**: RTX 6000 Ada (48GB) 或 A6000 (48GB)
**理想配置**: A100 80GB

如果你的显卡显存小于 24GB，建议：
- 使用云端 GPU 服务（如 RunPod, Vast.ai）
- 或者寻找更小的替代模型
- 或者只运行工作流的部分功能（如只做姿态检测）
