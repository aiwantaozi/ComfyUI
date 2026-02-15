# WanVideo Workflow 环境配置指南

本文档记录了修复 "动作迁移合集-图生视频-wan_Animate、SteadyDancer、SCAIL.json" 工作流所需的所有步骤。

## 问题诊断过程

### 1. 初始问题
工作流加载时出现红色节点，提示缺少以下自定义节点：
- `OnnxDetectionModelLoader`
- `PoseAndFaceDetection`
- `DrawViTPose`
- `PoseDetectionOneToAllAnimation`

### 2. 诊断步骤
通过以下命令查看 ComfyUI 日志找到根本原因：
```bash
tail -200 user/comfyui.log | grep -i "error\|failed\|missing\|cannot"
```

发现的问题：
- 缺少 `onnx` 模块导致 ComfyUI-tbox 加载失败
- `opencv-contrib-python` 的 guidedFilter 问题影响 LayerStyle
- 缺少 `ComfyUI-WanAnimatePreprocess` 节点包

## 解决方案

### 方法一：使用自动化脚本（推荐）

在 ComfyUI 根目录下运行：
```bash
# 如果使用 conda 环境，先激活
source ~/miniconda3/etc/profile.d/conda.sh
conda activate comfy

# 运行安装脚本
./setup_wanvideo_workflow.sh
```

### 方法二：手动安装

#### 步骤 1: 安装 Python 依赖

如果使用 conda 环境：
```bash
source ~/miniconda3/etc/profile.d/conda.sh
conda activate comfy

# 安装核心依赖
pip install onnx onnxruntime-gpu

# 更新 opencv-contrib-python
pip install --upgrade opencv-contrib-python

# 安装 taichi (用于 SCAIL-Pose)
pip install taichi>=1.7.4 pillow
```

如果使用 venv 或系统 Python：
```bash
pip install onnx onnxruntime-gpu
pip install --upgrade opencv-contrib-python
pip install taichi>=1.7.4 pillow
```

#### 步骤 2: 安装自定义节点包

```bash
cd custom_nodes

# 克隆 ComfyUI-WanAnimatePreprocess
git clone https://github.com/kijai/ComfyUI-WanAnimatePreprocess.git
cd ComfyUI-WanAnimatePreprocess
pip install -r requirements.txt
cd ..

cd ..
```

#### 步骤 3: 配置 ComfyUI-Manager

编辑 `user/__manager/config.ini`，将 `security_level` 改为 `weak`：
```ini
[default]
security_level = weak
```

这样可以安装非默认频道的自定义节点。

#### 步骤 4: 重启 ComfyUI

```bash
# 停止当前运行的 ComfyUI
pkill -f "python.*main.py"

# 重新启动
python main.py
```

## 必需的自定义节点包

此工作流需要以下自定义节点包（大部分应该已经安装）：

| 节点包 | 用途 | 安装方式 |
|--------|------|----------|
| ComfyUI-WanAnimatePreprocess | 姿态检测节点 | 手动克隆或 Manager |
| ComfyUI-WanVideoWrapper | WanVideo 视频生成 | Manager |
| ComfyUI-SCAIL-Pose | SCAIL 姿态处理 | Manager |
| sdpose-ood | SDPose 姿态估计 | Manager |
| comfyui-videohelpersuite | 视频加载/保存 | Manager |
| comfyui-kjnodes | 图像处理工具 | Manager |
| comfyui_layerstyle | 图层样式 | Manager |
| comfyui-easy-use | 便捷节点 | Manager |
| comfyui-impact-pack | 高级功能 | Manager |
| comfyui_controlnet_aux | ControlNet 预处理 | Manager |

## 验证安装

重启 ComfyUI 后，检查以下内容：

1. **查看启动日志**，确认没有 import 错误：
```bash
tail -f user/comfyui.log
```

2. **加载工作流**，确认所有节点都是白色（没有红色框）

3. **测试节点**，尝试运行一个简单的姿态检测任务

## 常见问题

### Q1: 仍然提示缺少节点
**A:** 通过 ComfyUI-Manager 的 "Install Missing Custom Nodes" 功能自动安装

### Q2: onnxruntime-gpu 安装失败
**A:** 如果没有 GPU 或 CUDA，可以安装 CPU 版本：
```bash
pip install onnxruntime
```

### Q3: taichi 安装失败
**A:** 确保 Python 版本 >= 3.7，或尝试安装特定版本：
```bash
pip install taichi==1.7.4
```

### Q4: 节点加载但运行时报错
**A:** 可能缺少模型文件，检查以下目录：
- `models/SDPose_OOD/` - SDPose 模型
- `models/yolo/` - YOLO 检测模型
- `models/grounding-dino/` - GroundingDINO 模型

## 技术细节

### 诊断方法总结

1. **查看日志文件**：`user/comfyui.log` 包含所有加载错误
2. **分析工作流**：使用 Python 解析 JSON 提取节点类型
3. **搜索节点定义**：在 `custom_nodes/` 目录中查找节点类
4. **查询 Manager 数据库**：`custom_nodes/ComfyUI-Manager/node_db/` 包含节点映射

### 关键命令

```bash
# 查看工作流中的节点类型
python3 -c "
import json
with open('workflow.json', 'r') as f:
    data = json.load(f)
    types = set(node['type'] for node in data['nodes'])
    print('\n'.join(sorted(types)))
"

# 搜索节点所属的包
grep -r "NodeClassName" custom_nodes/ --include="*.py"

# 查看 Manager 数据库中的节点映射
grep "NodeClassName" custom_nodes/ComfyUI-Manager/node_db/dev/extension-node-map.json
```

## 参考链接

- [ComfyUI-WanAnimatePreprocess](https://github.com/kijai/ComfyUI-WanAnimatePreprocess)
- [ComfyUI-WanVideoWrapper](https://github.com/kijai/ComfyUI-WanVideoWrapper)
- [ComfyUI-SCAIL-Pose](https://github.com/kijai/ComfyUI-SCAIL-Pose)
- [ComfyUI-SDPose-OOD](https://github.com/judian17/ComfyUI-SDPose-OOD)

## 更新日志

- 2026-02-14: 初始版本，记录完整的环境配置步骤
