# Paper Survey & Idea Generator

## Purpose

当用户给多篇论文要求对比分析或生成综述时，调用本 Skill 强制按固定格式输出对比表格和创新 Idea。

## When to Invoke

用户提问中出现以下关键词时触发：

- "对比这几篇论文"、"论文综述"、"survey"
- "根据这几篇 paper 想一个 idea"、"交叉创新"
- "分析这些论文的局限"、"有什么改进方向"

## Required Parameters

| 参数 | 说明 | 示例 |
|------|------|------|
| `papers` | JSON 数组，每项含 `path` 和 `name` | `[{"path":"/tmp/a.pdf","name":"论文A"},{"path":"/tmp/b.pdf","name":"论文B"}]` |

## How to Execute

```bash
python3 scripts/survey.py --papers '[{"path":"/tmp/a.pdf","name":"NetSight"},{"path":"/tmp/b.pdf","name":"P4ML"}]'
```

## Output

脚本 stdout 输出 JSON，包含两个关键字段：

### comparison_table（Markdown 表格）

| 论文名称 | 核心方法 | 解决痛点 | 实验局限性 |
|----------|----------|----------|------------|
| ... | ... | ... | ... |

### innovation_ideas（2 个创新点）

每个 Idea 必须包含：
- **标题**：简洁的创新方向命名
- **动机**：结合哪些论文的局限性
- **方法概要**：技术路线
- **预期收益**：量化或定性收益

## Hard Rule

模型严禁自行编造论文内容。必须先调用本脚本提取 PDF 正文。若提取失败，告知用户并终止。
