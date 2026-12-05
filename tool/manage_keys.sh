#!/usr/bin/env bash
set -euo pipefail
cd ~/projects/future-2035-productivity-os
SEC="$HOME/.df_secrets.env"
touch "$SEC" && chmod 600 "$SEC"

case "${1:-}" in
  key)
    K="${2:-}"
    V="${3:-}"
    if [ -z "$K" ]; then
      echo "=== API KEYS STATUS (~/.df_secrets.env) ==="
      for var in GEMINI_API_KEY GEMINI_API_KEYS OPENROUTER_API_KEY GROQ_API_KEY DEEPSEEK_API_KEY OPENAI_API_KEY ANTHROPIC_API_KEY; do
        if grep -q "^export $var=" "$SEC"; then
          echo "  - $var: [SET]"
        else
          echo "  - $var: [EMPTY]"
        fi
      done
      echo "Usage: dfkey <VAR_NAME> <VALUE>"
      exit 0
    fi
    [ -z "$V" ] && { echo "Usage: dfkey <VAR_NAME> <VALUE>"; exit 1; }
    grep -v "^export $K=" "$SEC" > "$SEC.tmp" || true
    echo "export $K=\"$V\"" >> "$SEC.tmp"
    mv "$SEC.tmp" "$SEC" && chmod 600 "$SEC"
    echo "SAVED_SECRET: $K"
    ;;
  model)
    P="${2:-}"
    M="${3:-}"
    if [ -z "$P" ]; then
      grep -E '^(DEFAULT_AGENT|API_PROVIDER|ACTIVE_MODEL)=' tool/config.env || true
      echo "Usage: dfmodel <provider> <model>  (e.g. dfmodel gemini gemini-4-hydrogen)"
      exit 0
    fi
    if [ -z "$M" ]; then
      M="$P"
    fi
    if echo "$M" | grep -Eqi '(lite|2\.5|2\.0|1\.5|argon|exp)'; then
      echo "BLOCKED: '$M' is a banned weak/old model (no lite, 2.5, 2.0, 1.5, argon, exp)."
      exit 1
    fi
    if [ -n "${3:-}" ]; then
      sed -i "s/^API_PROVIDER=.*/API_PROVIDER=$P/" tool/config.env
    fi
    sed -i "s|^ACTIVE_MODEL=.*|ACTIVE_MODEL=$M|" tool/config.env
    echo "UPDATED: $(grep -E '^(API_PROVIDER|ACTIVE_MODEL)=' tool/config.env | tr '\n' ' ')"
    ;;
  ping)
    set -a; source "$SEC"; source tool/config.env; set +a
    echo "=== AGENTS & API PING ==="
    echo "Default Agent: ${DEFAULT_AGENT:-gemini} | API: ${API_PROVIDER:-gemini} (${ACTIVE_MODEL:-default})"
    for c in gemini claude opencode ollama; do
      command -v "$c" >/dev/null 2>&1 && echo "  CLI $c: READY" || echo "  CLI $c: not installed"
    done
    for var in GEMINI_API_KEY GEMINI_API_KEYS OPENROUTER_API_KEY GROQ_API_KEY DEEPSEEK_API_KEY; do
      [ -n "${!var:-}" ] && echo "  KEY $var: READY"
    done
    ;;
esac
