#!/usr/bin/env bash
# Ensure paper feishu file has standard header. Usage: format-paper-feishu-header.sh YYYY-MM-DD llm|vision
set -euo pipefail
DATE="${1:?}"; DIR="${2:?}"
WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/paper-daily.json"
LABEL="$(python3 -c "import json; print(json.load(open('$CONFIG'))['directions']['$DIR']['label'])")"
F="$WS/papers/${DATE}-${DIR}-feishu.md"
[[ -f "$F" ]] || exit 1
BODY="$(cat "$F")"
if echo "$BODY" | grep -q "每日论文推荐"; then
  exit 0
fi
COUNT="$(grep -c '^🔗 ' "$F" 2>/dev/null || echo 0)"
{
  echo "#### 📚 每日论文推荐 · ${LABEL} · ${DATE}"
  echo ""
  echo "共 ${COUNT} 篇 · 今日方向：${LABEL}"
  echo ""
  echo "---"
  echo ""
  echo "$BODY"
} > "${F}.tmp" && mv "${F}.tmp" "$F"
