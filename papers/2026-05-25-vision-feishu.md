#### 📚 每日论文推荐 · 视觉模型 · 2026-05-25

共 11 篇 · 今日方向：视觉模型

---

#### Improving Viewpoint-Invariance and Temporal Consistency for Action Detection
🔗 https://arxiv.org/abs/2605.22695v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：✅ 可尝试复现
本文提出了一种两阶段动作检测方法，通过增强虚拟视点的运动特征提取和引入视图不变的多尺度时间编码器来提升视点不变性和时间一致性。在PKU-MMD和BABEL基准测试上表现优异，代码和训练模型可用。

#### Conceptualizing Embeddings: Sparse Disentanglement for Vision-Language Models
🔗 https://arxiv.org/abs/2605.22679v1
📊 实用性 6/10 · 创新性 9/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现
提出CEDAR方法，通过可逆变换揭示预训练嵌入的组成结构，无需增加维度即可获得可解释的特征。实验表明其在重构-稀疏性权衡方面表现良好，生成的解释更符合人类感知。

#### SegCompass: Exploring Interpretable Alignment with Sparse Autoencoders for Enhanced Reasoning Segmentation
🔗 https://arxiv.org/abs/2605.22658v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现
提出SegCompass端到端模型，利用稀疏自编码器建立显式的、可解释的、可微的对齐路径。通过链式思维追踪和空间定位，实现了推理与视觉感知的连接。代码未提供。

#### The Double Dilemma in Multi-Task Radiology Report Generation: A Gradient Dynamics Analysis and Solution
🔗 https://arxiv.org/abs/2605.22635v1
📊 实用性 6/10 · 创新性 7/10 · 综合 6.5/10
🧪 复现：❌ 难复现
从梯度动力学角度分析多任务放射学报告生成中的线性标量化策略失败机制，提出冲突规避幅度增强梯度下降（CAME-Grad）优化器。代码未提供。

#### Which Way Did It Move? Diagnosing and Overcoming Directional Motion Blindness in Video-LLMs
🔗 https://arxiv.org/abs/2605.22823v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：✅ 可尝试复现
诊断并解决视频大语言模型的方向运动盲点问题，提出MoDirect数据集和DeltaDirect诊断驱动目标。通过重新设计投影层，改善了方向绑定问题。

#### Cambrian-P: Pose-Grounded Video Understanding
🔗 https://arxiv.org/abs/2605.22819v1
📊 实用性 8/10 · 创新性 9/10 · 综合 8.5/10
🧪 复现：✅ 可尝试复现
提出Cambrian-P视频多模态语言模型，通过相机姿态信息增强视频理解能力。在多个空间推理和通用视频问答基准上取得显著提升，姿态回归头性能优秀。

#### Sensor2Sensor: Cross-Embodiment Sensor Conversion for Autonomous Driving
🔗 https://arxiv.org/abs/2605.22809v1
📊 实用性 8/10 · 创新性 8/10 · 综合 8/10
🧪 复现：⚠️ 部分可复现
提出Sensor2Sensor生成建模范式，将无结构的行车记录仪视频转换为高保真多模态传感器套件。通过4D高斯点阵重建和扩散架构实现转换，评估显示其有效性和可行性。

#### Synthetic Data Alone is Enough? Rethinking Data Scarcity in Pediatric Rare Disease Recognition
🔗 https://arxiv.org/abs/2605.22767v1
📊 实用性 6/10 · 创新性 7/10 · 综合 6.5/10
🧪 复现：⚠️ 部分可复现
研究仅使用合成数据进行儿童罕见疾病识别的效果，在控制实验设置下，模型在大量合成面部图像上训练，达到与真实数据基线相当的性能。合成数据可作为隐私保护的替代方案。

#### WorldKV: Efficient World Memory with World Retrieval and Compression
🔗 https://arxiv.org/abs/2605.22718v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：❌ 难复现
提出WorldKV框架，通过世界检索和压缩技术提高视频扩散模型的世界记忆效率。在Matrix-Game-2.0和LingBot-World-Fast上匹配或超过全KV内存保真度，同时保持更高吞吐量。

#### Slimmable ConvNeXt: Width-Adaptive Inference for Efficient Multi-Device Deployment
🔗 https://arxiv.org/abs/2605.22677v1
📊 实用性 8/10 · 创新性 7/10 · 综合 7.5/10
🧪 复现：✅ 可尝试复现
提出Slimmable ConvNeXt，展示ConvNeXt的现代设计特别适合通道宽度剪枝，消除了经典可剪枝网络的归一化开销。在ImageNet-1k上实现了优秀的准确率和计算效率平衡。

#### From Abstraction to Instantiation: Learning Behavioral Representation for Vision-Language-Action Model
🔗 https://arxiv.org/abs/2605.22671v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现
提出BehaviorVLA框架，通过因果Mamba架构聚合长期轨迹信息以学习时序一致的行为表示。在RoboTwin 2.0、LIBERO和CALVIN上展示了最先进的成功率。

## 今日推荐复现优先

1. **Improving Viewpoint-Invariance and Temporal Consistency for Action Detection**：该论文提出的两阶段动作检测方法在多个基准测试上表现出色，且提供了开源代码，是当前最值得尝试复现的论文之一。
