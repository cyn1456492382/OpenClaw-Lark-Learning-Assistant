#!/usr/bin/env bash
set -euo pipefail

export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/weekly-review.json"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/weekly-review-feishu-push.log"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"
WEEK_LABEL="$(TZ="$TZ_NAME" date +%G-W%V)"
STAMP="$WS/reviews/.push-stamp-${WEEK_LABEL}.done"

if [[ -f "$STAMP" ]]; then
  echo "$(date -Is) weekly-review skip: already pushed $WEEK_LABEL" >>"$LOG"
  exit 0
fi

if [[ ! -f "$WS/reviews/${WEEK_LABEL}-feishu.md" && ! -f "$WS/reviews/${WEEK_LABEL}.md" ]]; then
  echo "$(date -Is) weekly-review skip: no review file for $WEEK_LABEL" >>"$LOG"
  exit 0
fi

bash "$WS/scripts/push-latest-weekly-review-feishu.sh"
