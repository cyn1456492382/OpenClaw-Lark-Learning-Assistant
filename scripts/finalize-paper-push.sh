#!/usr/bin/env bash
# Copy today's paper feishu file to papers/.latest-paper-feishu.md for group push.
# Usage: finalize-paper-push.sh [YYYY-MM-DD] [llm|vision]
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/paper-daily.json"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"
DATE="${1:-$(TZ="$TZ_NAME" date +%Y-%m-%d)}"
DIR="${2:-$(bash "$(dirname "$0")/paper-direction-today.sh")}"

FEISHU="$WS/papers/${DATE}-${DIR}-feishu.md"
MAIN="$WS/papers/${DATE}-${DIR}.md"
LATEST="$WS/papers/latest-paper-feishu.md"
LATEST_DOT="$WS/papers/.latest-paper-feishu.md"
FORMAT="$(dirname "$0")/format-paper-feishu-header.sh"

# 推送前补全飞书标题头（📚 每日论文推荐 · 方向 · 日期）
if [[ -f "$FEISHU" && -x "$FORMAT" ]]; then
  bash "$FORMAT" "$DATE" "$DIR" || true
elif [[ -f "$MAIN" && -x "$FORMAT" ]]; then
  cp -f "$MAIN" "$FEISHU" 2>/dev/null || true
  [[ -f "$FEISHU" ]] && bash "$FORMAT" "$DATE" "$DIR" || true
fi

if [[ -f "$FEISHU" ]]; then
  cp -f "$FEISHU" "$LATEST"
  cp -f "$FEISHU" "$LATEST_DOT"
elif [[ -f "$MAIN" ]]; then
  cp -f "$MAIN" "$LATEST"
  cp -f "$MAIN" "$LATEST_DOT"
else
  echo "missing $FEISHU and $MAIN" >&2
  exit 1
fi

echo "latest=$LATEST"
echo "source=$([[ -f $FEISHU ]] && echo feishu || echo main)"

# 校验：不得与近 14 天推荐重复 arxivId
VALIDATE="$(dirname "$0")/validate-paper-file.sh"
if [[ -x "$VALIDATE" ]]; then
  "$VALIDATE" "$DATE" "$DIR" 14 || echo "warn: paper validation — 与历史推荐有重复 arxivId（仍推送）" >&2
fi

# agent 生成时应设 SKIP_PAPER_FEISHU_PUSH=1；系统 cron ensure 设 SKIP=0 以推送群聊
if [[ "${SKIP_PAPER_FEISHU_PUSH:-0}" != "1" ]]; then
  bash "$(dirname "$0")/push-latest-paper-feishu.sh" || echo "warn: feishu push failed" >&2
fi
