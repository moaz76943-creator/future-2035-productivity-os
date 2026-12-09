# Native-speaker review sheets

One CSV per language (`<code>.csv`): a seeded random sample (up to 150) of the words written by hand in `packs/hand/`.
Columns: `key, en, ar, word, ok, correction, note`.

How to review (about 20 minutes per language):
1. Open the file in a spreadsheet (UTF-8). Compare `word` with `en` and the Arabic meaning `ar`.
2. Put `y` in `ok` when the word is natural and correct for an everyday learner; otherwise `n` and the right word in `correction`.
3. Send the file back. Corrections go to `packs/hand/` as a new CSV (`branch,en,<code>`) after `hand.run` checks.

Priority order (lowest confidence first): zh_Hant, si, ka, hy, kk, ky, uz, mn, be, az, then ta te kn ml gu mr pa ne bn, then the rest.
Regenerate with `python3 tool/handwork/review_export.py <content-packs>/packs docs/review --n 150`.
Heuristic hints for reviewers: `docs/QUALITY_SCAN.md` (`tool/handwork/quality_scan.py`).
