#!/usr/bin/env bash
# Build full + split push files for Feishu (survey + ideas).
# Usage: build-survey-push-files.sh <direction> <week_label>
# Example: build-survey-push-files.sh vision 2026-W21
set -euo pipefail

WS="${OPENCLAW_WORKSPACE:-/root/.openclaw/workspace}"
DIR="${1:?direction}"
WEEK="${2:?week_label}"

SURVEY="$WS/surveys/${DIR}-${WEEK}.md"
IDEAS="$WS/ideas/${DIR}-${WEEK}.md"
FULL="$WS/surveys/${DIR}-${WEEK}-full.md"
P1="$WS/surveys/${DIR}-${WEEK}-push-part1.md"
P2="$WS/surveys/${DIR}-${WEEK}-push-part2.md"

[[ -f "$SURVEY" ]] || { echo "missing $SURVEY" >&2; exit 1; }
[[ -f "$IDEAS" ]] || { echo "missing $IDEAS" >&2; exit 1; }

{
  echo "#### 🔬 领域综述 & 科研 Idea（完整版）· ${DIR} · ${WEEK}"
  echo ""
  echo "---"
  echo ""
  echo "## 一、领域综述"
  echo ""
  cat "$SURVEY"
  echo ""
  echo "---"
  echo ""
  echo "## 二、科研创新 Idea"
  echo ""
  cat "$IDEAS"
} > "$FULL"

{
  echo "【1/2】领域综述（完整版）· ${DIR} · ${WEEK}"
  echo ""
  cat "$SURVEY"
} > "$P1"

{
  echo "【2/2】科研创新 Idea（完整版）· ${DIR} · ${WEEK}"
  echo ""
  cat "$IDEAS"
} > "$P2"

cp -f "$FULL" "$WS/surveys/.latest-push-full.md"
cp -f "$P1" "$WS/surveys/.latest-push-part1.md"
cp -f "$P2" "$WS/surveys/.latest-push-part2.md"

echo "full=$FULL"
echo "part1=$P1"
echo "part2=$P2"
