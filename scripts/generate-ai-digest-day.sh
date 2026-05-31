#!/usr/bin/env bash
# Build digests/YYYY-MM-DD.md from live sources; relax URL dedupe if empty, then write 兜底说明.
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/ai-digest.json"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"
DATE="${1:-$(TZ="$TZ_NAME" date +%Y-%m-%d)}"
TARGET="$WS/digests/${DATE}.md"
TMP_JSONL="${TMPDIR:-/tmp}/ai-digest-gen-${DATE}-$$.jsonl"

mkdir -p "$WS/digests"
BASE_EXCLUDE_DAYS="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('quality', {}).get('excludeUrlDays', 5))")"
export DIGEST_FALLBACK_NOTE=""

count_jsonl_nonempty() {
  [[ -f "$TMP_JSONL" ]] || { echo 0; return; }
  awk 'NF { n++ } END { print n + 0 }' "$TMP_JSONL"
}

# 1) 标准去重（config: excludeUrlDays，默认 5）
env -u DIGEST_EXCLUDE_DAYS_OVERRIDE bash "$WS/scripts/collect-ai-news.sh" >"$TMP_JSONL" 2>/dev/null || true
COUNT="$(count_jsonl_nonempty)"

# 2) 放宽为近 1 天
if [[ "$COUNT" -eq 0 ]]; then
  DIGEST_EXCLUDE_DAYS_OVERRIDE=1 bash "$WS/scripts/collect-ai-news.sh" >"$TMP_JSONL" 2>/dev/null || true
  COUNT="$(count_jsonl_nonempty)"
  if [[ "$COUNT" -gt 0 ]]; then
    DIGEST_FALLBACK_NOTE="> 兜底说明：标准去重（近 ${BASE_EXCLUDE_DAYS} 天已出现在日报中的链接）下无可用条目，已自动改为仅排除近 1 天后重新采集，得到下列资讯。"
    export DIGEST_FALLBACK_NOTE
  fi
fi

# 3) 仅排除今日日报中的 URL
if [[ "$COUNT" -eq 0 ]]; then
  DIGEST_EXCLUDE_DAYS_OVERRIDE=0 bash "$WS/scripts/collect-ai-news.sh" >"$TMP_JSONL" 2>/dev/null || true
  COUNT="$(count_jsonl_nonempty)"
  if [[ "$COUNT" -gt 0 ]]; then
    DIGEST_FALLBACK_NOTE="> 兜底说明：标准及「近 1 天」去重仍无条目，已自动改为仅按今日日报去重后重新采集，得到下列资讯。"
    export DIGEST_FALLBACK_NOTE
  fi
fi

if [[ "$COUNT" -eq 0 ]]; then
  export DIGEST_FALLBACK_NOTE="> 兜底说明：已依次尝试标准去重、近 1 天去重、仅今日去重三次采集；仍无可展示条目（数据源须可访问，且链接为 https）。"
fi

python3 - "$CONFIG" "$DATE" "$TMP_JSONL" "$TARGET" <<'PY'
import json
import os
import re
import sys
from pathlib import Path

config_path, date, raw_path, target_path = sys.argv[1:]
fallback_note = (os.environ.get("DIGEST_FALLBACK_NOTE") or "").strip()
cfg = json.loads(Path(config_path).read_text(encoding="utf-8"))
digest_cfg = cfg.get("digest", {})
max_items = int(digest_cfg.get("maxItems", 12))

items = []
seen = set()
for ln in Path(raw_path).read_text(encoding="utf-8").splitlines():
    ln = ln.strip()
    if not ln:
        continue
    try:
        o = json.loads(ln)
    except json.JSONDecodeError:
        continue
    url = (o.get("url") or "").strip()
    if url.startswith("http://"):
        url = "https://" + url[len("http://") :]
    title = re.sub(r"\s+", " ", (o.get("title") or "").strip())
    if not url.startswith("https://") or not title:
        continue
    if url in seen:
        continue
    seen.add(url)
    summary = re.sub(r"\s+", " ", (o.get("summary") or "").strip())
    if not summary:
        summary = "暂无摘要，建议点击原文查看。"
    source = (o.get("source") or "未知来源").strip()
    items.append({"title": title, "summary": summary[:220], "url": url, "source": source})

items = items[:max_items]

if not items:
    lines = [f"#### 🤖 AI 前沿日报 · {date}", ""]
    if fallback_note:
        lines.extend([fallback_note, ""])
    lines.extend([
        "共 0 条资讯 · 自动生成",
        "",
        "---",
        "",
        "**今日速览**",
        "· 今日未采集到满足质量规则的有效资讯（须 https；且与 digest 历史去重后无可用数据源）",
        "",
        "**一句话展望**",
        "建议稍后重试采集或检查采集源网络；若为偶发枯竭，可先发布本说明避免空白推送误解。",
        "",
    ])
else:
    lines = [f"#### 🤖 AI 前沿日报 · {date}", ""]
    if fallback_note:
        lines.extend([fallback_note, ""])
    lines.extend([f"共 {len(items)} 条资讯 · 自动生成", "", "---", ""])
    for idx, it in enumerate(items, start=1):
        labels = "①②③④⑤⑥⑦⑧⑨⑩⑪⑫"
        n = labels[idx - 1] if idx <= len(labels) else f"{idx}."
        lines.extend([
            f"**{n} {it['title']}**",
            it["summary"],
            f"🔗 {it['url']}",
            f"📌 来源：{it['source']}",
            "",
            "---",
            "",
        ])
    lines.extend(["**今日速览**"])
    for it in items[:3]:
        short = it["title"].split(":")[0][:26].strip()
        lines.append(f"· {short or it['title'][:26]}")
    lines.extend([
        "",
        "**一句话展望**",
        "今日资讯显示 AI 正在从模型能力竞争走向系统化落地，Agent 与多模态应用继续加速。",
        "",
    ])

Path(target_path).write_text("\n".join(lines), encoding="utf-8")
print(f"wrote {target_path} ({len(items)} items)")
PY

rm -f "$TMP_JSONL"
