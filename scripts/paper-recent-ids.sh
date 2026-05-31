#!/usr/bin/env bash
# Print arxiv IDs already recommended in the last N days (one per line).
# Usage: paper-recent-ids.sh [days=7]
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
DAYS="${1:-7}"
PAPERS="$WS/papers"

python3 - "$PAPERS" "$DAYS" <<'PY'
import re, sys
from datetime import datetime, timedelta
from pathlib import Path

papers_dir = Path(sys.argv[1])
days = int(sys.argv[2])
cutoff = datetime.now().date() - timedelta(days=days)
ids = set()
pat = re.compile(r"arxiv\.org/abs/([\w.-]+)", re.I)

for p in sorted(papers_dir.glob("*.md")):
    if p.name.startswith(".") or "index" in p.name:
        continue
    m = re.match(r"(\d{4}-\d{2}-\d{2})-", p.name)
    if m:
        try:
            fd = datetime.strptime(m.group(1), "%Y-%m-%d").date()
        except ValueError:
            continue
        if fd < cutoff:
            continue
    text = p.read_text(encoding="utf-8", errors="replace")
    for aid in pat.findall(text):
        ids.add(aid.rstrip("/"))

for aid in sorted(ids):
    print(aid)
PY
