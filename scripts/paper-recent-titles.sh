#!/usr/bin/env bash
# Normalized paper titles from recent recommendations (dedupe similar picks).
# Usage: paper-recent-titles.sh [days=14]
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
DAYS="${1:-14}"

python3 - "$WS/papers" "$DAYS" <<'PY'
import re, sys
from datetime import datetime, timedelta
from pathlib import Path

papers_dir = Path(sys.argv[1])
days = int(sys.argv[2])
cutoff = datetime.now().date() - timedelta(days=days)
titles = set()

for p in papers_dir.glob("*.md"):
    if "index" in p.name or p.name.startswith("."):
        continue
    m = re.match(r"(\d{4}-\d{2}-\d{2})", p.name)
    if m:
        try:
            if datetime.strptime(m.group(1), "%Y-%m-%d").date() < cutoff:
                continue
        except ValueError:
            pass
    text = p.read_text(encoding="utf-8", errors="replace")
    for t in re.findall(r"\*\*①|\*\*②|\*\*③|\*\*④|\*\*⑤", text):
        pass
    for block in re.split(r"\n---\n", text):
        m2 = re.search(r"\*\*[①②③④⑤]\s*(.+?)\*\*", block)
        if m2:
            titles.add(m2.group(1).strip().lower()[:80])

for t in sorted(titles):
    print(t)
PY
