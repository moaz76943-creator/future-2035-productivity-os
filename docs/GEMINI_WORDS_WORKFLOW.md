# Gemini word batches — how we work (owner rules, 2026-12-12)

Goal: raise the weak languages toward ~7,300 of 7,357 concepts (see `packs/language_goals.json`, `python3 tool/ai/packs/goal_status.py`).
Writers are Gemini or native speakers. Claude never writes si ky jv am km my ps ig om yo ha or Hebrew. No native speaker has reviewed any word: every report says so.

## Loop (Claude does everything except sending files to Gemini)
1. `python3 tool/ai/packs/wordindex.py build .`
2. `python3 tool/ai/packs/make_gemini_requests.py "pa,te,..." OUT_DIR gemini_rN [exclude.txt]` -> numbered files (120 rows, prompt inside). Send them to the owner with SendUserFile, one file per message part, numbered.
3. Owner pastes each file into Gemini and returns `gemini_rN_NN_of_MM_completed.csv`. Check that EVERY number came back (round 2 lost B-08, B-09) and that no file arrived twice (22_of_24 came twice).
4. `python3 tool/ai/packs/import_gemini.py NAME "glob" OUT` -> fill_lines -> `freq_build.py fill ... --phrases --fresh` (NAME new, run ONCE; a second run with the same NAME sees its own output and overwrites it).
5. Review: read the accepted cells of Latin-script languages; blank doubtful ones and append them to `packs/held/NAME.csv` (reason "review doubt"). Non-Latin languages: only script/format/copy checks are possible, say so.
6. `python3 tool/check_data_safety.py`, `git push -q --force origin <session branch>`, `bash tool/ship_words.sh "words: ..."` (expect "PR N" and "true").

## Mistakes found in earlier Gemini files (check for them every time)
- Wrong Arabic hint (old plans): e.g. "in conclusion" had أين تسكن, "meanwhile" كيف تسير الأمور, "i am an only child" كانت مفاجأة حقيقية. The English is the truth; the translation must follow it. `plan()` now prints the most frequent Arabic.
- English word copied into the cell when Gemini was unsure (fil: headlight, windshield, scanner...). Fine for real loanwords, wrong when the concept differs (fil "power strip" = "extension cord").
- Wrong-meaning words: sl halibut = "navadni jezik" (sole), fil mongoose = "munggos" (mung bean), be compass box = "гатоўня" (readiness), eu engage = "engaiatu" (hire), sq haunt = "përndjek" (pursue), sw crisp = "kaukau", mn cottage cheese = Russian "творог".
- Grammar slips: is "mikla harðsperrur" (plural needs "miklar"); az "saat dördün yarısıdır" for 3:30.
- Time words: Swahili counts hours from 6 (3:30 = "saa tisa na nusu", 7:00 = "saa moja"); that is correct, not an error.
- Missing or duplicated files, and files sent without the `_completed` suffix. Always list what arrived against the numbers sent.
- Commas/quotes: phrases containing commas come back quoted; import with csv, never split on commas.
- Concept already held for review or already present in another file: freq_build rejects it ("word already in the language"); this is normal.
