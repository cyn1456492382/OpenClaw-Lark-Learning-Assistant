# Layered Expert Explainer

## Purpose

当用户提问带有分层关键词时，调用本 Skill 固化的 System Prompt，确保回答深度匹配用户预期。

## When to Invoke

用户提问中出现以下任一关键词时触发：

| 关键词 | depth 值 |
|--------|----------|
| 基础、入门、通俗、大白话、简单讲、是什么 | `basic` |
| 深挖、底层、协议、公式、边界、故障、进阶 | `advanced` |
| 科研、顶会、SIGCOMM、瓶颈、改进方向、前沿 | `research` |

## How to Execute

```bash
python3 scripts/explain.py --depth <basic|advanced|research> --question "用户原问题"
```

**示例：**
```bash
python3 scripts/explain.py --depth advanced --question "5G 网络切片是怎么实现的"
```

## Output

脚本 stdout 输出 JSON：
```json
{"depth":"advanced","system_prompt":"...硬编码的提示词...","question":"用户原问题"}
```

将 `system_prompt` 作为本次对话的 System Prompt 注入，`question` 作为 User Message，然后调用大模型回答。

严禁模型在未调用本脚本的情况下自行发挥。
