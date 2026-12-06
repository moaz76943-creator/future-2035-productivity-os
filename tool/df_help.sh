#!/usr/bin/env bash
cat << 'TXT'
=== DEEP FOCUS COMMANDS CHEAT SHEET ===
[AI & Multi-Agent Control]
  dfsmart "task"   -> Scoped edit + 4-pass self-heal + caller tests
  dfcouncil "task" -> Architect + Builder + Cross-model Auditor
  dfauto "task"    -> dfsmart + auto commit & push to claude-dev
  dfbatch "a | b"  -> Run sequential tasks + commit each + vibrate
  dfheal           -> Auto-fix errors after manual/external AI edit
  dfpack "task"    -> Copy surgical prompt to clipboard for web AI
  dfuse [agent]    -> Switch default agent (gemini/api/opencode/claude)
  dfwith ag "task" -> Run one task with specific agent (e.g. claude)
  dfkey [K] [V]    -> View or save API keys in ~/.df_secrets.env
  dfmodel [p] [m]  -> Switch API provider & model (groq/deepseek/gemini)
  dfping           -> Check ready CLIs & API keys in 1 second

[Code & Safety Guards]
  dfall            -> Full 100% system, code, store & GitHub audit
  dfxray           -> Verify imports & assets across all Dart files
  dfskeleton       -> Guard against lazy code truncation (// ...)
  dfsplitfix file  -> Auto-split long Dart file into part/part-of
  dfreview         -> AI review of uncommitted git diff
  dfnew / dfl10n   -> Scaffold screen or sync key across 71 locales
  dfundo / dfrevert-> Rollback local agent edit OR revert last push

[Build, Release & Phone]
  dfship           -> One-tap: bump + CI watch + store release + install
  dfwatchfix       -> Watch CI, vibrate if green, auto-fix if red
  dfrel / dfapk    -> Gate-checked store release / download APK
  dfinstall        -> Open latest downloaded APK installer on phone
  dfsync / dfclean -> Pull latest claude-dev / free phone storage
=======================================
TXT
