---
name: weekly-learning-plan
description: >
  每周梳理知识薄弱点并生成下周学习复习规划。触发词：薄弱点、学习规划、下周计划、weekly-plan。
metadata:
  openclaw:
    homepage: local
---

# 每周学习规划（weekly-learning-plan）

## 何时使用

- 定时任务 `weekly-learning-plan`（周日 21:00，在周复盘之后）
- 用户要求薄弱点分析、下周复习计划

## 配置

`/root/.openclaw/workspace/config/weekly-learning-plan.json`

## 前置依赖

**必须先有本周周复盘：** `reviews/YYYY-Www.md`（由 `weekly-knowledge-review` 生成）。若不存在，提示用户先跑周复盘，并基于 `collect-weekly-materials.sh` 做有限诊断。

## 执行步骤

### 1. 采集上下文

```bash
bash /root/.openclaw/workspace/scripts/collect-weakness-context.sh > /tmp/weakness-context.json
```

JSON 含：`reviewSections`（易混易错/自测/知识主线）、`manifestItems`、`exerciseNotes`、`nextWeekLabel` 等。

### 2. 薄弱点诊断（中文）

阅读：
- `/tmp/weakness-context.json`
- `reviewPath` 指向的完整复盘（read 工具）
- 本周 `notes/exercises/` 错题（若有）
- 可选：读 `priorReviews` 识别**反复薄弱**

每条薄弱点包含：
- **优先级**：高 / 中 / 低
- **类别**：概念理解 / 公式推导 / 工程实现 / 论文阅读 / 习题应用 / 知识串联
- **描述**：具体卡在哪里（1–2 句）
- **证据**：来自自测错题、易混易错、练习笔记或复盘原文

至少输出 **3 项**；素材极少时诚实标注并给「待补充」项。

### 3. 生成下周规划（下周一～周日）

严格遵循：`/root/.openclaw/workspace/templates/weekly-learning-plan-feishu.md`

要求：
- **TOP 3 必补**：与薄弱点一一对应，可执行
- **每日计划表**：7 行（周一至周日），每天 1 个主题 + 具体任务 + 预期产出（笔记/题数/复述）
- 每日学习时长参考 config 中 `dailyStudyMinutesTarget`（默认 60 分钟），可浮动
- **复习资料**：列出要重看的文件路径或章节（来自本周素材）
- **检验方式**：3 条可量化检查（如「能口述 X」「独立完成 Y 题」）
- 与每日论文推荐方向（大模型/视觉）可协调：规划里可安排「阅读+笔记」块

**飞书版式：**
- 用 `####` 标题；禁止 `#` / `##`
- 表格用 Markdown 表格（飞书支持）
- 不要编造未学过的章节

### 4. 持久化

1. **先输出完整推送正文**
2. 写入 `/root/.openclaw/workspace/plans/YYYY-Www-plan.md`（`Www` = **下周** ISO 周次，见 context 的 `nextWeekLabel`）
3. 若超长，另存 `plans/YYYY-Www-plan-feishu.md` 精简版
4. 更新 `plans/index.md`（失败不阻断）

### 5. 推送

最终回复 = 完整规划正文（私聊 announce + 群聊转发）。

## 质量要求

- 薄弱点必须可追溯至复盘/练习/自测，禁止空泛「要加强学习」
- 每日任务必须具体（「复习第 3 章」→ 不合格；「重做 3 道错题并写错因」→ 合格）
