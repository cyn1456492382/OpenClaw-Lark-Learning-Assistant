#!/usr/bin/env bash
# Collect sources for weekly domain survey + research ideas (JSON).
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/research-survey.json"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIRECTION="${1:-$("$SCRIPT_DIR/survey-direction-today.sh")}"

MANIFEST="$("$WS/scripts/collect-weekly-materials.sh" 2>/dev/null)" || MANIFEST='{"items":[],"weekLabel":"unknown"}'

python3 - "$WS" "$CONFIG" "$DIRECTION" "$MANIFEST" <<'PY'
import json, sys, re
from pathlib import Path
from datetime import datetime, timedelta

ws, config_path, direction, manifest_raw = sys.argv[1:5]
cfg = json.load(open(config_path))
manifest = json.loads(manifest_raw)
dir_info = cfg.get("directions", {}).get(direction, {})
sources = cfg.get("sources", {})

today = datetime.strptime(
    __import__("subprocess").check_output(["date", "+%Y-%m-%d"], text=True).strip(),
    "%Y-%m-%d",
)
start = today - timedelta(days=today.weekday())
iso_year, iso_week, _ = start.isocalendar()
week_label = f"{iso_year}-W{iso_week:02d}"

def read_excerpt(path: Path, limit=8000) -> str:
    try:
        t = path.read_text(encoding="utf-8", errors="replace")
        return t[:limit]
    except OSError:
        return ""

def in_week(p: Path) -> bool:
    try:
        m = datetime.fromtimestamp(p.stat().st_mtime)
    except OSError:
        return False
    end = start + timedelta(days=6, hours=23, minutes=59)
    return start <= m <= end

items = list(manifest.get("items", []))

# All papers this week
papers_dir = Path(ws) / sources.get("papersDir", "papers")
for p in sorted(papers_dir.glob("*.md")):
    if p.name == "index.md" or "-feishu" in p.name:
        continue
    if in_week(p) and not any(x.get("path") == str(p) for x in items):
        items.append({"kind": "paper_weekly", "path": str(p), "name": p.name})

# Review + plan
for sub, kind in [(sources.get("reviewsDir", "reviews"), "review"), (sources.get("plansDir", "plans"), "plan")]:
    d = Path(ws) / sub
    if not d.exists():
        continue
    for p in sorted(d.glob("*.md")):
        if "index" in p.name or "-feishu" in p.name:
            continue
        if week_label.replace("-W", "-W") in p.name or in_week(p):
            items.append({"kind": kind, "path": str(p), "name": p.name})

# Paper notes
notes = Path(ws) / sources.get("paperNotesDir", "notes/papers")
if notes.exists():
    for p in notes.rglob("*"):
        if p.is_file() and p.suffix.lower() in {".md", ".txt", ".xlsx"} and in_week(p):
            items.append({"kind": "paper_note", "path": str(p), "name": p.name})

# Build excerpts for agent
excerpts = []
for it in items[:25]:
    p = Path(it["path"])
    if p.suffix.lower() in {".md", ".txt"}:
        excerpts.append({
            **it,
            "excerpt": read_excerpt(p, 6000),
        })
    else:
        excerpts.append({**it, "excerpt": ""})

out = {
    "weekLabel": week_label,
    "direction": direction,
    "directionLabel": dir_info.get("label", direction),
    "scope": dir_info.get("scope", ""),
    "itemCount": len(items),
    "items": items,
    "excerpts": excerpts,
}
print(json.dumps(out, ensure_ascii=False, indent=2))
PY
