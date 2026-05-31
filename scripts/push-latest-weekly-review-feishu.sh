#!/usr/bin/env bash
set -euo pipefail

export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/weekly-review.json"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/weekly-review-feishu-push.log"

readarray -t CFG_LINES < <(python3 -c "
import json
c = json.load(open('$CONFIG'))
print(c.get('timezone', 'Asia/Shanghai'))
for g in c.get('delivery', {}).get('groups', []):
    print(g)
")

TZ_NAME="${CFG_LINES[0]:-Asia/Shanghai}"
FEISHU_GROUPS=("${CFG_LINES[@]:1}")
WEEK_LABEL="${1:-$(TZ="$TZ_NAME" date +%G-W%V)}"

FILE_FEISHU="$WS/reviews/${WEEK_LABEL}-feishu.md"
FILE_MAIN="$WS/reviews/${WEEK_LABEL}.md"
FILE="$FILE_FEISHU"
[[ -f "$FILE" ]] || FILE="$FILE_MAIN"

if [[ ! -f "$FILE" ]]; then
  echo "$(date -Is) missing weekly review file: $WEEK_LABEL" >>"$LOG"
  exit 1
fi

BODY="$(cat "$FILE")"
if [[ -z "$BODY" ]]; then
  echo "$(date -Is) empty weekly review file: $FILE" >>"$LOG"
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
      && echo "$(date -Is) weekly-review sent split to $to (${len} bytes)" >>"$LOG" \
      || echo "$(date -Is) weekly-review FAILED split $to" >>"$LOG"
    return
  fi
  openclaw message send --channel feishu --target "$to" --message "$BODY" >>"$LOG" 2>&1 \
    && echo "$(date -Is) weekly-review sent to $to (${len} bytes)" >>"$LOG" \
    || echo "$(date -Is) weekly-review FAILED $to" >>"$LOG"
}

if [[ ${#FEISHU_GROUPS[@]} -eq 0 ]]; then
  echo "$(date -Is) ERROR: no weekly review group target" >>"$LOG"
  exit 1
fi

for g in "${FEISHU_GROUPS[@]}"; do
  send_one "$g"
done

touch "$WS/reviews/.push-stamp-${WEEK_LABEL}.done" 2>/dev/null || true
echo "$(date -Is) weekly-review ok file=$FILE week=$WEEK_LABEL groups=${#FEISHU_GROUPS[@]}" >>"$LOG"
