#!/bin/bash
# pdf2archive.sh - PDF 转 Markdown 并存档到 readitlater
# 
# 功能：
# 1. 转换 PDF 为 Markdown
# 2. 使用 PDF 标题作为文件名
# 3. 复制 PDF 到 raw/pdf 文件夹
# 4. Git commit 和 push
#
# Usage: pdf2archive.sh <file.pdf>

set -e

# 配置
READITLATER_DIR=~/Obsidian/readitlater
RAW_PDF_DIR="$READITLATER_DIR/raw/pdf"
PDF2MD_SCRIPT=~/.openclaw/workspace/skills/pdf-to-markdown/scripts/script.sh

# 确保脚本可执行
if [ ! -x "$PDF2MD_SCRIPT" ]; then
    chmod +x "$PDF2MD_SCRIPT"
fi

# 检查参数
if [ $# -lt 1 ]; then
    echo "Usage: pdf2archive.sh <file.pdf>"
    exit 1
fi

PDF_FILE="$1"

# 检查文件是否存在
if [ ! -f "$PDF_FILE" ]; then
    echo "Error: File not found: $PDF_FILE"
    exit 1
fi

# 获取绝对路径
PDF_FILE="$(realpath "$PDF_FILE")"

# 创建目录
mkdir -p "$RAW_PDF_DIR"

# 获取 PDF 信息
echo "[1/5] 提取 PDF 元数据..."
PDF_INFO=$("$PDF2MD_SCRIPT" info "$PDF_FILE" 2>/dev/null || echo "")

# 尝试从 PDF 元数据获取标题
PDF_TITLE=$(echo "$PDF_INFO" | grep -i "Title:" | sed 's/Title: *//' | head -1)

# 如果没有标题，尝试从第一行文本获取
if [ -z "$PDF_TITLE" ]; then
    echo "[2/5] 从内容提取标题..."
    FIRST_LINES=$("$PDF2MD_SCRIPT" extract "$PDF_FILE" 2>/dev/null | head -20)
    # 尝试找第一个看起来像标题的行
    PDF_TITLE=$(echo "$FIRST_LINES" | grep -v "^$" | grep -v "^[0-9]" | head -1 | cut -c1-50)
fi

# 如果还是没有标题，使用文件名
if [ -z "$PDF_TITLE" ]; then
    PDF_TITLE=$(basename "$PDF_FILE" .pdf)
fi

# 清理标题作为文件名
SAFE_NAME=$(echo "$PDF_TITLE" | tr -d '[:cntrl:]' | tr -s ' ' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | head -c 80)
# 移除不允许的文件名字符
SAFE_NAME=$(echo "$SAFE_NAME" | sed 's/[\/\\:*?"<>|]//g')

MD_FILE="$READITLATER_DIR/${SAFE_NAME}.md"

echo "    标题: $PDF_TITLE"
echo "    输出: $MD_FILE"

# 转换 PDF
echo "[3/5] 转换 PDF 为 Markdown..."
"$PDF2MD_SCRIPT" convert "$PDF_FILE" 2>/dev/null || {
    echo "Error: PDF 转换失败"
    exit 1
}

# 获取转换后的文件
CONVERTED_MD=$(find ~/.pdf-to-markdown/output -name "*.md" -newer "$PDF_FILE" 2>/dev/null | head -1)
if [ -z "$CONVERTED_MD" ]; then
    # 回退到按文件名查找
    BASE_NAME=$(basename "$PDF_FILE" .pdf)
    CONVERTED_MD="$HOME/.pdf-to-markdown/output/${BASE_NAME}.md"
fi

if [ ! -f "$CONVERTED_MD" ]; then
    echo "Error: 找不到转换后的 Markdown 文件"
    exit 1
fi

# 添加 YAML front matter
echo "[4/5] 创建 Markdown 文件..."
cat > "$MD_FILE" << EOF
---
title: "$PDF_TITLE"
source: "$(basename "$PDF_FILE")"
date_saved: $(date +%Y-%m-%d)
tags: [pdf]
---

EOF

cat "$CONVERTED_MD" >> "$MD_FILE"

# 复制 PDF 到 raw/pdf
echo "[5/5] 存档并同步到 Git..."
cp "$PDF_FILE" "$RAW_PDF_DIR/$(basename "$PDF_FILE")"

# Git 操作
cd "$READITLATER_DIR"
git add "$MD_FILE" "raw/pdf/$(basename "$PDF_FILE")"
git commit -m "Add: $SAFE_NAME (PDF converted to Markdown)"
git pull --rebase
git push

echo ""
echo "✅ 完成！"
echo "   Markdown: $MD_FILE"
echo "   PDF 原件: $RAW_PDF_DIR/$(basename "$PDF_FILE")"
