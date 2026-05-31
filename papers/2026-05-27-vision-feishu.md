#### 📚 每日论文推荐 · 视觉模型 · 2026-05-27

共 5 篇 · 今日方向：视觉模型

---

#### InstructSAM: Segment Any Instance with Any Instructions

🔗 http://arxiv.org/abs/2605.26102v1

📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：✅ 可尝试复现

该工作提出了一种统一且精简的框架，用于在任意指令下进行多实例分割。通过将指令驱动的实例分割建模为集合结构查询预测问题，设计了显式的推理到实例查询接口，优雅地连接了视觉语言模型(VLM)和SAM3。该方法在单次前向传递中实现了准确的多实例分割，使SAM3具备了高级指令理解、组合推理和实例级集合预测能力。对于训练和评估，还构建了Inst2Seg数据集以支持其开发。

#### Pixel-Level Pavement Distress Assessment Using Instance Segmentation

🔗 http://arxiv.org/abs/2605.26095v1

📊 实用性 8/10 · 创新性 7/10 · 综合 7.5/10
🧪 复现：✅ 可尝试复现

本文提出了一种基于Mask R-CNN实例分割的自动化道路裂缝评估系统，并在UWGB-StreetCrack数据集上进行了评估。最佳模型取得了84.23%的精确率、90.04%的召回率和87.04%的F1分数。该模型能够准确估计裂缝面积占比，与地面实况非常接近。该工作展示了实例分割在道路维护量化中的应用价值。

#### MAGIC: Multimodal Alignment & Grounding-aware Instruction Coreset for Vision-Language Models

🔗 http://arxiv.org/abs/2605.26004v1

📊 实用性 6/10 · 创新性 9/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现

本文提出了MAGIC方法，一种无需训练的前向仅核心集选择方法，旨在为多模态指令调整构建紧凑但行为忠实的子集。该方法基于三个内在信号提取自预训练VLM：多模态增益、桥接相关性和技能神经元签名。MAGIC结合这些信号在一个三阶段管道中：过滤低增益示例、通过归一化质量目标排名候选者、以及在离散神经元签名上进行桶式预算分配以保留潜在的多模态技能覆盖。该方法有望提高多模态指令调整的效率。

#### Squeezing Capacity from Multimodal Large Language Models for Subject-driven Generation

🔗 http://arxiv.org/abs/2605.26111v1

📊 实用性 8/10 · 创新性 7/10 · 综合 7.5/10
🧪 复现：✅ 可尝试复现

该工作提出了一种新的主题驱动图像生成方法，通过将文本和参考图像联合编码，同时利用VAE进行身份条件来保持主体身份。设计了一个双重层聚合(DLA)模块来聚合多级MLLM特征，以及一个多阶段去噪策略，在推理过程中平衡MLLM的语义信息和VAE的身份细节。该方法在主题驱动图像生成方面表现出色，有效缓解了复制粘贴问题。

#### DRScaffold: Boosting Dense-Scene Reasoning in Lightweight Vision Language Models

🔗 http://arxiv.org/abs/2605.26038v1

📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现

该工作提出DRBench基准和DRScaffold监督微调框架，以提升轻量级视觉语言模型在密集场景推理中的表现。通过将监督目标分解为四个因果有序阶段，强制执行接地推理，从而在不修改架构的情况下显著提升性能。该方法在多个轻量级VLM上验证了其有效性，同时在通用基准上保持或提高了性能。
