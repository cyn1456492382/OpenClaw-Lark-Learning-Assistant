#!/usr/bin/env bash
# URLs already used in recent AI digests (one per line, normalized).
# Usage: ai-recent-urls.sh [days=5]
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
DAYS="${1:-5}"
DIGESTS="$WS/digests"

python3 - "$DIGESTS" "$DAYS" <<'PY'
import re, sys
from datetime import datetime, timedelta
from pathlib import Path
from urllib.parse import urlparse, urlunparse

digests_dir = Path(sys.argv[1])
days = int(sys.argv[2])
cutoff = datetime.now().date() - timedelta(days=days)
urls = set()
pat = re.compile(r"🔗\s*(https?://\S+)", re.I)

def norm(u):
    u = u.strip().rstrip(").,;]")
    p = urlparse(u)
    path = p.path.rstrip("/")
    return urlunparse((p.scheme.lower(), p.netloc.lower(), path, "", "", ""))

for p in sorted(digests_dir.glob("*.md")):
    if p.name.startswith(".") or p.name == "index.md":
        continue
    m = re.match(r"(\d{4}-\d{2}-\d{2})", p.name)
    if m:
        try:
            if datetime.strptime(m.group(1), "%Y-%m-%d").date() < cutoff:
                continue
        except ValueError:
            pass
    for u in pat.findall(p.read_text(encoding="utf-8", errors="replace")):
        urls.add(norm(u))

for u in sorted(urls):
    print(u)
PY
