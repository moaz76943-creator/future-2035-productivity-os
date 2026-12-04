#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "HEAD~10")
LOGS=$(git log "${TAG}..HEAD" --pretty=format:"- %s" | grep -vE '^- (chore|ci|dx)' | head -n 10 || true)
[ -z "$LOGS" ] && LOGS="- Performance improvements, stability updates, and UI polish."
cat << TXT
<en-US>
Deep Focus Update:
$LOGS
</en-US>

<ar>
تحديث جديد لتطبيق Deep Focus:
- تحسينات في الأداء والاستقرار وسرعة الاستجابة.
- تطوير تجربة الدراسة والمراجعة اليومية.
</ar>
TXT
