# Learning journey measurement — what is proven, what is UNKNOWN

Written 2026-12-24. There is no real learner yet, so nothing here claims
that a human learned, returned or stayed. Those stay **UNKNOWN** until a
human does. What this change does is make every part of that claim
measurable before the human arrives, and price the machinery in numbers
that can be re-run.

## 1. The journey, simulated whole

`test/unit/languages/journey_simulation_test.dart` walks the full path —
sentence → documented verb cell → one question about that cell → back to
the list with level, search, verb filter and scroll offset unchanged —
for a representative sample: de, es, fr, ru, tr, fa, hi, ja, ko, zh
ready; ar honest absence (unvocalised sentences, vocalised tables);
a stale span dropped; a removed cell named missing; a single-column
table reading-only. 14 cases, each timed over 200 walks and printed in
microseconds per walk by CI. The widget journey test
(`sentence_verb_journey_test.dart`) already proves the route stays
mounted; this proves the domain chain under it across scripts and
evidence kinds (`phrase`, `form`, `column_uniform`). First CI run:
10 ready, 4 honest non-question, 14 cases, all passing.

**Measured on the built packs, 2026-12-24:** 81 languages, 405,000
sentences, **0 carrying `verb_links`**. The generator measured 14.2%
coverage (section_order.dart), but that merge has not reached the built
content-v2 packs, so on today's packs the verb chip cannot appear and
the new filter chip honestly shows 0 and stays disabled. Merging
`verb_links` into the pack build is the pack path's work, not this
branch's; until it lands, the journey is proven in simulation and
absent in shipped content. That is the single largest gap between the
measured design and the learner's phone.

## 2. Pack performance, reproducible

`tool/pack_perf.py <content-v2 dir>` — medians over repeated runs, memory
in its own pass so the instrument does not price itself. Measured
2026-12-24 on the local built packs (this machine, not a phone; phone
numbers stay UNKNOWN until measured on one):

| lang | files | MB | records | gunzip | parse | open-all | slowest file |
|---|---|---|---|---|---|---|---|
| de | 21 | 2.03 | 33,173 | 55 ms | 360 ms | 414 ms | verbs_tier2 97 ms, peak ~5.1 MB |
| ar | 20 | 2.07 | 32,280 | 56 ms | 362 ms | 417 ms | verbs_tier2 116 ms, peak ~6.8 MB |
| ja | 22 | 2.31 | 33,601 | 61 ms | 490 ms | 551 ms | verbs_tier2 164 ms, peak ~8.5 MB |
| zh | 22 | 2.46 | 33,899 | 59 ms | 417 ms | 476 ms | verbs_tier2 142 ms, peak ~9.3 MB |
| ru | 22 | 2.22 | 33,210 | 53 ms | 377 ms | 430 ms | verbs_tier2 91 ms, peak ~5.6 MB |
| es | 21 | 2.16 | 33,284 | 60 ms | 413 ms | 473 ms | verbs_tier2 129 ms, peak ~7.0 MB |

Manifest: 538,034 bytes, 81 languages, parse median 6.7 ms. The app
opens one section file at a time, so the learner-facing number is the
single-file row, not open-all: sentences parse in ~150–210 ms here,
a verb tier in ~90–165 ms. `verbs_tier2` is the slowest and heaviest
file in every sampled language; if a phone budget ever bites, that file
is where it bites first.

## 3. Behaviour counted on the device only

`local_behaviour.dart` + `behaviour_repository.dart`: lesson/review
started vs completed, returns after absence (gap ≥ 2 civil days) and
longest gap, and the verb-journey funnel (opened / answered / returned).
Aggregate only — no identifier, no sentence, no verb, no time finer
than a civil day, no analytics library, no network import; a test checks
that structure in the source. Two-slot CRC persistence like the return
state. Rates over zero sessions return null: unknown, not 0%.
Wired into the lesson player and the sentence-verb page. No visible
text was added, so no locale owes a translation.

## 4. Learner-visible improvements in this change

- **Verb-linked sentences findable in one tap.** They are a measured
  minority (14.2%, seven languages under 5%); scrolling 5,000 rows for
  one was the old discovery path. The filter chip carries the true
  count and disables itself at zero.
- **Sentence search stops refolding 10,000 strings per keystroke.**
  `SentenceSearchIndex` folds once per list; the journey test prices
  indexed against naive over 5,000 sentences and asserts the index wins.
  First CI run: index build 22 ms once, then 891 µs/query against
  5,312 µs/query naive — about six times faster per keystroke.
- **Browse state is a value** (`SentenceBrowseState`), so "back where
  you left it" is an equality a test can state, not a hope about loose
  fields.

## UNKNOWN, stated plainly

- Whether a human learns from the journey, returns tomorrow, or finds
  the dose right: UNKNOWN, no learner exists. The counters above are
  how that stops being unknown, on the device, when one does.
- Phone performance: UNKNOWN. Every millisecond here is this machine.
- Naturalness of any sentence or table: UNKNOWN, no native reviewer.
- `verb_links` in shipped packs: measured 0/405,000 today; the merge
  belongs to the pack build path.
