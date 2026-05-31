#!/usr/bin/env bash
# Build JSON context for weekly learning plan (weak points + planning inputs).
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
MANIFEST="$("$WS/scripts/collect-weekly-materials.sh" 2>/dev/null)" || MANIFEST='{"items":[],"total":0}'

python3 - "$WS" "$MANIFEST" <<'PY'
import json, sys, re
from pathlib import Path
from datetime import datetime, timedelta

ws, manifest_raw = sys.argv[1], sys.argv[2]
manifest = json.loads(manifest_raw)

today = datetime.strptime(
    __import__("subprocess").check_output(["date", "+%Y-%m-%d"], text=True).strip(),
    "%Y-%m-%d",
)
start = today - timedelta(days=today.weekday())
iso_year, iso_week, _ = start.isocalendar()
week_label = f"{iso_year}-W{iso_week:02d}"
week_start = start.strftime("%Y-%m-%d")
week_end = (start + timedelta(days=6)).strftime("%Y-%m-%d")

# Next week label
next_start = start + timedelta(days=7)
ny, nw, _ = next_start.isocalendar()
next_week_label = f"{ny}-W{nw:02d}"
next_week_start = next_start.strftime("%Y-%m-%d")
next_week_end = (next_start + timedelta(days=6)).strftime("%Y-%m-%d")

def read_text(path: Path, limit=12000) -> str:
    try:
        t = path.read_text(encoding="utf-8", errors="replace")
        return t[:limit] if len(t) > limit else t
    except OSError:
        return ""

review_path = Path(ws) / "reviews" / f"{week_label}.md"
review_feishu = Path(ws) / "reviews" / f"{week_label}-feishu.md"
review_text = ""
if review_path.exists():
    review_text = read_text(review_path)
elif review_feishu.exists():
    review_text = read_text(review_feishu)

# Extract sections from review markdown (heuristic)
sections = {}
for key, pattern in [
    ("confusions", r"\*\*易混\s*/\s*易错\*\*\s*\n(.*?)(?=\n---|\n\*\*自测|\Z)"),
    ("self_test", r"\*\*自测[^*]*\*\*\s*\n(.*?)(?=\n---|\n\*\*下周|\Z)"),
    ("next_hints", r"\*\*下周建议\*\*\s*\n(.*?)(?=\n---|\Z)"),
    ("themes", r"\*\*知识主线[^*]*\*\*\s*\n(.*?)(?=\n---|\n\*\*分模块|\Z)"),
]:
    m = re.search(pattern, review_text, re.S)
    if m:
        sections[key] = m.group(1).strip()

# Prior reviews (last 2 weeks) for recurring weak points
prior_reviews = []
reviews_dir = Path(ws) / "reviews"
if reviews_dir.exists():
    files = sorted(reviews_dir.glob("20*.md"), reverse=True)
    for p in files:
        if p.name.endswith("-feishu.md") or p.name == "index.md":
            continue
        if week_label in p.name:
            continue
        prior_reviews.append({"file": p.name, "excerpt": read_text(p, 2000)})
        if len(prior_reviews) >= 2:
            break

# Exercise notes full text
exercise_texts = []
for it in manifest.get("items", []):
    if it.get("kind") == "exercise":
        exercise_texts.append({"path": it["path"], "content": read_text(Path(it["path"]), 8000)})

out = {
    "weekLabel": week_label,
    "weekStart": week_start,
    "weekEnd": week_end,
    "nextWeekLabel": next_week_label,
    "nextWeekStart": next_week_start,
    "nextWeekEnd": next_week_end,
    "hasReview": bool(review_text.strip()),
    "reviewPath": str(review_path) if review_path.exists() else str(review_feishu) if review_feishu.exists() else "",
    "reviewSections": sections,
    "reviewFullLength": len(review_text),
    "manifestSummary": {
        "total": manifest.get("total", 0),
        "counts": manifest.get("counts", {}),
    },
    "manifestItems": manifest.get("items", []),
    "priorReviews": prior_reviews,
    "exerciseNotes": exercise_texts,
}

print(json.dumps(out, ensure_ascii=False, indent=2))
PY
