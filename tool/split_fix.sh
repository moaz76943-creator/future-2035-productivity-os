#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
FILE="${1:-}"
[ -z "$FILE" ] || [ ! -f "$FILE" ] && { echo "Usage: dfsplitfix path/to/file.dart"; exit 1; }
LINES=$(wc -l < "$FILE" | tr -d ' ')
echo "Target: $FILE ($LINES lines)"
bash tool/smart_agent.sh "قسّم الملف $FILE ($LINES سطراً) إلى ملف رئيسي وملف part بحيث يصبح كل ملف أقل من 350 سطراً مع إبقاء initState و dispose داخل كلاس State فقط وعدم كسر أي استيراد."
