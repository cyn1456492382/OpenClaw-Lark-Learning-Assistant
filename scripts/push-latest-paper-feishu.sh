#!/usr/bin/env bash
# Push today's paper digest to Feishu group only (no agent — avoids API 400 / wrong fallback).
set -euo pipefail

export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/paper-daily.json"
FILE="$WS/papers/latest-paper-feishu.md"
ALT="$WS/papers/.latest-paper-feishu.md"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/paper-feishu-push.log"

read_config() {
  python3 -c "
import json
c = json.load(open('$CONFIG'))
dm = c.get('delivery', {}).get('dm', {})
print('dm_enabled', dm.get('enabled', False))
print('dm_to', dm.get('to', ''))
for g in c.get('delivery', {}).get('groups', []):
    print('group', g)
"
}

DM_ENABLED=""
DM_TO=""
FEISHU_GROUPS=()
while IFS= read -r line; do
  case "$line" in
    dm_enabled*) DM_ENABLED="${line#dm_enabled }" ;;
    dm_to*) DM_TO="${line#dm_to }" ;;
    group*) FEISHU_GROUPS+=("${line#group }") ;;
  esac
done < <(read_config)

[[ -f "$FILE" ]] || FILE="$ALT"
if [[ ! -f "$FILE" ]]; then
  echo "$(date -Is) missing latest paper file" >>"$LOG"
  exit 1
fi

BODY="$(cat "$FILE")"
if [[ -z "$BODY" ]]; then
  echo "$(date -Is) empty file $FILE" >>"$LOG"
  exit 1
fi

send_one() {
  local to="$1"
  [[ -n "$to" ]] || return 0
  local len=${#BODY}
  if (( len > 3500 )); then
    local part1="${BODY:0:3500}"
    local part2="${BODY:3500}"
    openclaw message send --channel feishu --target "$to" --message "$part1" >>"$LOG" 2>&1 || true
    sleep 2
    openclaw message send --channel feishu --target "$to" --message "$part2" >>"$LOG" 2>&1 \
      && echo "$(date -Is) sent split to $to (${len} bytes)" >>"$LOG" \
      || echo "$(date -Is) FAILED split $to" >>"$LOG"
    return
  fi
  openclaw message send --channel feishu --target "$to" --message "$BODY" >>"$LOG" 2>&1 \
    && echo "$(date -Is) sent to $to (${len} bytes)" >>"$LOG" \
    || echo "$(date -Is) FAILED $to" >>"$LOG"
}

# 仅群聊（paper-daily.json: dm.enabled=false）
if [[ "$DM_ENABLED" == "True" || "$DM_ENABLED" == "true" || "$DM_ENABLED" == "1" ]]; then
  send_one "$DM_TO"
fi
for g in "${FEISHU_GROUPS[@]}"; do
  send_one "$g"
done

if [[ ${#FEISHU_GROUPS[@]} -eq 0 ]]; then
  echo "$(date -Is) ERROR: no group target in $CONFIG" >>"$LOG"
  exit 1
fi

TODAY="$(TZ=Asia/Shanghai date +%Y-%m-%d 2>/dev/null || date +%Y-%m-%d)"
STAMP="${WS}/papers/.push-stamp-${TODAY}.done"
touch "$STAMP" 2>/dev/null || true
echo "$(date -Is) ok file=$FILE bytes=${#BODY} groups=${#FEISHU_GROUPS[@]}" >>"$LOG"
