#!/usr/bin/env python3
"""Paper Survey & Idea Generator — 批量提取论文 PDF 并生成对比综述。

Usage:
  python3 survey.py --papers '[{"path":"/tmp/a.pdf","name":"论文A"},{"path":"/tmp/b.pdf","name":"论文B"}]'
"""

import argparse, json, os, re, sys


# ── PDF 文本提取 ─────────────────────────────────────────────────

def extract_pdf_text(filepath: str) -> str:
    """尝试多种后端提取 PDF 文本，返回全部文字。"""
    # 优先 PyPDF2
    try:
        from PyPDF2 import PdfReader
        reader = PdfReader(filepath)
        return "\n".join(
            page.extract_text() or "" for page in reader.pages
        )
    except ImportError:
        pass
    except Exception as e:
        print(f"[warn] PyPDF2 failed for {filepath}: {e}", file=sys.stderr)

    # 其次 pdfplumber
    try:
        import pdfplumber
        text = ""
        with pdfplumber.open(filepath) as pdf:
            for page in pdf.pages:
                t = page.extract_text()
                if t:
                    text += t + "\n"
        return text
    except ImportError:
        pass
    except Exception as e:
        print(f"[warn] pdfplumber failed for {filepath}: {e}", file=sys.stderr)

    # 最后 pdftotext 命令行
    try:
        import subprocess
        result = subprocess.run(
            ["pdftotext", "-layout", filepath, "-"],
            capture_output=True, text=True, timeout=30
        )
        if result.returncode == 0:
            return result.stdout
    except Exception:
        pass

    return ""


# ── 分段提取 ─────────────────────────────────────────────────────

def extract_sections(full_text: str) -> dict:
    """从全文提取 Abstract 和 Introduction 部分。"""
    abstract = ""
    intro = ""

    # 尝试匹配 Abstract 段落
    abs_patterns = [
        r"(?i)abstract[:\-—]*\s*\n+(.*?)(?:\n\s*(?:1\.?\s+)?introduction|\n\s*(?:keywords|index terms))",
        r"(?i)abstract[:\-—]*\s*(.{200,2000}?)(?:\n\s*\n\s*[A-Z][a-z])",
    ]
    for pat in abs_patterns:
        m = re.search(pat, full_text, re.DOTALL)
        if m:
            abstract = m.group(1).strip()[:2000]
            break
    if not abstract:
        # Fallback: 取前 1500 字符作为摘要
        abstract = full_text[:1500].strip()

    # 尝试匹配 Introduction 段落
    intro_patterns = [
        r"(?i)(?:1\.?\s*)?introduction[:\-—]*\s*\n+(.*?)(?:\n\s*(?:2\.?\s+|related work|background|method|approach|system))",
        r"(?i)introduction[:\-—]*\s*(.{500,5000}?)(?:\n\s*\n\s*[IVX]+\b|\n\s*\n\s*\d+\.\s+[A-Z])",
    ]
    for pat in intro_patterns:
        m = re.search(pat, full_text, re.DOTALL)
        if m:
            intro = m.group(1).strip()[:3000]
            break
    if not intro:
        intro = full_text[1500:4500].strip()

    return {"abstract": abstract, "introduction": intro}


# ── 主逻辑 ───────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(description="Paper Survey & Idea Generator")
    parser.add_argument("--papers", required=True,
                        help='JSON 数组: [{"path":"...","name":"..."}, ...]')
    args = parser.parse_args()

    try:
        paper_list = json.loads(args.papers)
    except json.JSONDecodeError as e:
        print(json.dumps({"status": "error", "message": f"papers 参数 JSON 解析失败: {e}"}))
        sys.exit(1)

    if not isinstance(paper_list, list) or len(paper_list) < 2:
        print(json.dumps({"status": "error", "message": "至少需要 2 篇论文进行对比"}))
        sys.exit(1)

    # ── 提取每篇论文 ──
    papers_data = []
    for item in paper_list:
        path = item.get("path", "")
        name = item.get("name", os.path.basename(path))
        if not os.path.isfile(path):
            papers_data.append({
                "name": name, "path": path,
                "error": f"文件不存在: {path}",
                "abstract": "", "introduction": ""
            })
            continue
        full_text = extract_pdf_text(path)
        if not full_text.strip():
            papers_data.append({
                "name": name, "path": path,
                "error": "无法提取文本（请安装 PyPDF2 或 pdftotext）",
                "abstract": "", "introduction": ""
            })
            continue
        sections = extract_sections(full_text)
        papers_data.append({
            "name": name, "path": path,
            "abstract": sections["abstract"],
            "introduction": sections["introduction"],
        })

    # ── 构建 Markdown 对比表格 ──
    table_header = "| 论文名称 | 核心方法 | 解决痛点 | 实验局限性 |\n|----------|----------|----------|------------|\n"
    table_rows = ""
    for p in papers_data:
        err = p.get("error", "")
        if err:
            table_rows += f"| {p['name']} | *提取失败: {err}* | - | - |\n"
        else:
            # 截断长文本用于表格展示
            abstract_short = p["abstract"][:200].replace("\n", " ").replace("|", "/")
            intro_short = p["introduction"][:200].replace("\n", " ").replace("|", "/")
            table_rows += f"| {p['name']} | {abstract_short} | {intro_short} | *待模型分析* |\n"

    comparison_table = table_header + table_rows

    # ── 构建输出 ──
    output = {
        "status": "ok",
        "papers": papers_data,
        "comparison_table_md": comparison_table,
        "instruction": (
            "请根据以上论文的 Abstract 和 Introduction，完成以下任务：\n\n"
            "## 任务 1：完善对比表格\n"
            "填写【实验局限性】列，分析每篇论文实验设计的不足（数据集规模、基线选择、消融实验缺失等）。\n\n"
            "## 任务 2：生成 2 个创新研究 Idea\n"
            "规则：将不同论文的局限性进行交叉组合，生成创新的研究点。\n"
            "例如：将论文A的轻量级架构思路应用到论文B的视频编辑场景中。\n\n"
            "每个 Idea 输出格式：\n"
            "- **标题**：简洁命名\n"
            "- **动机**：结合了哪些论文的哪些局限\n"
            "- **方法概要**：具体技术路线\n"
            "- **预期收益**：可量化的改进指标\n\n"
            "## 任务 3：综述小结\n"
            "用一段话总结该领域的研究现状和未来趋势（200 字以内）。"
        ),
    }
    print(json.dumps(output, ensure_ascii=False))


if __name__ == "__main__":
    main()
