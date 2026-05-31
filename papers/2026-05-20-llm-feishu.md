#### 📚 每日论文推荐 · 大模型 · 2026-05-20

共 4 篇 · 今日方向：大模型

---

**① 可预测的「编造」：LLM 事实召回与模型规模、主题频率的关系**
Predictable Confabulations: Factual Recall by LLMs Scales with Model Size and Topic Frequency
📄 在 8900+ 学术引用上系统评测 38 个模型，发现事实召回质量随参数量与训练语料中主题频率呈 log-linear 上的 S 型关系，为理解幻觉与规模律提供可量化视角。
🔗 https://arxiv.org/abs/2605.18732v1
📊 实用性 8/10 · 创新性 8/10 · 综合 8.0/10
🧪 复现：✅ 可尝试复现 — 基于自动引用核验管线，方法描述完整，适合复现评测流程

---

**② 通用偏好强化学习：统一可验证奖励与开放域偏好**
General Preference Reinforcement Learning
📄 将在线 RL（可验证奖励、推理涌现）与偏好优化（开放域对齐）统一到同一框架，缓解两类后训练路线割裂的问题。
🔗 https://arxiv.org/abs/2605.18721v1
📊 实用性 7/10 · 创新性 9/10 · 综合 8.0/10
🧪 复现：⚠️ 部分可复现 — 训练栈复杂，但核心算法与实验设置可简化复现

---

**③ EnvFactory：合成可执行环境规模化工具调用 Agent**
EnvFactory: Scaling Tool-Use Agents via Executable Environments Synthesis and Robust RL
📄 通过可执行环境合成 + 鲁棒 Agentic RL，缓解真实 API 昂贵、LLM 模拟器易幻觉、合成环境单一等瓶颈，提升工具调用智能体训练规模。
🔗 https://arxiv.org/abs/2605.18703v1
📊 实用性 9/10 · 创新性 8/10 · 综合 8.5/10
🧪 复现：✅ 可尝试复现 — 方向贴近 Agent 工程落地，摘要强调可执行环境与数据合成

---

**④ GIM：跨认知域综合任务评测大模型**
GIM: Evaluating models via tasks that integrate multiple cognitive domains
📄 在 GPQA/HLE 式知识题与 ARC-AGI 式纯抽象推理之外，提出「落地综合」评测：同时考察多认知域整合，避免把记忆与能力、推理与实用语境割裂。
🔗 https://arxiv.org/abs/2605.18663v1
📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：⚠️ 部分可复现 — 基准构建工作量大，可先复现子集任务

---

**今日推荐复现优先**
③ EnvFactory — 工具调用 Agent 训练与环境合成路径清晰，对搭建自有 Agent 实验平台最有直接参考价值。

**方向小结**
今日大模型方向避开昨日已推荐的视觉论文，聚焦事实召回规律、统一偏好 RL、工具 Agent 环境合成与跨域评测四条线；其中 EnvFactory 与 GPRL 最贴近当前 Agent/对齐研究热点。
