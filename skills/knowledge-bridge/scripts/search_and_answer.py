#!/usr/bin/env python3
"""Knowledge Bridge — 检索本地文件与飞书知识库，拼接上下文后输出。

Usage:
  python3 search_and_answer.py --query "网络切片" [--source local|feishu-wiki|both]

Env:
  FEISHU_APP_ID      - 飞书 App ID（feishu-wiki 模式需要）
  FEISHU_APP_SECRET  - 飞书 App Secret（feishu-wiki 模式需要）
"""

import argparse, json, os, sys
import urllib.request, urllib.error

BASE_URL = "https://open.feishu.cn"
LOCAL_SEARCH_DIR = "/tmp/openclaw"


# ── 本地文件检索 ────────────────────────────────────────────────

def search_local(query: str) -> list:
    hits = []
    keywords = query.lower().split()
    if not os.path.isdir(LOCAL_SEARCH_DIR):
        return hits

    for root, dirs, files in os.walk(LOCAL_SEARCH_DIR):
        for fname in files:
            if not fname.lower().endswith((".txt", ".md", ".csv", ".json", ".log")):
                continue
            fpath = os.path.join(root, fname)
            try:
                with open(fpath, "r", encoding="utf-8", errors="ignore") as f:
                    lines = f.readlines()
            except Exception:
                continue

            for i, line in enumerate(lines):
                lower = line.lower()
                if any(kw in lower for kw in keywords):
                    ctx_start = max(0, i - 2)
                    ctx_end = min(len(lines), i + 3)
                    ctx_lines = lines[ctx_start:ctx_end]
                    hits.append({
                        "file": fpath,
                        "line_range": f"{ctx_start+1}-{ctx_end}",
                        "snippet": "".join(ctx_lines).strip()[:800],
                    })
                    if len(hits) >= 20:
                        break
            if len(hits) >= 20:
                break
    return hits


# ── 飞书 Wiki 检索 ──────────────────────────────────────────────

def _feishu_request(method: str, path: str, token: str, body: dict = None) -> dict:
    """调用飞书 Open API，返回 JSON。"""
    url = BASE_URL + path
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json; charset=utf-8",
    }
    data = json.dumps(body).encode("utf-8") if body else None
    req = urllib.request.Request(url, data=data, headers=headers, method=method)

    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            result = json.loads(resp.read().decode("utf-8"))
            if result.get("code", -1) != 0:
                raise Exception(f"飞书 API 错误: {result.get('code')} - {result.get('msg', '')}")
            return result
    except urllib.error.HTTPError as e:
        body_text = e.read().decode("utf-8", errors="ignore")
        raise Exception(f"飞书 HTTP {e.code}: {body_text[:300]}")


def _get_tenant_token(app_id: str, app_secret: str) -> str:
    """获取 tenant_access_token（与 download.js 完全相同的认证流程）。"""
    result = _feishu_request(
        "POST",
        "/open-apis/auth/v3/tenant_access_token/internal",
        "",  # no token yet
        {"app_id": app_id, "app_secret": app_secret},
    )
    return result["tenant_access_token"]


def search_feishu_wiki(query: str) -> list:
    """调用飞书知识库搜索接口，返回命中列表。"""
    app_id = os.environ.get("FEISHU_APP_ID")
    app_secret = os.environ.get("FEISHU_APP_SECRET")
    if not app_id or not app_secret:
        return [{"source": "warning", "snippet": "FEISHU_APP_ID/FEISHU_APP_SECRET 未设置，跳过飞书 Wiki 检索"}]

    token = _get_tenant_token(app_id, app_secret)

    # 飞书 Wiki 搜索 API
    result = _feishu_request(
        "POST",
        "/open-apis/wiki/v2/search",
        token,
        {"query": query, "page_size": 10},
    )

    hits = []
    items = result.get("data", {}).get("items", [])
    for item in items:
        title = item.get("title", "无标题")
        snippet = item.get("body", "") or item.get("description", "") or ""
        # 截断正文
        if len(snippet) > 800:
            snippet = snippet[:800] + "..."
        url = item.get("url", "")
        node_id = item.get("node_id", "") or item.get("id", "")
        obj_type = item.get("obj_type", "wiki_page")

        hits.append({
            "source": f"feishu-wiki:{node_id}",
            "snippet": f"【{obj_type}】{title}\n{snippet}" + (f"\n链接: {url}" if url else ""),
        })
    return hits


# ── 主逻辑 ───────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(description="Knowledge Bridge Search")
    parser.add_argument("--query", required=True, help="用户问题或关键词")
    parser.add_argument("--source", default="both",
                        choices=["local", "feishu-wiki", "both"],
                        help="检索来源")
    args = parser.parse_args()

    sources = []
    context_parts = []

    if args.source in ("local", "both"):
        for h in search_local(args.query):
            sources.append(f"{h['file']}:{h['line_range']}")
            context_parts.append(f"[来源: {h['file']} L{h['line_range']}]\n{h['snippet']}")

    if args.source in ("feishu-wiki", "both"):
        try:
            for h in search_feishu_wiki(args.query):
                sources.append(h.get("source", "feishu-wiki"))
                context_parts.append(f"[来源: {h.get('source', 'feishu-wiki')}]\n{h.get('snippet', '')}")
        except Exception as e:
            context_parts.append(f"[飞书 Wiki 检索失败: {e}]")

    output = {
        "status": "ok",
        "sources": sources,
        "context": "\n\n---\n\n".join(context_parts) if context_parts else "(未检索到相关内容)",
        "question": args.query,
    }
    print(json.dumps(output, ensure_ascii=False))


if __name__ == "__main__":
    main()
