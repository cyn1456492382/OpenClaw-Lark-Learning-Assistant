#!/usr/bin/env bash
# Print survey domain key for current ISO week: llm | vision
set -euo pipefail

CONFIG="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}/config/research-survey.json"
ORDER=($(python3 -c "import json; print(' '.join(json.load(open('$CONFIG')).get('rotation',{}).get('order',['llm','vision'])))"))

WEEK_NUM=$(python3 -c "
from datetime import datetime
import subprocess
today = subprocess.check_output(['date', '+%Y-%m-%d'], text=True).strip()
dt = datetime.strptime(today, '%Y-%m-%d')
start = dt - __import__('datetime').timedelta(days=dt.weekday())
print(start.isocalendar()[1])
")

IDX=$((WEEK_NUM % ${#ORDER[@]}))
echo "${ORDER[$IDX]}"
