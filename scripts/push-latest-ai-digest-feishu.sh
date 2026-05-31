#!/usr/bin/env bash
set -euo pipefail

export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/ai-digest.json"
FILE="$WS/digests/latest-ai-digest-feishu.md"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/ai-feishu-push.log"

DM_TO="$(python3 -c "import json; print(json.load(open('$CONFIG'))['delivery']['dm']['to'])")"
GRP_TO="$(python3 -c "import json; d=json.load(open('$CONFIG'))['delivery']; print(d.get('groups',[''])[0])")"

[[ -f "$FILE" ]] || { echo "$(date -Is) missing $FILE" >>"$LOG"; exit 1; }
BODY="$(cat "$FILE")"
[[ -n "$BODY" ]] || exit 1

TODAY="$(TZ=Asia/Shanghai date +%Y-%m-%d)"
touch "$WS/digests/.push-stamp-${TODAY}.done" 2>/dev/null || true

send_one() {
  local to="$1"
  [[ -n "$to" ]] || return 0
  local len=${#BODY}
  if (( len > 3500 )); then
    openclaw message send --channel feishu --target "$to" --message "${BODY:0:3500}" >>"$LOG" 2>&1 || true
    sleep 2
    openclaw message send --channel feishu --target "$to" --message "${BODY:3500}" >>"$LOG" 2>&1 \
      && echo "$(date -Is) ai sent split to $to" >>"$LOG" || true
    return
  fi
  openclaw message send --channel feishu --target "$to" --message "$BODY" >>"$LOG" 2>&1 \
    && echo "$(date -Is) ai sent to $to (${len}b)" >>"$LOG" || true
}

send_one "$DM_TO"
send_one "$GRP_TO"
