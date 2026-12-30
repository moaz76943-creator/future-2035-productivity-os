# Goal tracks: work / travel / study deepening (R3, 2026-12-30)

Measured live on all 81 languages/lects in `lib/l10n/languages.json`
(track data codes `pa-Arab-PK`/`tg-TJ` map to `pa_Arab`/`tg` there).
No sample: every language was rebuilt and counted; see
`coverage_manifest.json` for per-language before/after.

## Gaps before -> after (identical in 81/81, IDs are shared)

| module | before | after | specialist (per language) |
|---|---|---|---|
| WK1 job search | coll 18, words 103, sent 0, conv 0 | sent 8, words 105 | dialogue 1, phrase 4, task 1 |
| WK2 interview | coll 34, sent 77, words 0, conv 0 | sent 80, words 9 | dialogue 3, phrase 6, task 1 |
| TR6 trip problems | coll 9, conv 16, words 76, sent 0 | sent 14 | dialogue 1, phrase 4, task 1 |
| ST3 subjects/lab | coll 36, sent 20, words 149, conv 0 | sent 27, words 145 | dialogue 1, phrase 2, task 1 |
| ST5 research | coll 7, conv 4, sent 10, words 0 | words 15 | phrase 3, task 1 |
| ST6 organising | coll 39, conv 1, sent 63, words 71 | words 70 (1 moved to ST5) | phrase 3, task 1 |

Total references per language rose by 15 (e.g. en 6337 -> 6352,
fi 6325 -> 6340, si 6331 -> 6346). Zero duplicate references inside a
track, zero banned references, zero missing editorial references in
81/81. Specialist content is 166 items in every language.

## How

`EDITORIAL` in `blueprint.py` lists existing sentence/word IDs read in
English whose topic proves the module. `build_tracks.py` pre-claims
them, moving them out of bloated modules (WK5/WK6/TR1/TR2/TR5/ST1/ST2/
ST3/ST6) into the starved ones. A reference is admitted only if it
exists and is not held in the target language, so there is no English
fallback and no invented counterpart. Doubtful items were left out.

Rebuild (content sources live in the ops tree, not this repo):

```sh
DF_OPS=~/workspace/ops python3 tool/goal_tracks/build_tracks.py <langs...>
python3 tool/goal_tracks/check_goal_tracks.py
```

The rebuilt `tracks_<lang>.json` files feed the content-pack builder
(`goal_tracks` section); merging this branch alone does not change
shipped packs until packs are rebuilt and republished.

## Limits (UNKNOWN / BLOCKED, named)

- No existing dialogue covers WK1/WK2/ST3, so conversation references
  stay 0 there; the authored specialist dialogues above are the cover.
- ST5/ST6 have no specialist dialogue in any language (phrase+task
  only); authoring new dialogues was out of scope (existing content
  only, no invented counterparts).
- Naturalness in every language is UNKNOWN: no native speaker has
  reviewed these references or the specialist items.
- Excluded references (banking dialogues, D0156, C0257/C0554/C0555)
  stay excluded pending the open DECISIONS item; not lifted here.
