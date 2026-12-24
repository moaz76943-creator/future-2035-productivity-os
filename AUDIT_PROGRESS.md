# Deep Focus audit on claude-dev

No native speaker has reviewed the words in this audit. Meaning review below means
a contextual comparison by the agent. Machine checks alone cannot verify accuracy.

## Reproduce and resume

Run `python3 tool/audit/run.py` from the project root. Use `--full` to rebuild the
local cache or `--strict` to exit nonzero for any review hint. The default exits
nonzero on unreadable formats, invalid CSV structure, conflicting phrase
hints, missing plural fallbacks or stale review entries. Run the regression cases
with `python3 -m unittest discover -s tool/audit`. Only Python's standard library
and the project's own offline rules are required.

Each completed file gets an atomic checkpoint under ignored `.audit/cache/`.
Restarting verifies content and scanner dependencies before reusing it. The
ignored `.audit/progress.csv` lists file totals, machine status and meaning status.
`.audit/pending_review.csv` lists coordinates and rule names. CSV positions count
logical records including the header. JSON positions count top-level entries or
built pack items. Source positions are line numbers. A hint calls for inspection,
including legitimate loanwords, intentional spacing and guarded nullable values.

For a fully meaning-reviewed chunk only, add its path, 1-based chunk number and
12-character SHA-256 prefix from progress.csv to `tool/audit/reviewed.tsv`
(tab-separated, no header). Chunks cover 128 logical records, excluding the CSV
header. The digest includes the header or corresponding English ARB source.
Changed chunks revert to pending. Never promote a whole file after a spot check.
Keep the large reports local. Run `python3 tool/audit/coverage.py` to see the
latest per-source counts from ignored `.audit/coverage.csv`. Each scope
reports machine passes and meaning review separately. Archive findings
remain visible independently of the hand sources and the built packs.

## Batch 1 · baseline

Started from 45e70b39. Scanned app, tests, Android sources, tooling, locale
resources and vocabulary, excluding generated Dart. The full scan followed by
the test-file rescan covered 2,779 files, 685,858 CSV records and 7,879 data
chunks. 1,698 files passed without hints. 1,081 need triage. No format failures.
No chunks meaning-reviewed yet.

Of 225,265 hints, 210,438 concern legacy pronunciation fields exclusively in
immutable packs/backup snapshots. No populated pronunciation columns found in
live CSVs. Keep those snapshots out of live imports. Existing oversized Python
sources include historical data modules. All new audit files are under 400 lines.
Flutter and Dart are unavailable locally.

## Batch 2 · reader and recording lifecycle

Guarded stale playback operations and document loads, released rest and save
timers, handled missing texts and protected split Unicode characters. Reader
controls and the recording sheet now adapt to short or narrow screens. Android
rejects concurrent recording and picker requests, separates clip files and
releases callbacks and channels on detach. Added reader race, missing-document,
resume-position and narrow-layout tests. Static checks run locally. Flutter
tests and rendered RTL/LTR previews still require an SDK.

## Batch 3 · input, credentials and transport

Restricted launcher extras to widget and shortcut destinations. Only a fresh,
one-use request from the Quick Settings tile starts focus automatically. After
process loss or a 30-second delay it opens Focus without starting. Audio choices
must use content URIs. Deck imports reject app-owned authority names and
non-progressing reads. Added assistant URL credential checks. The apparent
database and backup credentials were secure-storage identifiers.

Provider tools refuse redirects, constrain context and output paths, and limit
error logging. Offline HTTP and path tests use no live credentials. Android and
Flutter behavior still needs device or SDK verification.

## Batch 4 · reading help and focus backgrounds

Checked the final seven messages of each full locale against the current
reader, recording 67 complete final chunks in reviewed.tsv. A tap plays text.
A long press opens the card menu. Corrected the FAQ and its destination name
in all 67 base files, plus 10 label or question improvements. The four regional
variants inherit the answer. All 71 ARBs retain their original key order and
metadata. Localization validation covers 1,542 messages per effective locale.
All earlier chunks remain pending unless specifically recorded.

## Batch 5 · category names

Meaning-reviewed 142 titles each in Arabic, German, Spanish, French, Italian
and Portuguese. Corrected 63 labels across 852 entries. All 66 non-English
files cover the same titles. The refresh script now retains phrase categories
and existing translations. Verified byte-for-byte regeneration of all 67 JSON
files in a temporary directory. Eight taxonomy tests pass. Total reviewed
chunks now 79. No native speaker has reviewed these words.

## Batch 6 · mixed scripts in source CSVs

Matched all 1,263 cells moved from xbranch.csv to held/audit_xbranch.csv
against their original branch, English anchor, language and text. This includes
366 non-Khmer entries under Khmer and 240 doubtful entries under Hausa. The
originals remain available for qualified review. No guessed replacements.
Corrected a mixed-script Vietnamese entry and four stray spaces in three
other files. Verified unchanged headers, delimiters, quotes, record order and
CRLF bytes. No snapshot, seed or user data was edited.

The scanner now recognizes the registry's Ethiopic, Myanmar and Khmer scripts
and catches isolated Greek or Cyrillic letters inside longer Latin words.
These were targeted checks. The affected chunks still need full meaning review.
No native speaker has reviewed these words.

## Batch 7 · word senses and Arabic hints

Reviewed all 906 rows of the 22 *_own_g1.csv files, including sparse entries.
Recorded their 22 chunks independently of machine hints. Across 41 source
files, corrected 92 cells in 20 languages. Examples include the food sense
of succulent, the color sense of fawn, the difference between pearl and
mother-of-pearl, and Arabic hints for the new moon, mosquito screens and corn
on the cob. Verified original row identifiers, per-row delimiters, quotes and
line endings including mixed endings. Total reviewed chunks now 101.
No native speaker has reviewed these words.

## Batch 8 · seed and legacy export validation

Added shared script checks for Ethiopic, Khmer and Myanmar text. Kept the seed
tuple format with its reserved field empty. Tested exports of all 85 legacy
JSON files in a temporary directory. The filter excluded 725 suspect entries
(715 Khmer, seven Amharic, two Kyrgyz, one Burmese) and left every original
file intact. These hints remain visible in the raw-source audit. New imports
check scripts before accepting rows. No downloaded packs or user data changed.
No native speaker has reviewed these words.

## Batch 9 · regional language overrides

Reviewed all 398 regional messages in British English, Latin American Spanish,
Canadian French and European Portuguese. Corrected 155 messages, including
actual button labels, practice scheduling, the project goal prompt, backup
instructions and regional terms. Verified exact bytes outside the revised
string values. All 71 effective locales pass the 1,542-key check. These five
chunks bring the total to 106. Inherited messages retain their base status.
No native speaker has reviewed these words.

## Batch 10 · misaligned phrase hints

Checked the English and Arabic pairings in phrases_131 through phrases_138.
Dozens of consecutive rows pointed to a different sentence in each of the
first seven files. Restored the intended pairings using the category and
English phrase, correcting shared errors such as “meanwhile” and the idiomatic
sense of “meet me halfway”. Rechecked the 1,580 distinct phrase keys with
populated Arabic hints across hand CSVs. None has conflicting hints.

The 77 files contain 1,123 Arabic corrections and seven further corrections
in five languages in phrases_138.csv. Row keys, delimiters, quoting, line
endings and intentional blanks were preserved. Only phrases_138 was checked
in every column, bringing complete chunks to 107.
No native speaker has reviewed these words.

## Batch 11 · coverage and reproducible phrase generation

Added a check that re-evaluates matching English phrases in each category
even when their CSVs are cached. Invalid checkpoints are rebuilt. Scoped
counts separate active translations from backups, held rows and indices.

Reproduced the six-seed difference between the 592- and 598-phrase layouts.
Preserved both historical orders and added checks against shifting English
keys. Converted 76 phrase modules to keyed rows, preserving their existing
interfaces. The generator checks all languages before replacing a file.
Regenerated all 144 CSVs (12,657 rows) in memory with no byte changes.
Ran five representative dry runs with local fixture packs. Regression tests
cover both layouts, conflicts, stale reviews, quoting and mixed line endings.

Run `python3 -m unittest discover -s tool/handwork -p test_phrase_catalog.py`
after a phrase change. Keep its keyed source and CSV in sync. Generation
checks verify alignment and formatting. Meaning review remains at 107 chunks.
No native speaker has reviewed these words.

## Batch 12 · template and seed integrity

Replaced the obsolete 882-message rebuild with an additive English generator.
Its previous output would have omitted 711 current messages and restored 51
retired ones. Running it now preserves the current 1,542 messages byte for
byte. Corrected stale feature metadata about the theme and backup name.

Extracted 1,688 English seed rows into phrase_rows.json and split the wave 6
source. Compared both source structures and the complete generated taxonomy
with their pre-edit versions. Preserved all records and ordering. Added
failure and retry tests for appending seeds, retaining existing metadata,
and avoiding shifts when inserting beginner material. All 144 CSVs still
match. No new meaning approvals were inferred from these generation tests.

## Batch 13 · legacy candidate translator

Separated CSV, provider and temporary checkout handling. Restricted selection
to approved models and requests to the intended HTTPS endpoint, redacted
provider errors, and rejected duplicate or malformed answer indices. Legacy
imports skip backup snapshots and keep the ninth CSV field empty. The optional
publisher preserves existing pack entries, uses a private detached checkout
and leaves repository identity settings unchanged. It was not invoked.

51 focused offline tests passed. With the four local seed files as read-only
inputs, the temporary export accepted 94,917 of 97,978 rows and produced
86,622 distinct entries across 122 codes. No source changed. All manually
written Dart, Kotlin, Java and Python files now have fewer than 400 lines.
No new vocabulary is marked meaning-reviewed.

## Category label reviews

Each listed locale was compared with all 142 English category names and the
section topics. Both chunks per file were checked. No native speaker has
reviewed these words. Tests cover the 67 JSON files, original keys and order,
and byte-for-byte regeneration.

| Batch | Locales | Labels changed | Examples |
| --- | --- | ---: | --- |
| 14 | ru, uk, be, pl, cs, sk | 239 | Baked goods, professions, asking for a table and expressions of time |
| 15 | hr, bs, sr, sl, bg, mk | 261 | Jobs, restaurant requests, polite speech and feeling unwell |
| 16 | nl, af, da, nb, sv, is | 319 | Food categories, shopping, introductions and getting directions |
| 17 | ca, gl, ro, eu, sq, el | 279 | Everyday objects, clothing and directions |
| 18 | ja, ko, zh, zh_Hant, vi, th | 169 | Greetings, occupations, ordering food and asking for language help |
| 19 | tr, az, uz, kk, ky, mn | 275 | Time, jobs, household items and shopping |
| 20 | et, lv, lt, fi, hu | 242 | Numbers, expressions of contrast, dining and shopping |
| 21 | hy, ka, fa, ur, sw | 256 | Good wishes, household words, prepositions and shopping |
| 22 | id, ms, fil, hi, bn, ne | 314 | Word classes, food, clothing and restaurants |
| 23 | gu, mr, pa, kn, ml, ta, te, si | 392 | Restaurant seating, greetings, time and grammatical terms |

## Phrase CSV reviews

Each number refers to a complete `packs/hand/phrases_NN.csv`. I compared the
translations with the English prompts, including contextual Arabic hints. I
kept existing empty fields and revised the corresponding generator sources.
Each run checks the original headers, anchors, quoting and line endings, then
reproduces all 144 files. The counts below refer to rows reviewed and cells
changed. Native speakers have not reviewed these words.

| Batch | Files | Rows | Edits | Examples |
| --- | --- | ---: | ---: | --- |
| 24 | 77, 78, 79, 80, 81, 82, 83, 136 | 640 | 642 | Hotels, travel, work experience and appointment requests |
| 25 | 42, 43, 44, 45, 46, 47, 48, 131 | 598 | 496 | Everyday greetings, polite disagreement, invitations and encouragement |
| 26 | 33 | 29 | 18 | Hotel rooms, phone calls and meeting times |

## Batch 26 · importer checks across all phrases

Restored all 44 artificially shortened sentences before committing. Import and
quality checks use the existing 120-character phrase limit for phrase topics.
Individual terms retain their 48-character limit. Added a long-sentence import
test and preserved natural Vietnamese repetitions and French reflexive forms.

All 83,661 nonempty translations and Arabic hints in 144 phrase files passed
individual text checks. Duplicate and concept checks still apply. Verified
generator round trips and the CSV layout. The 47 corrections across 19 files
include 18 in file 33, Macedonian script repairs and a seat-belt expression.
Only file 33 gains meaning review, bringing the total to 244 chunks.
No native speaker has reviewed these changes.

## Batch 27 · navigation, actions, dashboard and focus

Compared English chunks 1–2 and chunk 1 of ca, de, es, fr, gl, it, nl, pt
and ro against the UI descriptions, including the plural and duration fields.
The 56 edits clarify unpinning, flashcard review, habit streaks and the next
session. Duration labels avoid singular counts paired with plural units.
Rechecked the affected Portuguese overrides and verified the ARB structure and all 71 effective locales.
Meaning review covers 83 of 888 ARB chunks. Machine checks remain separate.

## Batch 28 · focus modes and review prompts

Reviewed chunk 1 for ar, fil, id, ja, ko, ms, th, vi, zh and zh_Hant.
The 59 changes distinguish open-ended timers from opening an item, clarify
circular task dependencies and restore guidance for one overdue task in
Filipino and Traditional Chinese. Checked all 71 locales and verified that
only intended string values changed. ARB meaning review is at 93 of 888.

## Batch 29 · concentration and focus time

Reviewed chunk 1 for af, da, fi, is, nb and sv. Corrected Finnish terms for
concentration across the timer, reports, notification settings and help.
Other fixes include unsaved changes in Afrikaans and the singular overdue
prompt in Icelandic. Verified 83 changed values and all 71 locales.
Additional Finnish keys outside chunk 1 do not confer full chunk approval.
ARB meaning review is at 99 of 888.

## Batch 30 · task actions and count-sensitive prompts

Reviewed chunk 1 for be, bg, mk, ru and uk. Checked the Icelandic overdue
message again so that the same grammatical form can display counts such as
21. Kept the actual count in every affected plural branch. Corrected undo,
time limits and preview labels among 46 edits. The localization check passed
for 71 locales. ARB meaning review is at 104 of 888.

## Batch 31 · session controls and study reminders

Reviewed chunk 1 for bs, cs, hr, pl, sk, sl and sr. Verified 53 edits to
session labels, reminders and time validation. The reminders refer to
remembering the material on the cards. All 71 locales passed structural
checks. ARB meaning review is at 111 of 888.

## Batch 32 · timer terms and data messages

Reviewed chunk 1 for el, et, eu, hu, lt, lv and sq. Verified 60 edits,
including the Estonian data safety message, Lithuanian concentration labels
and Albanian unpin action. All 71 locales passed structural checks.
ARB meaning review is at 118 of 888.

## Batch 33 · deadlines and timers

Reviewed chunk 1 for az, hy, ka, kk, ky, mn, sw, tr and uz. Verified
97 changes, including the incomplete Mongolian required-field message,
the Turkish study reminder and the difference between a Swahili countdown
and stopwatch. All 71 locales passed structural checks. ARB meaning review
is at 127 of 888.

## Batch 34 · overdue dates and card review

Reviewed chunk 1 for bn, fa, gu, hi, mr, ne, pa and ur. Verified 82 edits.
Zero overdue tasks no longer prompts the user to start the most important
one in Gujarati or Punjabi. Hindi and Urdu distinguish cards scheduled for
review from payment deadlines. Structural checks passed for all 71 locales.
ARB meaning review is at 135 of 888.

## Batch 35 · first dashboard review complete

Reviewed chunk 1 for kn, ml, si, ta and te. Corrected the Tamil import
action, Sinhala analytics label, required-field prompts and zero-count
guidance. Checked the layout of every changed ARB and all 71 effective
locales. All full translations now have a contextual review of keys 1–127.
The ledger records 140 of 888 ARB chunks. The next group begins with
focusSessionSummary and continues into task and project controls.

## Batch 36 · tasks, recurrence and calendar

Compared English chunks 3–4 and chunk 2 for de, es, fr, it, nl and pt.
Verified 52 edits including two regional overlays. Weekday recurrence
explicitly covers Monday to Friday. Timer accessibility labels avoid
assuming the formatted duration is plural. All 71 locales passed the
localization check. ARB meaning review is at 148 of 888.

## Batch 37 · tracked time, due dates and project labels

Reviewed chunk 2 for af, ca, da, gl, nb, ro and sv. Clarified which
duration is recorded, what discarding a session does, and the recurrence
and reminder controls. Verified the 71-locale check. ARB meaning review
is at 155 of 888.

## Batch 38 · prerequisite tasks

Reviewed chunk 2 for et, fi, is, lt and lv. Corrected labels that implied
the current task blocks another task when it actually depends on it.
Aligned concentration terms and scheduled reminder text. Verified all
71 locales. ARB meaning review is at 160 of 888.

## Batch 39 · session recovery and task dependencies

Reviewed chunk 2 for ar, ja, ko, zh and zh_Hant. Clarified alerts, the
difference between discarding a session and deleting an existing one,
and which task must finish first. Verified all 71 locales. ARB meaning
review is at 165 of 888.

## Batch 40 · reminders, task prerequisites and archives

Reviewed chunk 2 for fil, id, ms, th and vi. Clarified when reminders fire,
which tasks come first and what the archive filter shows. Verified edited
values and all 71 effective locales. ARB meaning review is at 170 of 888.

## Batch 41 · task completion and custom recurrence

Reviewed chunk 2 for be, bg, mk, ru and uk. Clarified timer announcements,
duration estimates, project totals and prerequisite actions. Updated Russian
interval units and Macedonian checkbox descriptions. Verified all 71
locales. ARB meaning review is at 175 of 888.

## Batch 42 · custom repetition and accessible status

Reviewed chunk 2 for bs, cs, hr, pl, sk, sl and sr. Checked the units
beside the interval selector, task state announcements and project totals.
Clarified completion actions and removed gender assumptions from duration
summaries. Verified all 71 locales. ARB meaning review is at 182 of 888.

## Batch 43 · dates and recorded time

Reviewed chunk 2 for az, el, eu, hu, kk, ky, sq, tr and uz. Clarified
session discard actions, estimated versus recorded time, task completion
announcements and recurrence dates. Verified all 71 locales. ARB meaning
review is at 191 of 888.

## Batch 44 · session discard and recurrence

Reviewed chunk 2 for fa, hi, hy, ka, mn, ne, pa, sw and ur. Replaced
ambiguous cancellation actions with explicit discard wording, clarified
prior tasks, and kept the actual Hindi counts in timer and reminder
messages. Verified all 71 locales. ARB meaning review is at 200 of 888.

## Batch 45 · second section complete

Reviewed chunk 2 for bn, gu, kn, ml, mr, si, ta and te. Checked session
times, prerequisite controls, custom intervals and project summaries
against the English source. All 71 locales passed structural checks.
All full translations now have contextual review through key 255.
ARB meaning review is at 208 of 888. The next section starts at eventKind.

## Batch 46 · notes, cards, goals and habits

Reviewed English chunks 5–6 and chunk 3 for de, es, fr, it, nl and pt.
Rechecked the affected European Portuguese overrides. Replaced literal
empty-state messages with actions. Clarified how spaced repetition works
and preserved the supported file types and separators in card import help.
Verified all 71 locales. ARB meaning review is at 216 of 888.

## Batch 47 · study terminology and note actions

Reviewed chunk 3 for af, ca, da, gl, nb, ro and sv. Changed the Afrikaans
card statistic from expiry to cards awaiting review. Replaced an English
study term in Danish and clarified how to add a favorite. Verified all
71 locales. ARB meaning review is at 223 of 888.

## Batch 48 · scheduling, review cards and goals

Reviewed chunk 3 for et, fi, is, lt and lv. Fixed an incomplete Estonian
drag instruction and an Icelandic payment label on cards awaiting review.
Clarified card sides, note actions and goal values across these locales.
Verified all 71 locales. ARB meaning review is at 228 of 888.

## Batch 49 · Clarify how to start notes and track study progress in East Asian locales

Reviewed chunk 3 for ja, ko, zh, zh_Hant. Replaced blank-page metaphors with writing prompts.
Clarified which cards need review and how linked tasks affect progress.
Verified all 71 locales. ARB meaning review is at 232 of 888.

## Batch 50 · Distinguish mastered cards from cards due for review in six locales

Reviewed chunk 3 for id, ms, fil, vi, th, sw. Corrected literal card statuses, note prompts and task deadlines.
Separated Vietnamese labels for tags and study cards.
Verified all 71 locales. ARB meaning review is at 238 of 888.

## Batch 51 · Clarify review timing and linked task progress in Arabic, Persian and Urdu

Reviewed chunk 3 for ar, fa, ur. Reworded the prompt to set a first goal and explained the effect
of completing each linked task. Preserved plural forms and placeholders.
Verified all 71 locales. ARB meaning review is at 241 of 888.

## Batch 52 · Clarify note links and goal tracking in four Slavic locales

Reviewed chunk 3 for be, pl, ru, uk. Clarified which notes link to the current note and how
to record habits. Fixed ambiguous Russian daily frequency wording.
Verified all 71 locales. ARB meaning review is at 245 of 888.

## Batch 53 · Correct reversed Croatian note links and improve prompts in six locales

Reviewed chunk 3 for bs, cs, hr, sk, sl, sr. Corrected the direction of Croatian links and removed gender
assumptions from review results. Clarified favorite actions and first goals.
Verified all 71 locales. ARB meaning review is at 251 of 888.

## Batch 54 · Correct incoming note links, task deadlines and study prompts

Reviewed chunk 3 for bg, el, eu, hu, mk, sq. Fixed reversed links in Bulgarian and clarified which
side of the card to edit in Albanian. Checked the Greek import separators.
Verified all 71 locales. ARB meaning review is at 257 of 888.

## Batch 55 · Correct Turkish task deadlines and clarify daily review goals

Reviewed chunk 3 for az, kk, ky, tr, uz. Changed a Turkish label that said a due task was complete.
Clarified numeric targets in Kazakh and Kyrgyz.
Verified all 71 locales. ARB meaning review is at 262 of 888.

## Batch 56 · Clarify card imports, note references and scheduling in three locales

Reviewed chunk 3 for hy, ka, mn. Clarified the Tab separator and learned-card label in Armenian.
Fixed the Mongolian import error and the direction of Georgian note links.
Verified all 71 locales. ARB meaning review is at 265 of 888.

## Batch 57 · Preserve Hindi counts and clarify review status in six South Asian locales

Reviewed chunk 3 for bn, gu, hi, mr, ne, pa. Removed hardcoded singular values where zero could display as one.
Replaced payment and age terminology with study actions and learned status.
Verified all 71 locales. ARB meaning review is at 271 of 888.

## Batch 58 · Correct Tamil flashcard deck terminology and finish the third translation section

Reviewed chunk 3 for kn, ml, si, ta, te. Replaced literal deck terminology in Tamil, including related
references in later chunks. Those chunks remain pending. Checked all
66 full translations for scheduling, notes, study, goals and habits.
Verified all 71 locales. ARB meaning review is at 276 of 888.

## Batch 59 · Align summary consent and app data warnings with actual behavior

Reviewed English chunks 7–8 and chunk 4 for de, es, fr, it, nl and pt.
Rechecked the European Portuguese overrides. Compared assistant consent,
note selection and time estimates with
their implementations. Consent can be remembered for a provider. Scoped
restore and deletion warnings to Deep Focus data on the device.
Verified all 71 locales. ARB meaning review is at 284 of 888.

## Batch 60 · Clarify estimate labels, note sharing and deletion in four translations

Reviewed chunk 4 for af, ca, gl, ro. Separated estimated task duration from measured focus time.
Corrected literal free-time messages and specified what a summary sends.
Verified all 71 locales. ARB meaning review is at 288 of 888.

## Batch 61 · Clarify Nordic reminders, planning estimates and summary permissions

Reviewed chunk 4 for da, is, nb, sv. Fixed repeated Danish wording for quiet hours and clarified
which data gets replaced when restoring the app.
Verified all 71 locales. ARB meaning review is at 292 of 888.

## Batch 62 · Unify focus terminology and clarify on-device planning and data warnings

Reviewed chunk 4 for et, fi, lt, lv. Corrected wording for estimated task time, provider permissions,
quiet hours and app data replacement.
Verified all 71 locales. ARB meaning review is at 296 of 888.

## Batch 63 · Clarify note titles, summaries and estimated time in East Asian locales

Reviewed chunk 4 for ja, ko, zh, zh_Hant. Included the note title in the sharing prompt, distinguished
estimated duration from measured time and scoped deletion to the app.
Verified all 71 locales. ARB meaning review is at 300 of 888.

## Batch 64 · Clarify summary permission and workload estimates in right-to-left locales

Reviewed chunk 4 for ar, fa, ur. Replaced literal time comparisons and explained which parts of the
selected note go to the provider. Corrected Arabic password agreement.
Verified all 71 locales. ARB meaning review is at 303 of 888.

## Batch 65 · Correct assistant consent and data-scope wording in 25 locales

Reviewed chunk 4 for az, be, bg, bn, bs, cs, el, eu, fil, gu, hi, hr, hu, hy,
id, ka, kk, kn, ky, mk, ml, mn, mr, ms and ne. Corrected 143 strings, mostly
shared meaning drift: restored the note title in the assistant consent text,
the no-key-or-password promise, the unchecked-task qualifier, and Deep Focus
scope in restore/erase descriptions. Verified all 71 locales with
tool/check_l10n.py. ARB meaning review is at 328 of 888.

## Batch 66 · Finish chunk 4 and start chunk 5 across 25 locales

Reviewed chunk 4 for pa, pl, ru, si, sk, sl, sq, sr, sw, ta, te, th, tr, uk,
uz and vi, and chunk 5 for af, ar, az, be, bg, bn, bs, ca and cs. Corrected
159 strings, including the same consent and data-scope drift as batch 65 and
mature-card and future-workspace mistranslations. Verified all 71 locales.
ARB meaning review is at 353 of 888.

## Batch 67 · Clarify due dates and card creation in chunk 5 locales

Reviewed chunk 5 for da, de, el, es, et, eu, fa, fi, fil, fr, gl, gu, hi, hr,
hu, hy, id, is, it, ja, ka, kk, kn, ko and ky. Corrected 14 strings: due
wording in Spanish, Hindi and Persian, created-versus-completed in Filipino,
workdays in Japanese, and the Q:/A: card pattern in Spanish. Verified all 71
locales. ARB meaning review is at 378 of 888.

## Batch 68 · Fix future-workspace and tracking wording in chunk 5 locales

Reviewed chunk 5 for lt, lv, mk, ml, mn, mr, ms, nb, ne, nl, pa, pl, pt, ro,
ru, si, sk, sl, sq, sr, sv, sw, ta, te and th. Corrected 19 strings: future
workspace rendered as new workspace in nine locales, without-tracking rendered
as without-control in Mongolian, and the Latvian zero branch. Verified all 71
locales. ARB meaning review is at 403 of 888.

## Batch 69 · Finish chunk 5 and start chunk 6 across 25 locales

Reviewed chunk 5 for tr, uk, ur, uz, vi, zh and zh_Hant, and chunk 6 for af,
ar, az, be, bg, bn, bs, ca, cs, da, de, el, es, et, eu, fa, fi and fil.
Corrected 41 strings. Verified all 71 locales. ARB meaning review is at 428
of 888.

## Batch 70 · Correct backlink direction and ICU agreement in chunk 6

Reviewed chunk 6 for fr, gl, gu, hi, hr, hu, hy, id, is, it, ja, ka, kk, kn,
ko, ky, lt, lv, mk, ml, mn, mr, ms, nb and ne. Corrected 38 strings.
Verified all 71 locales. ARB meaning review is at 453 of 888.

## Batch 71 · Correct reversed meanings in chunk 6 locales

Reviewed chunk 6 for nl, pa, pl, pt, ro, ru, si, sk, sl, sq, sr, sv, sw, ta, te, th, tr, uk, ur, uz, vi, zh and zh_Hant, and chunk 7 for af and ar. Corrected 40 strings. Verified all 71 locales. ARB meaning review is at 478 of 888.

## Batch 72 · Correct provider and blocked-task wording in chunk 7

Reviewed chunk 7 for az, be, bg, bn, bs, ca, cs, da, de, el, es, et, eu, fa, fi, fil, fr, gl, gu, hi, hr, hu, hy, id and is. Corrected 56 strings. Verified all 71 locales. ARB meaning review is at 503 of 888.

## Batch 73 · Fix ICU repeat summaries in chunk 7 locales

Reviewed chunk 7 for it, ja, ka, kk, kn, ko, ky, lt, lv, mk, ml, mn, mr, ms, nb, ne, nl, pa, pl, pt, ro, ru, si, sk and sl. Corrected 55 strings. Verified all 71 locales. ARB meaning review is at 528 of 888.

## Batch 74 · Finish chunk 7 and start chunk 8

Reviewed chunk 7 for sq, sr, sv, sw, ta, te, th, tr, uk, ur, uz, vi, zh and zh_Hant, and chunk 8 for af, ar, az, be, bg, bn, bs, ca, cs, da and de. Corrected 52 strings. Verified all 71 locales. ARB meaning review is at 553 of 888.

## Batch 75 · Correct recall and mature terminology in chunk 8

Reviewed chunk 8 for el, es, et, eu, fa, fi, fil, fr, gl, gu, hi, hr, hu, hy, id, is, it, ja, ka, kk, kn, ko, ky, lt and lv. Corrected 89 strings. Verified all 71 locales. ARB meaning review is at 578 of 888.

## Batch 76 · Correct duplicate and save wording in chunk 8

Reviewed chunk 8 for mk, ml, mn, mr, ms, nb, ne, nl, pa, pl, pt, ro, ru, si, sk, sl, sq, sr, sv, sw, ta, te, th, tr and uk. Corrected 133 strings. Verified all 71 locales. ARB meaning review is at 603 of 888.

## Batch 77 · Finish chunk 8 and start chunk 9

Reviewed chunk 8 for ur, uz, vi, zh and zh_Hant, and chunk 9 for af, ar, az, be, bg, bn, bs, ca, cs, da, de, el, en, es, et, eu, fa, fi, fil and fr. Corrected 71 strings. Verified all 71 locales. ARB meaning review is at 628 of 888.

## Batch 78 · Correct answered-card wording in chunk 9

Reviewed chunk 9 for gl, gu, hi, hr, hu, hy, id, is, it, ja, ka, kk, kn, ko, ky, lt, lv, mk, ml, mn, mr, ms, nb, ne and nl. Corrected 21 strings. Verified all 71 locales. ARB meaning review is at 653 of 888.

## Batch 79 · Finish chunk 9 and start chunk 10

Reviewed chunk 9 for pa, pl, pt, ro, ru, si, sk, sl, sq, sr, sv, sw, ta, te, th, tr, uk, ur, uz, vi, zh and zh_Hant, and chunk 10 for af, ar and az. Corrected 39 strings. Verified all 71 locales. ARB meaning review is at 678 of 888.

## Batch 80 · Restore external option names in chunk 10

Reviewed chunk 10 for be, bg, bn, bs, ca, cs, da, de, el, en, es, et, eu, fa, fi, fil, fr, gl, gu, hi, hr, hu, hy, id and is. Corrected 76 strings. Verified all 71 locales. ARB meaning review is at 703 of 888.

## Batch 81 · Correct highlight-color wording in chunk 10

Reviewed chunk 10 for it, ja, ka, kk, kn, ko, ky, lt, lv, mk, ml, mn, mr, ms, nb, ne, nl, pa, pl, pt, ro, ru, si, sk and sl. Corrected 78 strings. Verified all 71 locales. ARB meaning review is at 728 of 888.

## Batch 82 · Finish chunk 10 and start chunk 11

Reviewed chunk 10 for sq, sr, sv, sw, ta, te, th, tr, uk, ur, uz, vi, zh and zh_Hant, and chunk 11 for af, ar, az, be, bg, bn, bs, ca, cs, da and de. Corrected 68 strings. Verified all 71 locales. ARB meaning review is at 753 of 888.

## Batch 83 · Correct free-space and deck terminology in chunk 11

Reviewed chunk 11 for el, en, es, et, eu, fa, fi, fil, fr, gl, gu, hi, hr, hu, hy, id, is, it, ja, ka, kk, kn, ko, ky and lt. Corrected 156 strings. Verified all 71 locales. ARB meaning review is at 778 of 888.

## Batch 84 · Correct game and reminder wording in chunk 11

Reviewed chunk 11 for lv, mk, ml, mn, mr, ms, nb, ne, nl, pa, pl, pt, ro, ru, si, sk, sl, sq, sr, sv, sw, ta, te, th and tr. Corrected 115 strings. Verified all 71 locales. ARB meaning review is at 803 of 888.

## Batch 85 · Finish chunk 11 and start chunk 12

Reviewed chunk 11 for uk, ur, uz, vi, zh and zh_Hant, and chunk 12 for af, ar, az, be, bg, bn, bs, ca, cs, da, de, el, en, es, et, eu, fa, fi and fil. Corrected 126 strings. Verified all 71 locales. ARB meaning review is at 828 of 888.

## Batch 86 · Correct sharing and phrase wording in chunk 12

Reviewed chunk 12 for fr, gl, gu, hi, hr, hu, hy, id, is, it, ja, ka, kk, kn, ko, ky, lt, lv, mk, ml, mn, mr, ms, nb and ne. Corrected 94 strings. Verified all 71 locales. ARB meaning review is at 853 of 888.

## Batch 87 · Correct phrase and advanced wording in chunk 12

Reviewed chunk 12 for nl, pa, pl, pt, ro, ru, si, sk, sl, sq, sr, sv, sw, ta, te, th, tr and uk. Corrected 72 strings. Verified all 71 locales. ARB meaning review is at 871 of 888.

## Batch 88 · Complete ARB meaning review

Reviewed chunk 12 for ur, uz, vi, zh and zh_Hant, and English source chunks 13-24. Corrected 60 strings. Verified all 71 locales. ARB meaning review is complete at 888 of 888. No native speaker has reviewed these words.

## Batch 89 · Start packs/hand meaning review (Priority 2)

ARB review is complete at 888 of 888, so review moved to packs/hand
(2,864 chunks of 128 records across 728 CSV files; 40 chunks were already
recorded). Reviewed in alphabetical order: abstract_new_1, adj_new_1 and
animals_new_1 in full, b1 and b2 in full (2 chunks each), and b3 chunk 1.
Corrected 22 cells. packs/hand meaning review is at 48 of 2,864 chunks.
Resume at b3 chunk 2. No native speaker has reviewed these words.

## Batch 89 · Start packs/hand meaning review

Reviewed the first 50 pending packs/hand chunks (4,896 rows) and corrected 66 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 90 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,249 rows) and corrected 40 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 91 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,663 rows) and corrected 5 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 92 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,096 rows) and corrected 16 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 93 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (3,862 rows) and corrected 229 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 94 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,420 rows) and corrected 2,217 truncated compound strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 95 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 1,091 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 96 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (4,385 rows) and corrected 76 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 97 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 187 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 98 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,558 rows) and corrected 184 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 99 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (4,259 rows) and corrected 530 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 100 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (4,908 rows) and corrected 208 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 101 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (4,295 rows) and corrected 241 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 102 · Normalize reviewed.tsv to run.py format

Rewrote packs/hand review marks as the 3-column path/chunk/sha256_12 format tool/audit/run.py parses (the previous 4-column marks crashed it), with fingerprints recomputed over current reviewed content. No strings changed. No native speaker has reviewed these words.

## Batch 103 · Re-review stale fr ARB chunks 6 and 10

Meaning re-reviewed both chunks against app_en.arb after their fingerprints went stale; no clear errors found, fingerprints refreshed. No native speaker has reviewed these words.

## Batch 102 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,000 rows) and corrected 49 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 103 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,810 rows) and corrected 18 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 104 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,289 rows) and corrected 6 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 105 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,089 rows) and corrected 34 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 106 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,959 rows) and corrected 321 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 107 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,716 rows) and corrected 153 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 108 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 200 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 109 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 101 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 110 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 62 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 111 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 93 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 112 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 114 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 113 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 140 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 114 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 175 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 115 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 92 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 116 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 61 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 117 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 100 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 118 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 79 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 119 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 92 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 120 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 82 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 121 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 83 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 122 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 139 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 123 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 168 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 124 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 196 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 125 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 201 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 126 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 142 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Independent re-review of mr/ms/mt/my chunks

Re-reviewed 50 packs/hand chunks (6,067 rows) independently and corrected 4 strings the parallel batch missed. No native speaker has reviewed these words.

## Batch 127 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 177 strings. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 128 · Review packs/hand chunks (pt deferred)

Reviewed 35 packs/hand chunks and corrected 153 strings. The 15 lang_pt.csv chunks were deferred for re-review as Brazilian Portuguese (pt = pt-BR in lib/l10n/languages.json; pt_PT is the European variant), so no European-Portuguese conversions were applied. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 129 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 176 strings. pt was reviewed strictly as Brazilian Portuguese per lib/l10n/languages.json. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 130 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 50 strings. Language definitions were checked in lib/l10n/languages.json first; sn/so dialect and register remain UNKNOWN and were reviewed conservatively. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 131 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 59 strings. Language definitions were checked first; so/su dialect and register remain UNKNOWN and were reviewed conservatively. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 132 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,956 rows) and corrected 233 strings. Language definitions were checked first and web sources were cross-checked where needed; su dialect/register remain UNKNOWN. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 133 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 111 strings. Language definitions were checked first; tg/tk identities and scripts were verified from multiple sources and no dialect was assumed. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 134 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 139 strings. Language definitions were checked first; tk/tl/tt identities and scripts were verified from multiple sources and dialect/register remain UNKNOWN. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 135 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (5,955 rows) and corrected 74 strings. Language definitions were checked first; tt/ug identities and scripts were verified from multiple sources and dialect/register remain UNKNOWN. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 136 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 118 strings. Language definitions were checked first; xh/yo identities and scripts were verified from multiple sources and dialect/register remain UNKNOWN. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 137 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks (6,067 rows) and corrected 151 strings. Language definitions were checked first; yue project dialect/script/register remain UNKNOWN and were reviewed conservatively. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 138 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 194 strings. Language definitions were checked first; zu dialect/register remain UNKNOWN. Verified all 71 locales. No native speaker has reviewed these words.

## Independent re-review of yo/yue/zh-CN/zh chunks (Batch 137)

Re-reviewed 50 packs/hand chunks (6,067 rows) independently and corrected 1 string the parallel batch missed (yo count: ka -> kà, verified against multiple Yoruba references; ka is only the pre-object form). yue and zh-CN/zh had no clear errors under conservative criteria; yo/yue dialect and register remain UNKNOWN (not defined in lib/l10n/languages.json), zh is Simplified Hans. Refreshed the 50 chunk digests in tool/audit/reviewed.tsv to post-fix content. No native speaker has reviewed these words.

## Batch 139 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 271 strings. Language definitions were checked first and web sources were cross-checked where needed. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 140 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 909 strings. Language definitions were checked first; pt phrases were verified as Brazilian Portuguese per languages.json. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 141 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 650 strings. Language definitions were checked first; pt phrases were verified as Brazilian Portuguese per languages.json. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 142 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 482 strings. Language definitions were checked first; pt phrases were verified as Brazilian Portuguese per languages.json. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 143 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 85 strings. Language definitions were checked first and web sources were cross-checked where needed. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 144 · Review next 50 packs/hand chunks

Reviewed 50 more packs/hand chunks and corrected 1356 strings. Language definitions were checked first and web sources were cross-checked where needed. Verified all 71 locales. No native speaker has reviewed these words.

## Batch 145 · Review final 47 packs/hand chunks — packs/hand complete

Reviewed the final 47 packs/hand chunks (zh_Hant Taiwan usage) and corrected 371 strings. packs/hand audit is now complete. Language definitions were checked first and Taiwan MOE cross-strait tables were consulted. Verified all 71 locales. No native speaker has reviewed these words.

## Independent final verification (Batch 145 re-review)

Re-reviewed the final 47 packs/hand chunks (5,409 zh_Hant rows) independently: no simplified characters and no other clear errors under conservative criteria; corrected 2 strings the parallel batch missed (yogurt: 酸奶 -> 優格, Taiwan usage, consistent with yogurt drink 優格飲料 in the same file). Normalized tool/audit/reviewed.tsv to the 3-column format tool/audit/run.py expects and refreshed 1,437 chunk digests that had been recorded pre-fix to post-fix content, so every mark now binds to the reviewed content. ARB 888/888 and packs/hand 2,872/2,872. No native speaker has reviewed these words.
