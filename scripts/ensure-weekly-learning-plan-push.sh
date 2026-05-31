#!/usr/bin/env bash
set -euo pipefail

export PATH="/usr/local/share/fnm/node-versions/v24.14.1/installation/bin:${PATH:-/usr/local/bin:/usr/bin:/bin}"

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/weekly-learning-plan.json"
LOG="${OPENCLAW_LOG_DIR:-/tmp}/weekly-plan-feishu-push.log"

NEXT_WEEK_LABEL="$(python3 -c "
import json
from datetime import datetime, timedelta
today = datetime.strptime(__import__('subprocess').check_output(['date', '+%Y-%m-%d'], text=True).strip(), '%Y-%m-%d')
start = today - timedelta(days=today.weekday())
next_start = start + timedelta(days=7)
y, w, _ = next_start.isocalendar()
print(f'{y}-W{w:02d}')
")"

STAMP="$WS/plans/.push-stamp-${NEXT_WEEK_LABEL}.done"

if [[ -f "$STAMP" ]]; then
  echo "$(date -Is) weekly-plan skip: already pushed $NEXT_WEEK_LABEL" >>"$LOG"
  exit 0
fi

if [[ ! -f "$WS/plans/${NEXT_WEEK_LABEL}-plan-feishu.md" && ! -f "$WS/plans/${NEXT_WEEK_LABEL}-plan.md" ]]; then
  echo "$(date -Is) weekly-plan skip: no plan file for $NEXT_WEEK_LABEL" >>"$LOG"
  exit 0
fi

bash "$WS/scripts/push-latest-weekly-plan-feishu.sh"
