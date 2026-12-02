#!/usr/bin/env bash
# One short entry point for everyday work (small output = few tokens).
#   bash tool/dev.sh fast             analyze + file size + translations (about 1 min)
#   bash tool/dev.sh test <paths...>  only the given tests, compact: failures and the summary
#   bash tool/dev.sh check            the full gate (tool/check_all.sh): last lines only
#   bash tool/dev.sh inventory        the control crawl (about 15 min)
#   bash tool/dev.sh l10n spec.json   reuse existing translations, report what is left, add, regenerate
cd "$(dirname "$0")/.." || exit 1
. tool/flutter_env.sh || exit 1
tail_fail() { tr '\r' '\n' | grep -E "^\s*(error|warning|info) -|Some tests failed|All tests passed|\[E\]|Expected|Actual|OK|FAILED|ALL_GUARDRAILS" | tail -${1:-25} | cut -c1-240; }
case "${1:-}" in
  fast) dart analyze lib test 2>&1 | tail_fail 20; python3 tool/check_file_size.py | tail -3; python3 tool/check_l10n.py | tail -3 ;;
  test) shift; flutter test --no-pub --reporter failures-only "$@" 2>&1 | tr '\r' '\n' | grep -v "^\s*$" | tail -30 | cut -c1-240 ;;
  check) bash tool/check_all.sh 2>&1 | tail_fail 25 ;;
  inventory) flutter test --no-pub --reporter failures-only test/widget/inventory/control_inventory_test.dart 2>&1 | tr '\r' '\n' | grep -v "^\s*$" | tail -15 | cut -c1-240 ;;
  l10n) python3 tool/l10n_reuse.py "$2" | tail -20
        echo "Translate what is listed (fill the spec), then run: bash tool/dev.sh l10n-add $2" ;;
  l10n-add) python3 tool/l10n_add_keys.py "$2" && flutter gen-l10n 2>&1 | tail -1 && python3 tool/gen_l10n_custom.py | tail -1 ;;
  *) sed -n 2,8p "$0" ;;
esac
