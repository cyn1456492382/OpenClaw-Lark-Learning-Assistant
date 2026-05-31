#### 📚 每日论文推荐 · 大模型 · 2026-05-22

共 5 篇 · 今日方向：大模型

---

#### You Only Need Minimal RLVR Training: Extrapolating LLMs via Rank-1 Trajectories

🔗 http://arxiv.org/abs/2605.21468v1

📊 实用性 8/10 · 创新性 9/10 · 综合 8.5/10
🧪 复现：✅ 可尝试复现

该研究提出了一种名为 RELEX 的新方法，通过低秩近似和线性回归来外推强化学习与验证奖励（RLVR）训练的参数轨迹，从而显著减少训练步骤。在多个模型上实现了与完整 RLVR 相当甚至更优的性能，仅需 15% 的训练步数。这为提升 LLM 训练效率提供了新的思路，具有较高的实用性。

#### Mem-$π$: Adaptive Memory through Learning When and What to Generate

🔗 http://arxiv.org/abs/2605.21463v1

📊 实用性 7/10 · 创新性 8/10 · 综合 7.5/10
🧪 复现：✅ 可尝试复现

Mem-$π$ 是一种自适应记忆框架，能够根据上下文动态生成指导信息，而不是简单地从外部存储中检索。它通过一个专用的语言模型来决定何时以及生成什么指导信息，在多个代理基准测试中表现出色，特别是在网络导航任务中取得了超过 30% 的相对改进。

#### TextReg: Mitigating Prompt Distributional Overfitting via Regularized Text-Space Optimization

🔗 http://arxiv.org/abs/2605.21318v1

📊 实用性 6/10 · 创新性 7/10 · 综合 6.5/10
🧪 复现：⚠️ 部分可复现

TextReg 提出了一个正则化框架，旨在缓解提示分布过拟合问题，通过在文本空间中进行优化，提高提示在分布外场景下的泛化能力。该方法在多个推理基准测试中显著提升了分布外泛化性能，但需要更详细的实现细节才能完全复现。

#### Tracing the ongoing emergence of human-like reasoning in Large Language Models

🔗 http://arxiv.org/abs/2605.21299v1

📊 实用性 5/10 · 创新性 9/10 · 综合 7/10
🧪 复现：❌ 难复现

这项研究探讨了大型语言模型（LLMs）在人类类似推理方面的进展，通过人群匹配实验评估了 25 个 LLM 在四种语言中的条件推理表现。虽然模型在语义操作方面准确，但在捕捉人类推理中的语用丰富性方面仍有不足，对于实际应用的启发有限。

#### Automated ICD Classification of Psychiatric Diagnoses: From Classical NLP to Large Language Models

🔗 http://arxiv.org/abs/2605.21154v1

📊 实用性 9/10 · 创新性 7/10 · 综合 8/10
🧪 复现：✅ 可尝试复现

本研究将自然语言处理（NLP）和机器学习（ML）技术应用于精神诊断的自动化分类，利用专门的数据集对多种文本表示范式进行了评估，包括传统的频率模型和最先进的大型语言模型。结果显示，基于变压器的嵌入在捕捉隐含语义线索和复杂医学术语方面优于传统方法，其中 e5_large 模型达到了最高的 F1 微平均分数。

---

今日推荐复现优先：**Automated ICD Classification of Psychiatric Diagnoses: From Classical NLP to Large Language Models**。该研究提出的基于 transformer 的嵌入方法在精神诊断自动化分类任务中表现出色，且已有明确的实验设计和数据支持，适合进行复现研究。
