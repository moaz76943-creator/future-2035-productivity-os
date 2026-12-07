# Handoff — word-pack work (Deep Focus)  ·  updated 2026-12-07 (late)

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
> اقرأ CLAUDE.md ثم docs/HANDOFF_PACKS.md (الأقسام 0 و1 و2 و7 فقط تكفي) وكمل بدون أسئلة. الهدف: رفع اللغات الأقل حصيلة (القسم 7) بأقل توكنز ممكنة.
> أولاً افحص STATS.md على content-packs وسلسلة df-packs (أعد تشغيلها بـ chain=0 إن توقفت) وتأكد أن hi > 5000 وأن ru/el وصلتا ~2400 كلمة على المفاهيم المشتركة.
> ثم اكتب اللغات بالترتيب والأسلوب الموفّر للتوكنز في القسم 7 (لغة قريبة كأساس + تعديلات فقط)، كل لغة تُدمج فور اكتمالها عبر PR إلى claude-dev.
> لا تلمس main ولا release/play-store ولا android-release.yml. لا قواميس ولا مجموعات بيانات خارجية، ولا كلمات مخالفة شرعًا أو أخلاقًا، ولا نطق صوتي مكتوب.
> تقارير عربية قصيرة جدًا (سطر أو سطران) بين الخطوات، ولا تتوقف حتى تنتهي القائمة أو يطلب المالك.

## 7. Low-resource languages (next session) — token-saving plan
State (2026-12-07 evening): all 71 UI languages are hand-written and merged. The languages below are NOT UI languages and sit at ~715-870 shared words
(ha 1613, or 1591, yo 1225, my 1070, om 1062, no/nn/tl done this session — they land after the next df-packs runs):
ug sd tg mt ps sa tk tt yue ckb eo ku ht lo ln ceb jv hmn cy la am ga dv lb gd ny fy bo fo gn km as zh-CN ff wo so xh sn ti sm rw mg lg mi haw st zu tn qu su ig om my yo or ha pt-BR.
Priority = most speakers / most useful first: yue, zh-CN, pt-BR (variants: reuse zh/pt with overrides), then am, so, zu, xh, ha, yo, ig, jv, su, ceb, my, km, lo, ps, sd, ku, ckb, tg, tk, tt, ug, mt, cy, ga, gd, la, eo, lb, fy, then the rest.
Cheap-first order: (1) variants/close relatives via BASE + OVERRIDES, (2) clusters (write one, derive siblings), (3) fully new languages last.

Token-saving method that worked (nn from nb: 402 overrides instead of 1811 words, ~1/4 of the tokens):
1. Print the base language words once: `python3 - <<EOF ... csv.DictReader(open('packs/hand/lang_<base>.csv')) ... '|'.join(f"{i}:{w}")` (about 8k tokens). Do NOT print the English list again.
2. Write ONLY the cells that differ as `idx word|idx word|...` (one heredoc), apply them over the base list in python, write `tool/handwork/wip/<code>_{a,b,c}.txt`
   (a = 0-619, b = 620-1214, c = 1215-1810, lines `idx word`), then `DRY=1 bash tool/handwork/ship_lang.sh <code> <Script> <Name>` and, if ~1790+ accepted, ship without DRY.
3. Suggested bases (only where the languages really are close, otherwise write fresh): yue<-zh, zh-CN<-zh, pt-BR<-pt, gd<-ga (check), lb<-de, fy<-nl, sa<-hi script Deva,
   tk<-tr/az, tt<-kk/ru loans, ug<-uz/tr loans (Arab), as<-bn, ckb<->ku (check), zu<->xh<->st<->tn<->sn<->rw<->lg<->ny (Bantu: write zu fully, derive others),
   ceb<->tl, jv/su<-id, haw/mi/sm (Polynesian cluster), mt (fresh), eo/la (fresh, high quality).
   If a language is not known well enough to be correct, skip it or leave cells blank (blank = skipped, never invent); a correct short list beats a wrong long one.
4. Writing in several languages of one cluster in the same session reuses the printed base list (cheaper than a new session per language).
5. Never run the full test suite; `ship_lang.sh` already runs hand.run checks + fast_check; unit tests only if code changes.
6. Keep reports to 1-2 Arabic lines; do not re-read files you just wrote.
Rules that must hold for every cell: script matches the language (`rules.term_problem`), one word or short phrase, no parentheses, no romanization/phonetic spelling,
no same-branch duplicates, nothing hazardous/unethical/un-Islamic, no all-caps Latin words, Uzbek-style apostrophes ASCII, no stray soft hyphens.
Quality: an earlier spot-check of 40 ro words flagged 45 % — offer the owner a 40-word spot-check per big language (ro, ru, el, bg, cs, sv, pl) after the tail is done.


## 8. Session log (2026-12-07 late) — English-keyed writing (`by_en.py`)
- STATS check: hi 5348 words (4783 on shared), ru 2220, el 2210, ro 2465 — near the 2400 target; df-packs chain had stopped and was re-dispatched with `chain=0`.
- Merged this session (PR 130-155), on top of the 71 UI languages: zh-CN yue pt-BR am so zu xh ha yo eo la cy ga ig jv su ceb my km lo tg ps sd ku mt tk tt
  (each lifts a language from ~180 to roughly 600-1200 of 1811 shared concepts; blank = skipped, never invented).
- Faster loop that replaced the idx-based files: write one plain file `english=word` per language (one line per concept; `english@N=word` picks the N-th
  concept with that English, a repeated plain key also means the next one — 60 English keys are ambiguous, e.g. mirror, nail, glass, cook, fly, letter), then
  `python3 tool/handwork/by_en.py <code> words.txt` (writes `tool/handwork/wip/<code>_{a,b,c}.txt`, prints filled / unknown keys) and
  `DRY=1 bash tool/handwork/ship_lang.sh <code> <Script> <Name>`. REJ lines with an empty word are just skipped cells; fix REJ lines that show a word
  (usually `same_word_in_branch`), then run without DRY. Afterwards `rm -rf tool/handwork/wip` and keep `git status` clean.
- Still open (next): ckb lb fy ht ln hmn dv ny bo fo gn as ff wo ti sm rw mg lg mi haw st tn qu om or sn gd. Offer the owner a 40-word spot-check for ro ru el bg cs sv pl.
- Features requested after the packs (each in its own PR): reorderable flashcards (drag handle), language-pair download (learning + native only),
  CEFR levels per concept (separate file, applied to all languages), verb conjugation by rules (ar en es fr first; wait for the owner's rules agreement).

## 9. Features added (this session)
- Decks: drag handle beside each deck (single column) – `decks_screen/deck_sections.dart`, `moveDeckInOrder`.
- Language pair: only learn + native + en packs are kept (`GithubWordPacks.prune`), `pairedKeys` hides concepts missing on one side.
- Levels: `python3 tool/handwork/build_levels.py` -> `packs/hand/levels.json` (CEFR per concept, one file for all languages); copy it to `content-packs/packs/levels.json` (the app reads it from there, 404 = old behaviour).
- Conjugation: `lib/features/flashcards/domain/conjugation/` – rules per language (en es fr ar form I) + explicit irregulars. NOT wired into the UI yet: the owner must agree the rules first for big languages (de ru pt it tr ...).
- Done languages this round: ug 958, ckb 1241, lb 1532, fy 1483 (of 1811). Next: ht ln hmn dv ny bo fo gn as ff wo ti sm rw mg lg mi haw st tn qu om or sn gd.

## 10. Ceilings and the work queue (token-saving)
- `tool/handwork/targets.json`: words-on-shared-concepts ceiling per tier (A 2400, B 1800, C 1200, D 800), level shares (A1 20%, A2 25%, B1 30%, B2 20%, C1 5%), minimum verbs per tier (250/180/120/80).
- Every session starts with: `git fetch -q origin content-packs; git show origin/content-packs:packs/STATS.md | python3 tool/handwork/next_langs.py 25` -> the weakest languages by gap; work on the top of that list only, one `english=word` file per language (`by_en.py`), merge, repeat. STATS lags ~1 h behind merges: ignore a language you merged this session.
- Verbs: write roots as normal cells (study.verbs_*), conjugation forms are generated by rules (never stored).
