#!/bin/bash
# pdf2markdown wrapper script
# Usage: pdf2md.sh <command> [args]

SCRIPT=~/.openclaw/workspace/skills/pdf-to-markdown/scripts/script.sh

if [ ! -x "$SCRIPT" ]; then
    chmod +x "$SCRIPT"
fi

"$SCRIPT" "$@"
