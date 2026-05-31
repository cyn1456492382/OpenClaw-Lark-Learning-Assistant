# Knowledge Bridge

## Purpose

当用户引用"知识库"或"论文"提问时，强制先检索再回答，杜绝模型凭空捏造。

## When to Invoke

用户提问中出现以下关键词时触发：

- "根据知识库"、"知识库里说"、"wiki 上查一下"
- "根据论文"、"论文里提到"、"paper 上说"
- "结合资料回答"、"查一下再答"

## How to Execute

### 第一步：检索

```bash
python3 scripts/search_and_answer.py --query "用户问题" --source both
```

脚本会：
1. 在 `/tmp/openclaw/` 下全文搜索匹配的 txt/pdf/md 文件 → 提取命中段落
2. 调用飞书 Wiki 接口关键词检索（如果配置了 FEISHU 凭据）
3. 将所有命中内容拼接为统一上下文

### 第二步：拼接并回答

脚本 stdout 输出 JSON：
```json
{
  "status": "ok",
  "sources": ["/tmp/openclaw/xxx.txt:12-18", "feishu-wiki:page-abc"],
  "context": "检索到的全文内容...",
  "question": "用户原始问题"
}
```

**将以下内容作为 User Message 注入：**

> 已知参考资料：[context 字段的全部内容]
> 请根据上述资料回答用户问题：[question 字段]
> 如果你引用了某个来源，请在句末标注 (来源: xxx)。

严禁在未调用本脚本检索的情况下直接回答知识库/论文相关问题。
