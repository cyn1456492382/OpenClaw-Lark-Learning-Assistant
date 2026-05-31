#!/usr/bin/env bash
# Copy today's AI digest to digests/latest-ai-digest-feishu.md and push Feishu.
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/ai-digest.json"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"
DATE="${1:-$(TZ="$TZ_NAME" date +%Y-%m-%d)}"

SRC="$WS/digests/${DATE}.md"
LATEST="$WS/digests/latest-ai-digest-feishu.md"

[[ -f "$SRC" ]] || { echo "missing $SRC" >&2; exit 1; }

# Guardrail: never push unresolved/invalid digest template output.
if python3 - "$SRC" <<'PY'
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
]
sys.exit(0 if any(re.search(p, text, flags=re.M) for p in bad_patterns) else 1)
PY
then
  echo "digest contains unresolved/invalid template content: $SRC" >&2
  exit 1
fi

cp -f "$SRC" "$LATEST"

if [[ "${SKIP_AI_FEISHU_PUSH:-0}" != "1" ]]; then
  bash "$(dirname "$0")/push-latest-ai-digest-feishu.sh" || echo "warn: ai feishu push failed" >&2
fi
echo "latest=$LATEST"
