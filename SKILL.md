---
name: pdf2markdown
version: 1.1.0
description: "PDF 转 Markdown 工具。将 PDF 文件转换为干净的 Markdown 格式，支持表格识别、标题检测、批量处理。自动存档到 readitlater 并同步 Git。触发词：PDF转markdown、pdf2md、读取PDF、保存PDF。"
---

# PDF to Markdown

将 PDF 文件转换为 Markdown 格式，保留文档结构和表格，自动存档到 readitlater。

## 🎯 功能

| 功能 | 说明 |
|------|------|
| 📄 **PDF转Markdown** | 智能提取文本，转换为格式化 Markdown |
| 📊 **表格识别** | 自动检测并转换为 Markdown 表格 |
| 📑 **标题检测** | 识别章节标题、编号标题 |
| 📦 **自动存档** | PDF 存入 raw/pdf，Markdown 存入 readitlater |
| 🔄 **Git 同步** | 自动 commit 和 push |

## 🚀 快速开始

### 存档模式（推荐）

```bash
# 转换并存档到 readitlater
~/.openclaw/workspace/skills/pdf2markdown/pdf2archive.sh document.pdf
```

**流程:**
1. 提取 PDF 标题作为 Markdown 文件名
2. 转换 PDF 为 Markdown
3. 复制 PDF 到 `~/Obsidian/readitlater/raw/pdf/`
4. Markdown 保存到 `~/Obsidian/readitlater/`
5. Git commit + push

### 快速读取模式

```bash
SKILL=~/.openclaw/workspace/skills/pdf-to-markdown/scripts/script.sh

# 仅查看内容（不存档）
$SKILL convert document.pdf

# 查看文件信息
$SKILL info document.pdf

# 仅提取表格
$SKILL table document.pdf
```

## 📝 命令详解

### pdf2archive.sh - 存档模式

```bash
~/.openclaw/workspace/skills/pdf2markdown/pdf2archive.sh <file.pdf>
```

**输出位置:**
- Markdown: `~/Obsidian/readitlater/{标题}.md`
- PDF 原件: `~/Obsidian/readitlater/raw/pdf/{原文件名}.pdf`

**标题来源优先级:**
1. PDF 元数据 Title
2. 文档第一行非空文本
3. 文件名

### convert - 快速转换

```bash
$SKILL convert <file.pdf>
```

输出到 `~/.pdf-to-markdown/output/`，不存档。

### extract - 提取纯文本

```bash
$SKILL extract <file.pdf>
```

### headers - 提取标题结构

```bash
$SKILL headers <file.pdf>
```

### table - 提取表格

```bash
$SKILL table <file.pdf>
```

### info - 查看元数据

```bash
$SKILL info <file.pdf>
```

### batch - 批量转换

```bash
$SKILL batch /path/to/pdf-folder
```

## 📁 目录结构

```
~/Obsidian/readitlater/
├── {文档标题}.md        # 转换后的 Markdown
├── {文档标题2}.md
├── raw/
│   └── pdf/
│       ├── document.pdf  # 原始 PDF
│       └── report.pdf
└── ...
```

## 🔍 使用场景

### 场景 1：保存 PDF 到知识库

```
用户: 保存这个 PDF 到 readitlater
AI:
~/.openclaw/workspace/skills/pdf2markdown/pdf2archive.sh document.pdf
```

### 场景 2：仅读取 PDF 内容

```
用户: 读取这个 PDF 的内容
AI:
$SKILL info document.pdf
$SKILL extract document.pdf
```

### 场景 3：提取表格数据

```
用户: 把这个 PDF 里的表格提取出来
AI:
$SKILL table document.pdf
```

## 📋 依赖

- `pdftotext` (poppler-utils) - 首选文本提取
- Python 3 + PyPDF2/pdfminer - 回退方案

## ⚙️ Markdown 文件格式

生成的 Markdown 包含 YAML front matter:

```markdown
---
title: "文档标题"
source: "document.pdf"
date_saved: 2026-04-05
tags: [pdf]
---

# 文档标题

...正文内容...
```

---

**Source:** 基于 [BytesAgain/pdf-to-markdown](https://github.com/bytesagain/ai-skills)
