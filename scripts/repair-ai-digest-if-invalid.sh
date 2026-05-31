#!/usr/bin/env bash
# Rebuild today's digest when placeholders, template skeleton, or 0-item output is detected.
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/ai-digest.json"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"
DATE="${1:-$(TZ="$TZ_NAME" date +%Y-%m-%d)}"
TARGET="$WS/digests/${DATE}.md"

[[ -f "$TARGET" ]] || exit 0

if ! python3 - "$TARGET" <<'PY'
import re, sys
text = open(sys.argv[1], "r", encoding="utf-8").read()
bad_patterns = [
    r"\{\{[A-Z0-9_]+\}\}",
    r"\*\*② …\*\*",
    r"每条资讯重复以上四行块",
    r"· 要点一",
    r"· 要点二",
    r"🔗\s*(未定义)?\s*$",
    r"📌 来源：\s*(未定义)?\s*$",
    r"\*\*①\s*\*\*",
    r"^共 0 条资讯 · 自动生成$",
]
is_bad = any(re.search(p, text, flags=re.M) for p in bad_patterns)
sys.exit(0 if is_bad else 1)
PY
then
  exit 0
fi

bash "$WS/scripts/generate-ai-digest-day.sh" "$DATE"
