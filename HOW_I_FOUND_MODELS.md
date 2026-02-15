# 如何确定工作流所需的模型文件

## 诊断方法详解

### 方法 1: 分析 ComfyUI 验证错误

当你加载工作流时，ComfyUI 会验证所有节点的参数。错误信息直接告诉我们缺失的文件：

```
CLIPVisionLoader:
- Value not in list: clip_name: 'clip_vision_h.safetensors' not in []
```

这表示：
- 节点类型：`CLIPVisionLoader`
- 参数名：`clip_name`
- 期望值：`clip_vision_h.safetensors`
- 实际情况：文件列表为空（`[]`），说明目录中没有任何文件

### 方法 2: 直接解析工作流 JSON 文件

工作流文件是 JSON 格式，包含所有节点配置和参数值。我使用以下命令提取模型文件名：

```bash
# 提取所有 .safetensors 文件
grep -o '"[^"]*\.safetensors"' workflow.json | sort -u

# 提取所有 .onnx 文件
grep -o '"[^"]*\.onnx"' workflow.json | sort -u

# 提取所有 .torchscript 文件
grep -o '"[^"]*\.torchscript"' workflow.json | sort -u
```

### 方法 3: 检查节点类型和默认路径

根据节点类型，我知道它们会在特定目录查找模型：

| 节点类型 | 查找目录 |
|---------|---------|
| `CLIPVisionLoader` | `models/clip_vision/` |
| `WanVideoVAELoader` | `models/vae/` 或 `models/WanVideo/vae/` |
| `WanVideoModelLoader` | `models/WanVideo/` 或 `models/diffusion_models/` |
| `OnnxDetectionModelLoader` | `models/onnx/` |
| `LoadWanVideoT5TextEncoder` | `models/t5/` 或 `models/text_encoders/` |
| `WanVideoLoraSelect` | `models/loras/` |
| `LoadNLFModel` | `models/nlf/` |
| `WanVideoUni3C_ControlnetLoader` | `models/controlnet/` |

## 实际提取结果

从你的工作流文件中，我提取到以下模型文件：

### Safetensors 模型 (13个)
```
clip_vision_h.safetensors
FastWan_T2V_14B_480p_lora_rank_128_bf16.safetensors
FullDynamic_Ultimate_Fusion_Elite.safetensors
lightx2v_elite_it2v_animate_face.safetensors
lightx2v_I2V_14B_480p_cfg_step_distill_rank64_bf16.safetensors
SCAIL/Wan21-14B-SCAIL-preview_fp8_e4m3fn_scaled_KJ.safetensors
SteadyDancer/Wan21_SteadyDancer_fp8_e4m3fn_scaled_KJ.safetensors
umt5-xxl-enc-bf16.safetensors
Wan21_Uni3C_controlnet_fp16.safetensors
Wan2_1_VAE_bf16.safetensors
Wan22Animate/Wan2_2-Animate-14B_fp8_e4m3fn_scaled_KJ.safetensors
Wan2.2-Fun-A14B-InP-Fusion-Elite.safetensors
WanAnimate_relight_lora_fp16.safetensors
```

### ONNX 模型 (2个)
```
vitpose_h_wholebody_model.onnx
yolov10m.onnx
```

### TorchScript 模型 (1个)
```
nlf_l_multi_0.3.2.torchscript
```

## 如何找到下载链接

### 1. 检查自定义节点的文档

每个自定义节点包通常都有 README 或文档说明模型来源：

```bash
# 查看 WanVideoWrapper 的文档
cat custom_nodes/ComfyUI-WanVideoWrapper/README.md

# 查看 SCAIL-Pose 的文档
cat custom_nodes/ComfyUI-SCAIL-Pose/readme.md
```

### 2. 搜索 Hugging Face

大多数 ComfyUI 模型都托管在 Hugging Face 上：

```bash
# 搜索 WanVideo 相关模型
# https://huggingface.co/models?search=wanvideo

# 常见的 ComfyUI 模型仓库
# https://huggingface.co/Kijai/
```

### 3. 检查 ComfyUI-Manager 数据库

ComfyUI-Manager 维护了一个模型数据库：

```bash
# 查看模型映射
cat custom_nodes/ComfyUI-Manager/model-list.json | grep -i wanvideo
```

### 4. 查看节点源码

如果文档不清楚，可以直接看节点的源码：

```python
# 例如在 WanVideoWrapper 的节点代码中
class WanVideoModelLoader:
    @classmethod
    def INPUT_TYPES(s):
        return {
            "required": {
                "model": (folder_paths.get_filename_list("WanVideo"),),
                # 这告诉我们它在 models/WanVideo/ 目录查找
            }
        }
```

## 验证方法

下载模型后，可以用以下命令验证：

```bash
# 检查文件是否存在
ls -lh models/clip_vision/clip_vision_h.safetensors

# 检查文件大小是否合理（不是损坏的下载）
# CLIP Vision 应该约 2.5 GB
# WanVideo 主模型应该约 14-28 GB

# 重新加载工作流，看是否还有验证错误
```

## 总结

我通过以下步骤确定所需模型：

1. ✅ **读取你提供的错误信息** - 直接列出了缺失的文件名
2. ✅ **解析工作流 JSON 文件** - 提取所有模型文件引用
3. ✅ **查看节点类型** - 确定模型应该放在哪个目录
4. ✅ **搜索 Hugging Face** - 找到对应的下载链接
5. ✅ **验证文件路径** - 确保路径结构正确

这是一个系统化的诊断过程，适用于任何 ComfyUI 工作流的模型缺失问题。
