---
name: paper-daily-review
description: >
  每日前沿论文推荐（大模型/视觉模型轮换）、实用性/创新性评分、复现可行性分析。
  触发词：论文推荐、每日论文、paper-daily、daily-paper、大模型论文、视觉论文。
metadata:
  openclaw:
    homepage: local
---

# 每日论文推荐（paper-daily-review）

## 何时使用

- 定时任务 `daily-paper-review` / `daily-paper-review-group`
- 用户要求论文推荐、评分、复现建议

## 配置

`/root/.openclaw/workspace/config/paper-daily.json`

- 今日方向：`bash /root/.openclaw/workspace/scripts/paper-direction-today.sh` → `llm` 或 `vision`
- 评分：实用性、创新性各 1–10 分；综合分 = 两者平均值（一位小数）

## 执行步骤

### 1. 确定方向并采集

```bash
DATE=$(TZ=Asia/Shanghai date +%Y-%m-%d)
DIR=$(bash /root/.openclaw/workspace/scripts/paper-direction-today.sh)
bash /root/.openclaw/workspace/scripts/collect-papers.sh "$DIR" > /tmp/paper-daily-raw.jsonl
# collect-papers.sh 已自动：排除近14天推荐过的 arxivId、按发布日期+关键词分排序
bash /root/.openclaw/workspace/scripts/paper-recent-ids.sh 14   # 可人工核对
```

`keywordScore` 越高越贴合当日方向，优先选用。

### 2. 筛选 1–5 篇

- **禁止**与 `papers/` 最近 **14 天**已推荐论文重复同一 `arxivId`（`validate-paper-file.sh` 会拦截）
- **禁止**与昨日推荐相同的论文列表；优先选 `collect-papers.sh` 输出中 `keywordScore` 高且 `published` 最新的条目
- 标题日期必须为 **当日** `DATE`（上海时区），不得沿用昨日日期
- 选 1–5 篇，且每篇 `🔗` 必须来自 jsonl 中的真实 arxiv 链接
- 标题写中文译名 + 保留英文原标题一行

### 3. 评分标准（必须对每篇给出）

| 维度 | 1–10 分依据 |
|------|-------------|
| **实用性** | 方法能否迁移到实际任务；数据/代码是否可得；是否有助于产品或实验 |
| **创新性** | 问题/方法/实验是否有清晰新意，而非微小改动 |
| **综合** | (实用性 + 创新性) ÷ 2，保留 1 位小数 |

评分须简要说明理由（1 句），禁止随意给满分。

### 4. 复现可行性（必须标注）

每篇使用以下之一：

| 标记 | 含义 |
|------|------|
| ✅ 可尝试复现 | 有公开代码或详细实现；数据/算力在课题组/个人可承受范围 |
| ⚠️ 部分可复现 | 缺代码或依赖超算/私有数据，但核心实验可简化重做 |
| ❌ 难复现 | 无代码、数据不可得或算力门槛极高 |

**至少 1 篇**为 ✅，并在文末「今日推荐复现优先」单独点名最适合动手的一篇。

判断时检查摘要中的 GitHub/HuggingFace/项目页；必要时用 `agent-reach` 或 `curl https://r.jina.ai/URL` 快速核实（勿编造链接）。

### 5. 飞书推送版式（严格遵守）

模板：`/root/.openclaw/workspace/templates/paper-daily-feishu.md`

- 用 `####` 标题，**禁止** `#` / `##`
- 每条必须有单独一行 `🔗 https://arxiv.org/abs/...`
- 必须有 `📊 实用性 X/10 · 创新性 Y/10 · 综合 Z/10`
- 必须有 `🧪 复现：...`

### 6. 持久化

- 写入 `papers/YYYY-MM-DD-{llm|vision}-feishu.md`（飞书推送**主文件**）
- 写入 `papers/YYYY-MM-DD-{llm|vision}.md`（完整版，可与 feishu 相同）
- 完成后**必须**执行：`SKIP_PAPER_FEISHU_PUSH=1 bash scripts/finalize-paper-push.sh YYYY-MM-DD {llm|vision}`（自动补标题头 + 校验 + 复制到 latest，**不推送**）
- **推送**由系统 cron **09:10** 运行 `ensure-daily-paper-push.sh` → 仅飞书**群聊**（勿在 agent 内调用 push，避免 400/会话中断）
- `index.md` 更新为可选；**若编辑失败，仍须完成推送正文，不得因此中断**

### 7. 推送

最终回复可简短确认「已生成 DATE DIR」。**先写文件，再 SKIP finalize。** 群聊推送见 `/etc/cron.d/openclaw-daily-paper-push`（09:10）。

## 质量要求

- 论文 URL 必须来自采集结果，禁止编造 arxiv id
- 中文撰写；评分与复现判断需有依据
- 若采集失败，说明原因并给出已获取的 partial 结果
