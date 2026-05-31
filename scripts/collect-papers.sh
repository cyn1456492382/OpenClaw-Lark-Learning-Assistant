#!/usr/bin/env bash
# Collect arXiv papers (JSONL). Excludes recent picks; sorts by date + relevance.
set -euo pipefail

CONFIG="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}/config/paper-daily.json"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIRECTION="${1:-$("$SCRIPT_DIR/paper-direction-today.sh")}"

EXCLUDE_DAYS="$(python3 -c "import json; c=json.load(open('$CONFIG')); print(c.get('quality',{}).get('excludeArxivDays',14))")"
EXCLUDE_FILE="${TMPDIR:-/tmp}/paper-recent-ids.txt"
"$SCRIPT_DIR/paper-recent-ids.sh" "$EXCLUDE_DAYS" >"$EXCLUDE_FILE" 2>/dev/null || true

UA="openclaw-paper-daily/2.0"
export DIGEST_DATE="$(TZ="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")" date +%Y-%m-%d)"
export EXCLUDE_FILE
export EXCLUDE_DAYS
export OPENCLAW_WORKSPACE="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"

python3 - "$CONFIG" "$DIRECTION" <<'PY'
import json, os, sys, time, xml.etree.ElementTree as ET, urllib.request
from datetime import datetime, timedelta

config_path, direction = sys.argv[1], sys.argv[2]
cfg = json.load(open(config_path))
info = cfg["directions"][direction]
cats = info.get("arxivCategories", [])
keywords = [k.lower() for k in info.get("keywords", [])]
max_age = int(cfg.get("quality", {}).get("maxPublishedDays", 10))
exclude_days = int(os.environ.get("EXCLUDE_DAYS", "14"))
today = datetime.strptime(os.environ["DIGEST_DATE"], "%Y-%m-%d").date()
min_pub = today - timedelta(days=max_age)

exclude = set()
ef = os.environ.get("EXCLUDE_FILE", "")
if ef and os.path.isfile(ef):
    exclude = {ln.strip() for ln in open(ef) if ln.strip()}

ns = {"a": "http://www.w3.org/2005/Atom"}

def score_entry(title, summary, cats_list):
    text = (title + " " + summary + " " + " ".join(cats_list)).lower()
    return sum(1 for k in keywords if k in text)

def fetch_cat(cat):
    url = (
        f"https://export.arxiv.org/api/query?search_query=cat:{cat}"
        f"&sortBy=submittedDate&sortOrder=descending&max_results=25"
    )
    for attempt in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "openclaw-paper-daily/2.0"})
            with urllib.request.urlopen(req, timeout=35) as resp:
                return resp.read().decode("utf-8", errors="replace")
        except Exception as e:
            if "429" in str(e) and attempt < 3:
                time.sleep(6 * (attempt + 1))
                continue
            return None
    return None

entries = []
seen_ids = set()

for cat in cats:
    raw = fetch_cat(cat)
    if not raw:
        continue
    time.sleep(3)
    try:
        root = ET.fromstring(raw)
    except ET.ParseError:
        continue
    for entry in root.findall("a:entry", ns):
        title = (entry.findtext("a:title", default="", namespaces=ns) or "").replace("\n", " ").strip()
        aid = entry.find("a:id", ns)
        url_abs = aid.text.strip() if aid is not None and aid.text else ""
        if not title or not url_abs:
            continue
        arxiv_id = url_abs.rstrip("/").split("/")[-1]
        if arxiv_id in seen_ids:
            continue
        seen_ids.add(arxiv_id)
        summary = (entry.findtext("a:summary", default="", namespaces=ns) or "").replace("\n", " ")[:1200]
        published = entry.findtext("a:published", default="", namespaces=ns) or ""
        pub_day = published[:10]
        if pub_day:
            try:
                if datetime.strptime(pub_day, "%Y-%m-%d").date() < min_pub:
                    continue
            except ValueError:
                pass
        cats_el = [c.get("term", "") for c in entry.findall("a:category", ns)]
        kw = score_entry(title, summary, cats_el)
        pub_ord = int(pub_day.replace("-", "")) if pub_day else 0
        entries.append({
            "date": os.environ["DIGEST_DATE"],
            "direction": direction,
            "directionLabel": info.get("label", direction),
            "arxivId": arxiv_id,
            "title": title,
            "url": url_abs,
            "abstract": summary,
            "published": pub_day,
            "categories": cats_el,
            "keywordScore": kw,
            "pubOrd": pub_ord,
            "excluded": arxiv_id in exclude,
        })

# 优先：未在 exclude 列表；按发布日期、关键词分排序
fresh = [e for e in entries if not e["excluded"]]
fresh.sort(key=lambda e: (e["pubOrd"], e["keywordScore"]), reverse=True)

if len(fresh) < 5:
    # 池子不足时放宽到 7 天内未推荐过的（仍排除近 3 天已推）
    short_exclude = set()
    import subprocess
    ws = os.environ.get("OPENCLAW_WORKSPACE", "/root/.openclaw/workspace")
    script = os.path.join(ws, "scripts", "paper-recent-ids.sh")
    if os.path.isfile(script):
        out = subprocess.check_output(["bash", script, "3"], text=True)
        short_exclude = {ln.strip() for ln in out.splitlines() if ln.strip()}
    fallback = [e for e in entries if e["arxivId"] not in short_exclude and e not in fresh]
    fallback.sort(key=lambda e: (e["pubOrd"], e["keywordScore"]), reverse=True)
    seen_f = {e["arxivId"] for e in fresh}
    for e in fallback:
        if e["arxivId"] not in seen_f:
            fresh.append(e)
            seen_f.add(e["arxivId"])
        if len(fresh) >= 8:
            break

for e in fresh[:20]:
    e.pop("pubOrd", None)
    e.pop("excluded", None)
    print(json.dumps(e, ensure_ascii=False))
PY
