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
- WIP in repo: `tool/handwork/wip/az_a.txt` (Azerbaijani 0-619, done; blanks at 56, 64, 67, 237, 339). Still needs az_b (620-1214) and az_c (1215-1810).

## 3. Status snapshot (STATS.md, 14:35 UTC)
- concepts: 3.5k (target > 3000 reached). Hand CSV merged to claude-dev for 42 languages:
  af bn bs ca da de es et fa fi fil fr gl gu hr hu id it ja kn ko lt lv ml mr ms nb ne nl pa pt sk sl sw ta te th tr uk ur vi zh
  (ja, uk, ne, sw, ca etc. may still be waiting for the chain to land them — verify in STATS "on shared concepts" ≈ 2400+ ; if a
  language shows ~714 the CSV has not landed yet: just keep the chain running / re-dispatch).
- STILL TO HAND-WRITE (in this order): az (finish), uz, sq, is, eu, then sr mk ky be kk mn (Cyrillic; sr = Cyrillic script `Cyrl`),
  si ka hy, then the long tail with ~714 shared words: cs sv pl bg ro el ru (already large) ha or yo my no nn om ig su tl qu tn zu st
  haw mi lg mg rw sm sn ti so xh wo ff as km bo fo gn fy gd ny dv lb am ga cy hmn la ceb jv ln ht lo ckb eo ku sa tk tt yue mt ps sd tg ug.
  (`ar` uses the concepts' own `ar`; `pt-BR`, `zh-CN`, `zh_Hant` are variants — check `tool/ai/packs` language handling before adding.)
  Prioritise languages with the most speakers / the app's UI languages.
- Stop condition: concepts > 3000 AND hi > 5000 AND ru/el gloss > 2000, then give the owner a final summary.

## 4. Hindi depth (hi currently 3.9k, target > 5k)
Add `packs/hand/concepts_4.csv` (header `branch,en,ar,hi`; same format as `concepts_1..3.csv`): new concepts only on a valid catalog branch,
validated with `rules.concept_problem` and `BANNED_AR`. Hindi must be rich, linked to every language through the shared concept ids,
no phonetics. Also keep conjugation as a separate extra section (low priority vs general words).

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
