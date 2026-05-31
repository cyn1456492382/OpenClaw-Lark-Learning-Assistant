---
name: research-survey-ideas
description: >
  自动生成领域综述文档并挖掘 3-5 个科研创新 idea。触发词：综述、科研idea、research survey、创新点挖掘。
metadata:
  openclaw:
    homepage: local
---

# 领域综述 & 科研 Idea（research-survey-ideas）

## 何时使用

- 定时任务 `research-survey-ideas`（每周日 22:00）
- 用户要求某领域综述、研究空白、创新选题

## 配置

`/root/.openclaw/workspace/config/research-survey.json`

## 执行步骤

### 1. 确定领域并采集

```bash
DIR=$(bash /root/.openclaw/workspace/scripts/survey-direction-today.sh)
bash /root/.openclaw/workspace/scripts/collect-survey-sources.sh "$DIR" > /tmp/survey-sources.json
```

- `directionLabel`：大模型 / 视觉模型（按 ISO 周次轮换）
- 必读 `excerpts` 中每条 `.md` 全文（read 工具）；素材不足时可用 `collect-papers.sh` + `agent-reach` 补充 arXiv，但须标注来源

### 2. 撰写领域综述（完整版）

保存：`/root/.openclaw/workspace/surveys/{direction}-{YYYY-Www}.md`

**排版必须与 `ideas/{direction}-{YYYY-Www}.md` 一致**（同一套「章节标题 + 加粗字段 + 列表」风格，禁止 Markdown 表格）。

严格遵循模板：`/root/.openclaw/workspace/templates/research-survey.md`

结构要点：

1. `## 一、领域概述` — 用 `- **定义与边界**`、`- **当前热点**`、`- **与应用场景**` 等字段  
2. `## 脉络 N：标题` — 每条含 `- **背景与问题**`、`- **核心进展**`、`- **关键启示**`（3–5 条脉络）  
3. `## 代表工作 N：论文名` — 含 `- **核心贡献**`、`- **主要局限**`、`- **参考链接**`（链接格式同 Idea）  
4. `## 对比 N：主题` — 含 `- **对比维度**`、`- **主流路线**`（编号子列表）、`- **优劣小结**`  
5. `## 五、开放问题` — `- **问题 N**：…`（至少 4 条）  
6. `## 六、小结` — `- **阶段判断**`、`- **研究建议**`  

引用必须来自本周素材或补充检索的真实论文，**禁止编造**作者/论文。

### 3. 挖掘科研创新 Idea（3–5 个）

保存：`/root/.openclaw/workspace/ideas/{direction}-{YYYY-Www}.md`

每个 Idea 固定结构：

```
## Idea N：标题（中文）

- **问题与动机**：解决什么、为什么重要  
- **创新点**：与现有工作的本质差异（1–3 条）  
- **技术路线**：数据 / 模型 / 实验设计（可执行）  
- **与已有工作的差异**：点名对比本周读过的方向  
- **可行性**：数据、算力、周期（1–10 周量级）  
- **潜在风险**：可能失败点  
- **参考链接**：arxiv 或项目页（如有）  
```

要求：
- Idea 须**可落地**，非空泛「用 AI 做 X」
- 至少 1 个 Idea 与本周薄弱点/复盘中的易混点相关
- 至少 1 个 Idea 为**交叉创新**（如视觉+Agent、音频+3D）

### 4. 飞书推送

读取 config：`feishuPush.mode`（默认 `full`）

**完整版（`full`，默认）：**

```bash
bash /root/.openclaw/workspace/scripts/build-survey-push-files.sh {direction} {YYYY-Www}
```

生成：`surveys/{dir}-{week}-full.md`、`push-part1.md`（综述）、`push-part2.md`（Idea）

推送规则（避免飞书单条超长被截断）：
1. **最终回复** = `push-part1.md` 全文（【1/2】领域综述完整版），遵守 `CRON_SILENT_PUSH.md`（零前言）
2. 定时任务 `research-survey-ideas-part2`（22:02）与 `*-part2-group`（22:03）推送 part2；消息为【静默转发】，仅 `read` `.latest-push-part2.path` 指向的文件

`build-survey-push-files.sh` 会复制到 `surveys/.latest-push-part1.md` 与 `.latest-push-part2.md` 供群聊/补发任务【静默转发】。

**精简版（`summary`，可选）：** 仅当 config 设 `feishuPush.mode=summary` 时使用 `templates/research-survey-feishu.md`。

- 更新 `surveys/index.md`、`ideas/index.md`（失败不阻断）

### 5. 可选：飞书云文档

若需单条消息内查看超长全文，可用 `feishu-create-doc` 创建云文档并在飞书推送文末给出链接（用户明确要求时）。

## 质量要求

- 综述与 Idea 语言：中文（论文名可保留英文）
- 禁止抄袭素材原文大段粘贴；需归纳综合
- 素材仅 1–2 份时，在综述开头说明「素材有限，部分为推断性综述」
