#!/usr/bin/env bash
# Print today's paper direction key: llm | vision
set -euo pipefail

CONFIG="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}/config/paper-daily.json"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"

DAY_NUM="$(TZ="$TZ_NAME" date +%d | sed 's/^0//')"
MODE="$(python3 -c "import json; c=json.load(open('$CONFIG')); print(c.get('rotation',{}).get('mode','daily-alternate'))")"
ORDER=($(python3 -c "import json; print(' '.join(json.load(open('$CONFIG')).get('rotation',{}).get('order',['llm','vision'])))"))

if [[ "$MODE" == "daily-alternate" ]]; then
  IDX=$((DAY_NUM % ${#ORDER[@]}))
  echo "${ORDER[$IDX]}"
else
  echo "${ORDER[0]}"
fi
