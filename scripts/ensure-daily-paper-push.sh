#!/usr/bin/env bash
# Safety-net: push today's paper digest to Feishu if not yet sent today.
# Scheduled at 09:10 Asia/Shanghai (10 min after 09:00 generation). No agent required. Group only.
set -euo pipefail

export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/paper-daily.json"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"
TODAY="$(TZ="$TZ_NAME" date +%Y-%m-%d)"
DIR="$(bash "$WS/scripts/paper-direction-today.sh")"
STAMP="$WS/papers/.push-stamp-${TODAY}.done"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/paper-feishu-push.log"

FEISHU="$WS/papers/${TODAY}-${DIR}-feishu.md"
MAIN="$WS/papers/${TODAY}-${DIR}.md"

if [[ -f "$STAMP" ]]; then
  echo "$(date -Is) skip: already pushed $TODAY" >>"$LOG"
  exit 0
fi

if [[ ! -f "$FEISHU" && ! -f "$MAIN" ]]; then
  echo "$(date -Is) skip: no paper file for $TODAY ($DIR)" >>"$LOG"
  exit 0
fi

# finalize 含校验 + 群聊直推（SKIP=0）；agent 生成阶段用 SKIP=1 避免会话内推送
if ! SKIP_PAPER_FEISHU_PUSH=0 bash "$WS/scripts/finalize-paper-push.sh" "$TODAY" "$DIR"; then
  echo "$(date -Is) finalize failed, fallback push" >>"$LOG"
  cp -f "${FEISHU:-$MAIN}" "$WS/papers/latest-paper-feishu.md" 2>/dev/null || true
  bash "$WS/scripts/push-latest-paper-feishu.sh" || true
fi
touch "$STAMP"
echo "$(date -Is) ensure push done for $TODAY" >>"$LOG"
