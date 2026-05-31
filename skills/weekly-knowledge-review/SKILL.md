---
name: weekly-knowledge-review
description: >
  每周汇总 PPT 笔记、论文笔记、练习题并执行知识复盘。触发词：周复盘、知识复盘、weekly-review、本周总结。
metadata:
  openclaw:
    homepage: local
---

# 每周知识复盘（weekly-knowledge-review）

## 何时使用

- 定时任务 `weekly-knowledge-review` / `weekly-knowledge-review-group`
- 用户要求本周学习总结、知识复盘

## 配置

`/root/.openclaw/workspace/config/weekly-review.json`

笔记目录说明：`/root/.openclaw/workspace/notes/README.md`

## 执行步骤

### 1. 采集本周素材清单

```bash
bash /root/.openclaw/workspace/scripts/collect-weekly-materials.sh > /tmp/weekly-manifest.json
```

阅读 JSON：`items` 按 `kind` 分组（`ppt` / `paper_note` / `exercise` / `daily_paper_digest` / `ppt_download`）。

- 对每条 **必读** `path` 指向的文件（`.md`/`.txt` 全文；`.xlsx` 用 paper-analyzer 逻辑或读摘要；`.pdf`/`.pptx` 用 Read / `pdftotext`）
- `daily_paper_digest`：读取本周 `papers/YYYY-MM-DD-*.md`（跳过 `*-feishu.md`）作为论文阅读补充
- 若 `total < 1`：仍输出复盘，但明确写「本周暂无归档笔记」，并给出 `notes/` 归档指引

### 2. 撰写知识复盘（中文）

严格遵循模板：`/root/.openclaw/workspace/templates/weekly-review-feishu.md`

**飞书版式要求：**
- 用 `####` 标题；禁止 `#` / `##`
- 分模块：PPT、论文笔记、练习题必须都有（无素材则写「本周无归档」）
- **知识主线**：跨资料归纳 3–5 条，不是简单罗列文件名
- **易混易错**：从练习错题/概念对比中提炼
- **自测题**：3–5 道，覆盖本周核心概念（附简短参考答案，放在题目下方括号内）
- **下周建议**：具体可执行（复习哪几章、补哪类题）

### 3. 持久化

1. 先完成推送正文（见下）
2. 写入 `/root/.openclaw/workspace/reviews/YYYY-Www.md`（与 manifest 的 `weekLabel` 一致）
3. 若正文超过约 3500 字，额外写精简版 `reviews/YYYY-Www-feishu.md`（用于群聊转发）
4. 更新 `reviews/index.md`（失败不阻断推送）

### 4. 推送

- 私聊：`weekly-knowledge-review` cron announce
- 群聊：`weekly-knowledge-review-group` 转发 `*-feishu.md` 或主文件
- **最终回复 = 完整复盘正文**

## 与现有能力协作

- PPT 深度分析：参考 `AGENTS.md` 课程助手流程；分析后应存档到 `notes/ppt/`
- 论文结构化拆解：`paper-analyzer` skill，Excel 放 `notes/papers/`
- 每日论文推荐：`papers/` 目录可作为本周论文阅读输入

## 质量要求

- 禁止编造未在素材中出现的课程内容
- 复盘重点是「串联 + 检验 + 行动」，不是文件列表堆砌
