#### 📚 每日论文推荐 · 视觉模型 · 2026-05-21

共 5 篇 · 今日方向：视觉模型

---

**① Aurora：工具调用 Agent 统一视频编辑**
Aurora: Unified Video Editing with a Tool-Using Agent
📄 VLM 代理将模糊自然语言请求映射为结构化编辑计划，再驱动统一视频扩散模型，缓解文本/参考图欠指定问题。
🔗 https://arxiv.org/abs/2605.18748v1
📊 实用性 8/10 · 创新性 9/10 · 综合 8.5/10
🧪 复现：✅ 可尝试复现 — 有项目页与 AgentEdit-Bench 评测设定

---

**② Vision-OPD：区域到全局自蒸馏强化细粒度视觉理解**
Vision-OPD: Learning to See Fine Details for Multimodal LLMs via On-Policy Self-Distillation
📄 利用裁剪视角作为 teacher，在全图 student 策略上做 on-policy 蒸馏，无需外部教师或推理时 zoom 工具。
🔗 https://arxiv.org/abs/2605.18740v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现 — 训练流程较复杂，可先复现核心蒸馏环节

---

**③ Spectral Progressive Diffusion：谱域渐进分辨率扩散**
Spectral Progressive Diffusion for Efficient Image and Video Generation
📄 在去噪轨迹上渐进提升分辨率，结合谱噪声扩展与最优分辨率调度，支持免训练加速与高效微调。
🔗 https://arxiv.org/abs/2605.18736v1
📊 实用性 6/10 · 创新性 7/10 · 综合 6.5/10
🧪 复现：⚠️ 部分可复现 — 需对照论文实现谱调度模块

---

**④ IAMFlow：长视频叙事生成的身份感知记忆**
Advancing Narrative Long Video Generation via Training-Free Identity-Aware Memory
📄 无训练框架：LLM 抽取实体 ID，VLM 异步校验帧属性，在 prompt 切换时保持角色身份一致。
🔗 https://arxiv.org/abs/2605.18733v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现 — 依赖多模型流水线，可先做简化版记忆模块

---

**⑤ Robo-Cortex：具身 Agent 双粒度认知记忆与知识归纳**
Robo-Cortex: A Self-Evolving Embodied Agent via Dual-Grain Cognitive Memory
📄 通过反思-适应循环与 AKI 机制，从多模态轨迹归纳导航启发式，支持机器人策略自我演进。
🔗 https://arxiv.org/abs/2605.18729v1
📊 实用性 6/10 · 创新性 7/10 · 综合 6.5/10
🧪 复现：❌ 难复现 — 依赖真实机器人/仿真栈与长期轨迹数据

---

**今日推荐复现优先**
① Aurora — 视频编辑 + Agent 规划与当前多模态 Agent 方向最贴近，基准与任务定义清晰。

**方向小结**
今日视觉方向覆盖视频编辑代理、细粒度 VLM、高效扩散生成、长视频身份一致性与具身认知记忆；arXiv 采集若受限则基于近几日新稿池精选，并与前两日推荐在选题上尽量错开。
