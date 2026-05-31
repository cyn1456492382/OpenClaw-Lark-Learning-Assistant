#!/usr/bin/env bash
set -euo pipefail

export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/weekly-learning-plan.json"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/weekly-plan-feishu-push.log"

readarray -t CFG_LINES < <(python3 -c "
import json
from datetime import datetime, timedelta
c = json.load(open('$CONFIG'))
tz = c.get('timezone', 'Asia/Shanghai')
print(tz)
today = datetime.strptime(__import__('subprocess').check_output(['date', '+%Y-%m-%d'], text=True).strip(), '%Y-%m-%d')
start = today - timedelta(days=today.weekday())
next_start = start + timedelta(days=7)
ny, nw, _ = next_start.isocalendar()
print(f'{ny}-W{nw:02d}')
for g in c.get('delivery', {}).get('groups', []):
    print(g)
")

TZ_NAME="${CFG_LINES[0]:-Asia/Shanghai}"
NEXT_WEEK_LABEL="${1:-${CFG_LINES[1]:-}}"
FEISHU_GROUPS=("${CFG_LINES[@]:2}")

if [[ -z "$NEXT_WEEK_LABEL" ]]; then
  echo "$(date -Is) cannot determine next week label" >>"$LOG"
  exit 1
fi

FILE_FEISHU="$WS/plans/${NEXT_WEEK_LABEL}-plan-feishu.md"
FILE_MAIN="$WS/plans/${NEXT_WEEK_LABEL}-plan.md"
FILE="$FILE_FEISHU"
[[ -f "$FILE" ]] || FILE="$FILE_MAIN"

if [[ ! -f "$FILE" ]]; then
  echo "$(date -Is) missing weekly plan file: $NEXT_WEEK_LABEL" >>"$LOG"
  exit 1
fi

BODY="$(cat "$FILE")"
if [[ -z "$BODY" ]]; then
  echo "$(date -Is) empty weekly plan file: $FILE" >>"$LOG"
  exit 1
fi

send_one() {
  local to="$1"
  [[ -n "$to" ]] || return 0
  local len=${#BODY}
  if (( len > 3500 )); then
    openclaw message send --channel feishu --target "$to" --message "${BODY:0:3500}" >>"$LOG" 2>&1 || true
    sleep 2
    openclaw message send --channel feishu --target "$to" --message "${BODY:3500}" >>"$LOG" 2>&1 \
      && echo "$(date -Is) weekly-plan sent split to $to (${len} bytes)" >>"$LOG" \
      || echo "$(date -Is) weekly-plan FAILED split $to" >>"$LOG"
    return
  fi
  openclaw message send --channel feishu --target "$to" --message "$BODY" >>"$LOG" 2>&1 \
    && echo "$(date -Is) weekly-plan sent to $to (${len} bytes)" >>"$LOG" \
    || echo "$(date -Is) weekly-plan FAILED $to" >>"$LOG"
}

if [[ ${#FEISHU_GROUPS[@]} -eq 0 ]]; then
  echo "$(date -Is) ERROR: no weekly plan group target" >>"$LOG"
  exit 1
fi

for g in "${FEISHU_GROUPS[@]}"; do
  send_one "$g"
done

touch "$WS/plans/.push-stamp-${NEXT_WEEK_LABEL}.done" 2>/dev/null || true
echo "$(date -Is) weekly-plan ok file=$FILE week=$NEXT_WEEK_LABEL groups=${#FEISHU_GROUPS[@]} tz=$TZ_NAME" >>"$LOG"
