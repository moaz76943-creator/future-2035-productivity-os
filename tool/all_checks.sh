#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
bash tool/verify_setup.sh
python3 tool/code_xray.py
bash tool/store_check.sh
bash tool/gh_audit.sh
echo "=========================================="
echo "   ALL SYSTEM CHECKS PASSED 100% (dfall)"
echo "=========================================="
