# Handoff — word-pack work (Deep Focus)  ·  updated 2026-12-07

Everything below lets a fresh agent session continue the pack work with no other context.
Read `CLAUDE.md` first (constitution). All user messages are in Arabic; reply to the user in Arabic.

## 0. Standing rules (from the owner)
- Work on `claude-dev` only through PRs; squash-merge (`gh api -X PUT repos/<repo>/pulls/N/merge -f merge_method=squash`) once `mergeable_state == clean`.
  Never touch `main`, `release/play-store`, `android-release.yml`. Release only via `tool/release.sh` and only on an explicit order.
- Content: no dictionaries / third-party datasets (agent or maintainer knowledge only, see `packs/PROVENANCE.md` on `content-packs`).
  Nothing unethical or against Islamic guidance. NO written phonetic pronunciation. Light UI only. Avoid new l10n strings.
- Owner wants: thousands of words per language, Hindi rich and linked to all languages, each language's specifics respected,
  words added to all languages and sections by hand (models mostly time out), error-prevention without losing speed,
  conjugation as a separate extra flashcard section (priority: general words). Merge each finished part, don't stop, don't ask.
- Before every commit: `python3 -W ignore -m unittest discover -s tool/ai/packs -p 'test_*.py'` (34 pass) and `bash tool/fast_check.sh`;
  then `git checkout -- docs/ui_map.txt lib/l10n` (fast_check rewrites them).

## 1. Architecture in 10 lines
- Packs live on branch `content-packs`: `packs/<lang>.json` (items `branch.cid -> word`), `packs/concepts.json`
  (branch -> {cid:{en,note,emoji,ar}}), `packs/STATS.md`, `packs/log/*.md`.
- Pipeline `tool/ai/packs/` (`packs_agent.py`, `hand.py`, `quality.py`, `rules.py`, `stats.py`) runs as 8 shards in the
  self-restarting workflow `.github/workflows/df-packs.yml`. Dispatch (also re-dispatch if the chain stopped; runs are serialized):
  `gh api -X POST repos/moaz76943-creator/future-2035-productivity-os/actions/workflows/df-packs.yml/dispatches -f ref=claude-dev -f 'inputs[chain]=0'`
  Check: `gh api repos/moaz76943-creator/future-2035-productivity-os/actions/workflows/df-packs.yml/runs?per_page=5`.
- Model-free phase of every shard: `hand.run(agent, lang)` merges `packs/hand/lang_<code>.csv` (header `branch,en,<code>`,
  1811 rows, key = `branch.concept_id(en)`), never replaces existing keys, skips empty cells, and runs
  `quality.normalize`, `rules.term_problem`, `quality.word_problems`, `quality.same_word_in_branch`.
  So a merged CSV lands in `content-packs` automatically on the next df-packs run (~15-30 min).
- Models (OpenRouter/Groq/DeepSeek) mostly time out → hand-writing is the main lever.

## 2. Hand-writing a language (the loop that worked for ~45 languages)
Tools are in `tool/handwork/`:
- `python3 tool/handwork/show.py A B` prints the English list for indices A..B-1 (`idx:english|...`). `allrows.json` = [branch,en,ar] ×1811.
- Write `tool/handwork/wip/<code>_a.txt`, `_b.txt`, `_c.txt` with lines `idx word`
  (a = 0-619, b = 620-1214, c = 1215-1810; every index 0..1810 present; blank word = skip that cell).
  Write each part in ONE python call that also saves the file and asserts the count (620 / 595 / 596);
  put 10 items per line and assert 10 per line so a shifted entry is caught at once. Check anchors after saving.
- Ship: `COMMIT_TRAILER='<attribution lines>' tool/handwork/ship_lang.sh <code> <Script> <Name>`
  (builds `packs/hand/lang_<code>.csv`, dry-runs through `hand.run` printing `accepted N of 1811` + `REJ` lines, fast_check,
  commit, push, PR to claude-dev, waits for clean, squash-merges). `DRY=1 ...` = dry run only. Aim ≥ 1790 accepted.
- Style rules that avoided rejections: strip parentheticals; one word/short phrase per cell; no romanization; same-branch duplicates
  are rejected (puzzle, man/woman, bolt, roast, miswak, loaf, prepositions…) — use a distinct synonym or leave blank.
  Pick the sense by the branch (e.g. `trade` vs `shop`, `lamb` animal vs meat). Never add hazardous/unethical words.
- WIP files live untracked in `tool/handwork/wip/` (ship_lang.sh does not commit them); `ship_lang.sh` only needs the 3 parts of a language.
- Concept rows (Hindi depth): `python3 tool/handwork/build_concepts.py packs/hand/concepts_N.csv in1.txt ...` (lines `branch|en|ar|hi`) dry-runs against content-packs `concepts.json`/`hi.json` (copy them to the scratchpad / set `PACKS=`) and writes the CSV.

## 3. Status snapshot (2026-12-07 evening)
- concepts: 3.6k before `concepts_4.csv` (target > 3000 reached); `concepts_4.csv` (PR #123) adds 1,401 more (en+ar+hi) -> ~5k.
- Hand CSV merged to claude-dev for ALL 71 UI languages (languages.json) except en/ar/hi (own sources) and the regional variants
  (en_GB es_419 pt_PT zh_Hant fr_CA, covered by their base): af az be bg bn bs ca cs da de el es et eu fa fi fil fr gl gu hr hu hy id is it ja ka kk kn ko ky lt lv mk ml mn mr ms nb ne nl pa pl pt ro ru si sk sl sq sr sv sw ta te th tr uk ur uz vi zh.
  A language whose "on shared concepts" in STATS is still ~430-720 has not landed yet: keep the chain running / re-dispatch.
- Not UI languages, still ~714 shared words each (hand-write only if time): ha or yo my no nn om ig su tl qu tn zu st haw mi lg mg rw sm sn ti so xh wo ff as km bo fo gn fy gd ny dv lb am ga cy hmn la ceb jv ln ht lo ckb eo ku sa tk tt yue mt ps sd tg ug.
  (`ar` uses the concepts' own `ar`; `pt-BR`, `zh-CN`, `zh_Hant` are variants.)
- Stop condition: concepts > 3000 AND hi > 5000 AND ru/el gloss > 2000, then give the owner a final summary.
  Verify in STATS.md after the next df-packs runs land `concepts_4.csv` (hi should read ~5.3k).

## 4. Hindi depth (hi was 3.9k, target > 5k)
`packs/hand/concepts_4.csv` (1,474 rows, header `branch,en,ar,hi`) is merged. Next batches (`concepts_5.csv`...) can add more new concepts on the same
catalog branches; always dry-run with `tool/handwork/build_concepts.py`. Conjugation as a separate extra section stays low priority.

## 5. Open items / notes
- Dependabot PRs #12-#18 untouched on purpose: #13/#14/#15 edit `android-release.yml` (forbidden unless ordered); #12 gitleaks 2→3 and
  #16 cupertino_icons 1→2 are major bumps; #17/#18 are patch bumps of sqlite3/file_picker (can be merged after CI is green).
- Known: ro Arabic spot-check flagged 45 % of 40 (needs review); origin of `packs/seed` was never answered by the owner; DF golden CI failure is a
  known non-blocker; some mr/ne/gu hand entries are awkward; optional: gloss BATCH 100→50 and translate need 40→25 if models stay all-timeout.
- Ideas not done (suggestions only): "ready words" count in the app, "report error" button, paid tier/keys (needs approval).

## 6. Prompt to paste into a new session (Arabic)
> اقرأ CLAUDE.md ثم docs/HANDOFF_PACKS.md بالكامل وكمل العمل من حيث توقفنا بدون أسئلة: أولاً تحقق من سلسلة df-packs وأعد تشغيلها (chain=0) إن توقفت
> وتأكد من وصول الكلمات في packs/STATS.md على فرع content-packs. ثم اكتب كلمات اللغات المتبقية يدويًا بالترتيب الوارد في القسم 3 (ابدأ بإكمال az_b وaz_c ثم ship_lang.sh)،
> كل لغة تُدمج فور اكتمالها عبر PR إلى claude-dev. بعدها عمّق الهندية (concepts_4.csv). لا تلمس main ولا release/play-store ولا android-release.yml.
> لا قواميس ولا مجموعات بيانات خارجية، ولا كلمات مخالفة شرعًا أو أخلاقًا، ولا نطق صوتي مكتوب. أرسل لي تقريرًا قصيرًا بالعربية بين كل خطوة وأخرى ولا تتوقف حتى تتحقق شروط التوقف.
