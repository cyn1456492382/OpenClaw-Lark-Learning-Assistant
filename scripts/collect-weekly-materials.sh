#!/usr/bin/env bash
# Emit JSON manifest of learning materials for weekly-knowledge-review.
# Rule update: scan the whole workspace for matching files, not only notes/*.
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/weekly-review.json"
TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"

export TZ="$TZ_NAME"
# Monday 00:00:00 of current week
WEEK_START="$(date -d 'last monday' +%Y-%m-%d 2>/dev/null || date -v-monday +%Y-%m-%d)"
# If today is Monday, last monday might be wrong on some systems — use Python
read -r WEEK_START WEEK_END WEEK_LABEL <<< "$(python3 <<PY
from datetime import datetime, timedelta
import os, json
tz = os.environ.get("TZ", "Asia/Shanghai")
# Use local date from date command for consistency
import subprocess
today = subprocess.check_output(["date", "+%Y-%m-%d"], text=True).strip()
dt = datetime.strptime(today, "%Y-%m-%d")
start = dt - timedelta(days=dt.weekday())
end = start + timedelta(days=6)
iso_year, iso_week, _ = start.isocalendar()
print(start.strftime("%Y-%m-%d"), end.strftime("%Y-%m-%d"), f"{iso_year}-W{iso_week:02d}")
PY
)"

python3 - "$WS" "$CONFIG" "$WEEK_START" "$WEEK_END" "$WEEK_LABEL" <<'PY'
import json, os, sys
from pathlib import Path
from datetime import datetime
import re

ws, config_path, week_start, week_end, week_label = sys.argv[1:6]
cfg = json.load(open(config_path))
sources = cfg.get("sources", {})
start_dt = datetime.strptime(week_start, "%Y-%m-%d")
end_dt = datetime.strptime(week_end, "%Y-%m-%d").replace(hour=23, minute=59, second=59)

EXTS = {".md", ".txt", ".pdf", ".pptx", ".ppt", ".xlsx", ".docx", ".json"}
EXCLUDE_DIRS = {
    ".git", ".cursor", "node_modules", "__pycache__",
    "reviews", "plans", "surveys", "digests",
}
DATE_RE = re.compile(r"(20\d{2})[-_](\d{2})[-_](\d{2})")

def in_week(p: Path) -> bool:
    try:
        m = datetime.fromtimestamp(p.stat().st_mtime)
    except OSError:
        return False
    return start_dt <= m <= end_dt

def parse_date_from_name(name: str):
    m = DATE_RE.search(name)
    if not m:
        return None
    try:
        return datetime(int(m.group(1)), int(m.group(2)), int(m.group(3)))
    except ValueError:
        return None

def in_week_by_name(p: Path) -> bool:
    dt = parse_date_from_name(p.name)
    if not dt:
        return False
    return start_dt.date() <= dt.date() <= end_dt.date()

def classify_by_rules(rel_posix: str, name_lower: str, suffix: str):
    # PPT / slides
    if (
        suffix in {".ppt", ".pptx"}
        or "/ppt/" in rel_posix
        or "slide" in name_lower
        or "课件" in name_lower
    ):
        return "ppt"
    # Exercises / problem sets
    if (
        "/exercise" in rel_posix
        or "exercise" in name_lower
        or "习题" in name_lower
        or "练习" in name_lower
        or "作业" in name_lower
        or "题库" in name_lower
        or "刷题" in name_lower
    ):
        return "exercise"
    # Paper notes / reading notes
    if (
        "/paper" in rel_posix
        or "paper" in name_lower
        or "论文" in name_lower
    ):
        return "paper_note"
    return None

def latest_candidates_anytime(kind: str, limit: int = 2):
    pool = []
    for p in Path(ws).rglob("*"):
        if not p.is_file():
            continue
        if p.suffix.lower() not in EXTS:
            continue
        rel = p.relative_to(ws)
        rel_posix = "/" + rel.as_posix().lower()
        if any(f"/{d.lower()}/" in rel_posix for d in EXCLUDE_DIRS):
            continue
        if p.name.startswith(".") or "feishu" in p.name.lower():
            continue
        k = classify_by_rules(rel_posix, p.name.lower(), p.suffix.lower())
        if k != kind:
            continue
        try:
            ts = p.stat().st_mtime
        except OSError:
            continue
        pool.append((ts, p))
    pool.sort(key=lambda x: x[0], reverse=True)
    return [p for _, p in pool[:limit]]

def item_dict(p: Path, kind: str, by_name=False):
    try:
        mtime = datetime.fromtimestamp(p.stat().st_mtime).strftime("%Y-%m-%d")
        size = p.stat().st_size
    except OSError:
        mtime = ""
        size = 0
    obj = {
        "kind": kind,
        "path": str(p),
        "name": p.name,
        "mtime": mtime,
        "size": size,
    }
    if by_name:
        obj["match"] = "filename-date"
    return obj

def scan_dir(rel: str, kind: str):
    base = Path(ws) / rel
    items = []
    if not base.exists():
        return items
    for p in sorted(base.rglob("*")):
        if not p.is_file() or p.suffix.lower() not in EXTS:
            continue
        if p.name.startswith(".") or "feishu" in p.name and kind != "auto":
            continue
        if in_week(p):
            items.append(item_dict(p, kind))
        elif in_week_by_name(p):
            items.append(item_dict(p, kind, by_name=True))
    return items

manifest = {
    "weekLabel": week_label,
    "weekStart": week_start,
    "weekEnd": week_end,
    "timezone": cfg.get("timezone", "Asia/Shanghai"),
    "items": [],
}

# 1) Configured directories (highest confidence)
for rel, kind in [
    (sources.get("pptNotesDir", "notes/ppt"), "ppt"),
    (sources.get("paperNotesDir", "notes/papers"), "paper_note"),
    (sources.get("exerciseDir", "notes/exercises"), "exercise"),
]:
    manifest["items"].extend(scan_dir(rel, kind))

# 2) Whole-workspace scan (user requested): pick qualifying files anywhere
seen_paths = {it["path"] for it in manifest["items"]}
for p in Path(ws).rglob("*"):
    if not p.is_file():
        continue
    if p.suffix.lower() not in EXTS:
        continue
    rel = p.relative_to(ws)
    rel_posix = "/" + rel.as_posix().lower()
    if any(f"/{d.lower()}/" in rel_posix for d in EXCLUDE_DIRS):
        continue
    if p.name.startswith(".") or "feishu" in p.name.lower():
        continue

    kind = classify_by_rules(rel_posix, p.name.lower(), p.suffix.lower())
    if not kind:
        continue

    # only include this week by mtime or filename date
    if not in_week(p) and not in_week_by_name(p):
        continue
    if str(p) in seen_paths:
        continue

    obj = item_dict(p, kind, by_name=(not in_week(p) and in_week_by_name(p)))
    if "/papers/" in rel_posix and kind == "paper_note":
        obj["kind"] = "daily_paper_digest"
    manifest["items"].append(obj)
    seen_paths.add(str(p))

auto = sources.get("autoInclude", {})
if auto.get("dailyPapers"):
    for p in Path(ws, auto["dailyPapers"]).glob("*.md"):
        if p.name == "index.md" or "-feishu" in p.name:
            continue
        if in_week(p) or in_week_by_name(p):
            if str(p) in seen_paths:
                continue
            manifest["items"].append(item_dict(p, "daily_paper_digest", by_name=(not in_week(p) and in_week_by_name(p))))
            seen_paths.add(str(p))

tmp = auto.get("tmpOpenclawDownloads")
if tmp and Path(tmp).exists():
    for p in Path(tmp).rglob("*"):
        if p.is_file() and p.suffix.lower() in EXTS and (in_week(p) or in_week_by_name(p)):
            if str(p) in seen_paths:
                continue
            obj = item_dict(p, "ppt_download", by_name=(not in_week(p) and in_week_by_name(p)))
            obj["note"] = "临时目录，建议归档到 notes/ppt/"
            manifest["items"].append(obj)
            seen_paths.add(str(p))

by_kind = {}
for it in manifest["items"]:
    by_kind[it["kind"]] = by_kind.get(it["kind"], 0) + 1

# 3) Fallback: if a kind has 0 this week but files exist in workspace,
# include latest files to avoid misleading "0 materials".
for required_kind in ("ppt", "paper_note", "exercise"):
    if by_kind.get(required_kind, 0) > 0:
        continue
    for p in latest_candidates_anytime(required_kind, limit=2):
        if str(p) in seen_paths:
            continue
        obj = item_dict(p, required_kind, by_name=False)
        obj["match"] = "fallback-latest"
        obj["note"] = "本周新增不足，补充最近同类文件"
        manifest["items"].append(obj)
        seen_paths.add(str(p))
        by_kind[required_kind] = by_kind.get(required_kind, 0) + 1

manifest["counts"] = by_kind
manifest["total"] = len(manifest["items"])

print(json.dumps(manifest, ensure_ascii=False, indent=2))
PY
