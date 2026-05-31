#!/usr/bin/env bash
set -euo pipefail
export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$WS/config/ai-digest.json')).get('timezone','Asia/Shanghai'))")"
TODAY="$(TZ="$TZ_NAME" date +%Y-%m-%d)"
STAMP="$WS/digests/.push-stamp-${TODAY}.done"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/ai-feishu-push.log"

[[ -f "$STAMP" ]] && exit 0
[[ -f "$WS/digests/${TODAY}.md" ]] || { echo "$(date -Is) no digest $TODAY" >>"$LOG"; exit 0; }

bash "$WS/scripts/repair-ai-digest-if-invalid.sh" "$TODAY" >>"$LOG" 2>&1 || true
bash "$WS/scripts/finalize-ai-digest-push.sh" "$TODAY"
echo "$(date -Is) ensure ai push $TODAY" >>"$LOG"
