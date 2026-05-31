---
name: ai-daily-digest
description: >
  每日 AI 前沿资讯采集、筛选与推送。用于定时任务或用户要求「AI 日报」「前沿资讯」时。
  触发词：AI 日报、前沿资讯、每日资讯、ai-daily-digest、daily-ai-news。
metadata:
  openclaw:
    homepage: local
---

# AI 每日前沿资讯（ai-daily-digest）

## 何时使用

- 定时任务 `daily-ai-news` 触发
- 用户要求生成/推送今日 AI 资讯日报

## 配置文件

读取：`/root/.openclaw/workspace/config/ai-digest.json`

## 执行步骤

1. **采集原始数据**（必须执行）：
   ```bash
   bash /root/.openclaw/workspace/scripts/collect-ai-news.sh > /tmp/ai-digest-raw.jsonl
   ```
   若条目过少（<5），用 `agent-reach` 补充。

2. **去重与筛选**：阅读 `digests/` 最近 3 天，避免重复 URL；保留 6–12 条。

3. **撰写日报（飞书资讯版式，必须严格遵守）**

   **禁止**使用：`#` / `##` / `###` 标题、纯 `[标题](url)` 单行（飞书常不显示链接）。

   **必须**使用模板：`/root/.openclaw/workspace/templates/ai-digest-feishu.md`

   每条资讯固定 **4 行 + 分隔线**：

   ```
   **① 中文标题**（可附英文原名）
   1–2 句中文摘要，说清「是什么、为什么重要」。
   🔗 https://完整网址（必须从原始数据复制，单独一行，不要用括号藏在句子里）
   📌 来源：Hacker News / arXiv / …

   ---
   ```

   完整结构示例：

   ```
   #### 🤖 AI 前沿日报 · 2026-05-19

   共 8 条资讯 · 自动生成

   ---

   **① Emergence World：用「世界构建」评估大模型**
   提出用长程世界构建任务评估 LLM，弥补传统 benchmark 不足。
   🔗 https://world.emergence.ai/
   📌 来源：Hacker News

   ---

   **② …**

   ---

   **今日速览**
   · 模型评估范式出现新思路
   · Agent 可观测性工具持续增多

   **一句话展望**
   一两句中文总结今日趋势。
   ```

   可选：标题行再用飞书超链接增强点击（**二选一，但 🔗 行必须有**）：
   `<a href='https://example.com'>中文标题</a>`

4. **持久化**：写入 `digests/YYYY-MM-DD.md`（与推送正文相同），更新 `digests/index.md`。

5. **推送**：最终回复 = 完整日报正文（私聊 announce + 群聊转发均依赖此内容）。

## 质量要求

- 每条必须有单独一行的 `🔗 https://...`，禁止省略 URL
- 标题与摘要用中文；URL 与原始 jsonl 一致，禁止编造
- 编号用 ① ② ③ … 或 1. 2. 3.，保持资讯列表可读性

## 依赖

- `collect-ai-news.sh`、`agent-reach`（补充采集）
- 飞书语法限制见：`extensions/openclaw-lark/skills/feishu-channel-rules/references/markdown-syntax.md`
