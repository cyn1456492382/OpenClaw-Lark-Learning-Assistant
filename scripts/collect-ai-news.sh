#!/usr/bin/env bash
# Collect fresh AI news (JSONL). Filters: real URLs, recency, dedupe vs recent digests.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
CONFIG="$WS/config/ai-digest.json"
UA="openclaw-ai-digest/2.0"

TZ_NAME="$(python3 -c "import json; print(json.load(open('$CONFIG')).get('timezone','Asia/Shanghai'))")"
export DIGEST_DATE="$(TZ="$TZ_NAME" date +%Y-%m-%d)"
export DIGEST_MAX_AGE_HOURS="$(python3 -c "import json; c=json.load(open('$CONFIG')); print(c.get('quality',{}).get('maxItemAgeHours',72))")"
BASE_EXCLUDE_DAYS="$(python3 -c "import json; c=json.load(open('$CONFIG')); print(c.get('quality',{}).get('excludeUrlDays',5))")"
# 可被 repair 脚本覆盖：首次 0 条时放宽「近 N 天已用 URL」去重窗口
export DIGEST_EXCLUDE_DAYS="${DIGEST_EXCLUDE_DAYS_OVERRIDE:-$BASE_EXCLUDE_DAYS}"

EXCLUDE_FILE="${TMPDIR:-/tmp}/ai-recent-urls.txt"
"$SCRIPT_DIR/ai-recent-urls.sh" "$DIGEST_EXCLUDE_DAYS" >"$EXCLUDE_FILE" 2>/dev/null || true

RAW_JSONL="${TMPDIR:-/tmp}/ai-digest-raw-$$.jsonl"
: >"$RAW_JSONL"

fetch_body() {
  local url="$1"
  local out=""
  for attempt in 1 2 3; do
    out="$(curl -fsSL --max-time 25 -A "$UA" "$url" 2>/dev/null || true)"
    [[ -n "$out" ]] && { echo "$out"; return 0; }
    sleep $((attempt * 2))
  done
  return 1
}

# Hacker News — 按时间排序，仅近 72h
hn_json="$(fetch_body "https://hn.algolia.com/api/v1/search_by_date?tags=story&query=AI%20OR%20LLM%20OR%20GPT%20OR%20Claude%20OR%20Gemini%20OR%20Agent&hitsPerPage=20")" || true
if [[ -n "$hn_json" ]]; then
  DIGEST_JSON="$hn_json" python3 <<'PY' >>"$RAW_JSONL"
import json, os, time
from datetime import datetime, timezone

data = json.loads(os.environ["DIGEST_JSON"])
max_age_h = int(os.environ.get("DIGEST_MAX_AGE_HOURS", "72"))
cutoff = time.time() - max_age_h * 3600
date = os.environ["DIGEST_DATE"]

for hit in data.get("hits", []):
    title = (hit.get("title") or "").strip()
    if not title or len(title) < 8:
        continue
    created = hit.get("created_at_i") or 0
    if created and created < cutoff:
        continue
    url = (hit.get("url") or "").strip()
    if not url.startswith("http"):
        url = f"https://news.ycombinator.com/item?id={hit.get('objectID','')}"
    print(json.dumps({
        "date": date,
        "source": "Hacker News",
        "title": title,
        "url": url,
        "summary": (hit.get("story_text") or hit.get("comment_text") or "")[:500],
        "publishedAt": datetime.fromtimestamp(created, tz=timezone.utc).isoformat() if created else "",
        "sortKey": created or 0,
    }, ensure_ascii=False))
PY
fi

# arXiv — 近 3 天提交
for cat in cs.AI cs.CL cs.LG; do
  xml="$(fetch_body "https://export.arxiv.org/api/query?search_query=cat:${cat}&sortBy=submittedDate&sortOrder=descending&max_results=6")" || true
  [[ -z "$xml" ]] && continue
  DIGEST_XML="$xml" DIGEST_CAT="$cat" python3 <<'PY' >>"$RAW_JSONL"
import json, os, xml.etree.ElementTree as ET
from datetime import datetime, timedelta

ns = {"a": "http://www.w3.org/2005/Atom"}
root = ET.fromstring(os.environ["DIGEST_XML"])
date = os.environ["DIGEST_DATE"]
cat = os.environ["DIGEST_CAT"]
today = datetime.strptime(date, "%Y-%m-%d").date()
min_day = today - timedelta(days=3)

for entry in root.findall("a:entry", ns):
    title = (entry.findtext("a:title", default="", namespaces=ns) or "").replace("\n", " ").strip()
    link = entry.find("a:id", ns)
    url = link.text.strip() if link is not None and link.text else ""
    published = entry.findtext("a:published", default="", namespaces=ns) or ""
    pub_day = published[:10]
    if pub_day:
        try:
            if datetime.strptime(pub_day, "%Y-%m-%d").date() < min_day:
                continue
        except ValueError:
            pass
    summary = (entry.findtext("a:summary", default="", namespaces=ns) or "").replace("\n", " ")[:500]
    if title and url.startswith("http"):
        sort_key = int(pub_day.replace("-", "")) if pub_day else 0
        print(json.dumps({
            "date": date,
            "source": f"arXiv ({cat})",
            "title": title,
            "url": url,
            "summary": summary,
            "publishedAt": pub_day,
            "sortKey": sort_key,
        }, ensure_ascii=False))
PY
  sleep 2
done

# RSS
if [[ -f "$CONFIG" ]]; then
  while IFS= read -r feed; do
    [[ -z "$feed" ]] && continue
    rss_xml="$(fetch_body "$feed")" || true
    [[ -z "$rss_xml" ]] && continue
    DIGEST_XML="$rss_xml" DIGEST_FEED="$feed" python3 <<'PY' >>"$RAW_JSONL"
import json, os, xml.etree.ElementTree as ET
from email.utils import parsedate_to_datetime

feed = os.environ["DIGEST_FEED"]
date = os.environ["DIGEST_DATE"]
try:
    root = ET.fromstring(os.environ["DIGEST_XML"])
except ET.ParseError:
    raise SystemExit
items = root.findall(".//item") or root.findall(".//{http://www.w3.org/2005/Atom}entry")
for item in items[:6]:
    title_el = item.find("title") or item.find("{http://www.w3.org/2005/Atom}title")
    link_el = item.find("link") or item.find("{http://www.w3.org/2005/Atom}link")
    title = (title_el.text or "").strip() if title_el is not None else ""
    url = ""
    if link_el is not None:
        url = (link_el.text or link_el.get("href") or "").strip()
    pub = ""
    for tag in ("pubDate", "{http://www.w3.org/2005/Atom}published", "updated"):
        el = item.find(tag) or item.find(f"{{http://www.w3.org/2005/Atom}}{tag.split(':')[-1]}")
        if el is not None and (el.text or "").strip():
            pub = el.text.strip()
            break
    sort_key = 0
    if pub:
        try:
            sort_key = int(parsedate_to_datetime(pub).timestamp())
        except Exception:
            pass
    if title and url.startswith("http"):
        print(json.dumps({
            "date": date,
            "source": f"RSS",
            "title": title,
            "url": url,
            "summary": "",
            "publishedAt": pub[:32],
            "sortKey": sort_key,
        }, ensure_ascii=False))
PY
  done < <(python3 -c "import json; c=json.load(open('$CONFIG')); print('\n'.join(c.get('sources',{}).get('rss',[])))")
fi

# 过滤：真实 URL、去重、排除近 N 天已用链接，按时间排序输出
EXCLUDE_FILE="$EXCLUDE_FILE" python3 <<'PY' <"$RAW_JSONL"
import json, os, sys
from urllib.parse import urlparse, urlunparse

def norm(u):
    u = u.strip().rstrip(").,;]")
    p = urlparse(u)
    return urlunparse((p.scheme.lower(), p.netloc.lower(), p.path.rstrip("/"), "", "", ""))

exclude = set()
ef = os.environ.get("EXCLUDE_FILE", "")
if ef and os.path.isfile(ef):
    exclude = {ln.strip() for ln in open(ef) if ln.strip()}

seen = set()
items = []
for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    try:
        o = json.loads(line)
    except json.JSONDecodeError:
        continue
    url = (o.get("url") or "").strip()
    if url.startswith("http://"):
        url = "https://" + url[len("http://"):]
        o["url"] = url
    if not url.startswith("https://"):
        continue
    nu = norm(url)
    if nu in seen or nu in exclude:
        continue
    # 拒绝明显占位/示例链接
    if "example.com" in nu or "localhost" in nu:
        continue
    seen.add(nu)
    items.append(o)

items.sort(key=lambda x: x.get("sortKey") or 0, reverse=True)
for o in items[:20]:
    o.pop("sortKey", None)
    print(json.dumps(o, ensure_ascii=False))
PY

rm -f "$RAW_JSONL"
