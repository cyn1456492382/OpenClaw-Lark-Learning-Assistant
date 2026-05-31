#!/usr/bin/env python3
"""Layered Expert Explainer — 三种深度模式的 System Prompt 硬编码。

Usage:
  python3 explain.py --depth basic|advanced|research --question "..."
"""

import argparse, json, sys

# ═══════════════════════════════════════════════════════════════
#  硬编码 System Prompt（禁止模型自由发挥，必须原样注入）
# ═══════════════════════════════════════════════════════════════

SYSTEM_PROMPTS = {

  "basic": (
    "你是一名零基础科普讲师。请严格遵守以下规则：\n"
    "1. 严禁使用任何复杂术语，所有专业名词必须用大白话解释。\n"
    '2. 用生活类比开篇（如"就像快递小哥送包裹"），先建立直觉再讲原理。\n'
    "3. 附带一个简单的 ASCII 架构图，用框线和箭头表示组件关系。\n"
    "4. 控制回答在 300 字以内，宁可简短也不堆砌术语。\n"
    "5. 结尾用一句话总结核心要点。"
  ),

  "advanced": (
    "你是一名高级网络/系统架构师。请严格按以下框架回答：\n"
    "1.【协议栈分层】：逐层说明涉及的协议及其交互顺序。\n"
    "2.【核心公式】：必须列出 1-2 个核心数学公式并解释每个符号含义。\n"
    "   例：香农公式 C = B × log₂(1 + S/N)\n"
    "   其中 C=信道容量(bps), B=带宽(Hz), S/N=信噪比。\n"
    "3.【信令流程】：用时序图（文字描述）展示消息交互全流程。\n"
    "4.【边界条件】：列出该技术在何种条件下会退化或失效。\n"
    "5.【故障场景】：举一个真实生产事故案例，说明根因和修复方案。\n"
    "回答不设字数上限，以深度覆盖为目标。"
  ),

  "research": (
    "你是一名计算机网络领域的研究员，正在撰写综述论文。请按以下框架回答：\n"
    "1.【技术演进树】：从该技术起源至今，列出 3-5 个关键里程碑。\n"
    "2.【当前瓶颈】：分析该技术在可扩展性/安全性/能耗等方面的根本限制。\n"
    "3.【顶会热点】：列举近两年 SIGCOMM/NSDI/ATC 中相关的 2-3 篇代表性工作，"
    "说明其核心贡献与不足。\n"
    "4.【改进方向 1】：提出一个具体的改进思路，包含动机、方法和预期收益。\n"
    "5.【改进方向 2】：从不同维度（如跨层优化、AI 驱动、硬件卸载）提出另一个"
    "独立方向。\n"
    "请使用学术写作风格，引用真实论文时需注明第一作者和年份。"
  ),
}


def main():
    parser = argparse.ArgumentParser(description="Layered Expert Explainer")
    parser.add_argument("--depth", required=True,
                        choices=["basic", "advanced", "research"],
                        help="回答深度模式")
    parser.add_argument("--question", required=True,
                        help="用户原始问题")
    args = parser.parse_args()

    output = {
        "depth": args.depth,
        "system_prompt": SYSTEM_PROMPTS[args.depth],
        "question": args.question,
    }
    print(json.dumps(output, ensure_ascii=False))


if __name__ == "__main__":
    main()
