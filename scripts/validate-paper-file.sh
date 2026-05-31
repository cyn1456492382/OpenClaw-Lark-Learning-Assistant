#!/usr/bin/env bash
# Fail if paper file reuses arxiv IDs from the last N days.
# Usage: validate-paper-file.sh YYYY-MM-DD [llm|vision] [exclude_days=14]
set -euo pipefail

DATE="${1:?date}"
DIR="${2:-$(bash "$(dirname "$0")/paper-direction-today.sh")}"
DAYS="${3:-14}"
WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
TARGET="$WS/papers/${DATE}-${DIR}-feishu.md"

[[ -f "$TARGET" ]] || { echo "missing $TARGET" >&2; exit 1; }

python3 - "$TARGET" "$WS/papers" "$DAYS" <<'PY'
import re, sys
from datetime import datetime, timedelta
from pathlib import Path

target = Path(sys.argv[1]).resolve()
papers_dir = Path(sys.argv[2])
days = int(sys.argv[3])
cutoff = datetime.now().date() - timedelta(days=days)
pat = re.compile(r"arxiv\.org/abs/([\w.-]+)", re.I)

text = target.read_text(encoding="utf-8")
today_ids = set(pat.findall(text))

target_date = None
tm = re.match(r"(\d{4}-\d{2}-\d{2})", target.name)
if tm:
    target_date = tm.group(1)

hist = set()
for p in papers_dir.glob("*.md"):
    if p.resolve() == target or p.name.startswith(".") or "index" in p.name:
        continue
    m = re.match(r"(\d{4}-\d{2}-\d{2})-(llm|vision)", p.name)
    if not m:
        continue
    if target_date and m.group(1) == target_date:
        continue  # 同日 llm.md / feishu.md 不互相比
    try:
        if datetime.strptime(m.group(1), "%Y-%m-%d").date() < cutoff:
            continue
    except ValueError:
        pass
    for aid in pat.findall(p.read_text(encoding="utf-8", errors="replace")):
        hist.add(aid.rstrip("/"))

overlap = today_ids & hist
if overlap:
    print("DUPLICATE_ARXIV:", ", ".join(sorted(overlap)), file=sys.stderr)
    sys.exit(1)
if not today_ids:
    print("NO_ARXIV_LINKS", file=sys.stderr)
    sys.exit(1)
print("ok", len(today_ids), "papers, no overlap with last", days, "days")
PY
