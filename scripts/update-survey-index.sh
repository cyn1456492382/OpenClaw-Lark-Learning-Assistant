#!/bin/bash
# 更新综述索引文件

DIR=$1
if [ -z "$DIR" ]; then
    echo "Usage: $0 <direction>"
    exit 1
fi

INDEX_FILE="surveys/index.md"
IDEAS_INDEX_FILE="ideas/index.md"

# 创建或更新综述索引
if [ ! -f "$INDEX_FILE" ]; then
    echo "# 视觉模型领域综述索引" > "$INDEX_FILE"
    echo "" >> "$INDEX_FILE"
fi

# 创建或更新想法索引
if [ ! -f "$IDEAS_INDEX_FILE" ]; then
    echo "# 视觉模型领域创新 Idea 索引" > "$IDEAS_INDEX_FILE"
    echo "" >> "$IDEAS_INDEX_FILE"
fi

# 获取最新的综述文件
LATEST_SURVEY=$(find surveys -name "${DIR}-*.md" -type f | sort -r | head -1)
LATEST_IDEAS=$(find ideas -name "${DIR}-*.md" -type f | sort -r | head -1)

if [ -n "$LATEST_SURVEY" ]; then
    SURVEY_NAME=$(basename "$LATEST_SURVEY")
    SURVEY_TITLE=$(head -1 "$LATEST_SURVEY" | sed 's/^# //')
    echo "- [$SURVEY_TITLE]($LATEST_SURVEY)" >> "$INDEX_FILE"
fi

if [ -n "$LATEST_IDEAS" ]; then
    IDEAS_NAME=$(basename "$LATEST_IDEAS")
    IDEAS_TITLE=$(head -1 "$LATEST_IDEAS" | sed 's/^# //')
    echo "- [$IDEAS_TITLE]($LATEST_IDEAS)" >> "$IDEAS_INDEX_FILE"
fi

echo "索引更新完成"
