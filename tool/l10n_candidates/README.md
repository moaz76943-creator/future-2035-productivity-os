# Future-language candidates (non-live staging)

Preparation for the language wave Omran approved after the current 81:
Cantonese, Khmer, Burmese, Lao, Pashto, Amharic, Hausa, Yoruba, Somali,
Javanese, Sundanese, Kurdish in both forms (Kurmanji `ku`, Sorani `ckb`),
Sindhi, Turkmen, and the regional deltas `de-CH`, `de-AT`, `es-MX`,
`fr-BE`, `nl-BE`, `sw-KE`. Syriac, Hebrew and Amazigh are banned outright
and appear nowhere here; the checker rejects them by code.

**Nothing here is live.** No candidate is in `lib/l10n/languages.json`
(the 81, untouched), none has an ARB file, and none has any learning
content — no invented words or sentences. A candidate joins the live
scope only after its own gates are complete: full UI translation with
zero English fallback, 15,000 concepts, 5,000 sentences, the verb
section, the extra sections, V2 QA, font coverage, and an on-device TTS
probe. Preparation is not a launch claim.

## What each definition pins down

`candidates.json` records, per candidate: proposed app code and BCP-47
tag, English and native name, ISO 15924 script, writing direction,
dialect scope, register status (`defined` / `unknown` / `blocked`) with
the reason, TTS status, font situation, and named blockers. TTS is
`unknown_device_dependent` for every candidate on purpose: the app speaks
through the phone's own engine (`future_os/tts`), so a voice exists only
where the device has one installed. Availability is probed on a real
device per tag, never claimed from this repo.

## The checker

    python3 tool/l10n_candidates/check_candidates.py
    python3 -m unittest discover -s tool/l10n_candidates -p 'test_*.py'

Support gates (`intl_dates`, `material_texts`, `plural_cats`) are not
trusted from the JSON: the checker re-derives them from
`tool/data/l10n_support.json` and `PLURAL_CATS` in `tool/l10n_common.py`,
and fails if the staging file overstates them, if a missing gate has no
named blocker, if a candidate leaks into the live 81 or gains an ARB
file, if direction disagrees with script, if a delta's region is already
served by a live variant without that duplicate being named, or if any
approved language is missing. It also runs in DF Muse CI.

Pilot: Khmer (`km`) was prepared and checked first — the cleanest
candidate, with intl date data, Material texts and plural categories all
present — then the same definition shape was applied to the full list.

## Current state (measured by the checker)

21 candidates: 15 new languages + 6 regional deltas.
Definition-ready (no blockers): 5 — `km`, `lo`, `am`, `de_CH`, `de_AT`.
Blocked by name: 16. The blockers are decisions and platform gaps, not
missing paperwork:

- Register/scope decisions (no content until decided): Cantonese
  written form, Burmese spoken vs literary register, Pashto AF vs PK,
  Javanese ngoko/krama, Sundanese undak-usuk, Sindhi script/region,
  and the undocumented regional standard of live `sw` (blocks `sw_KE`).
- Duplicate coverage: live `es_419` already claims region MX and uses
  intl `es_MX`; a parallel `es_MX` variant must not be added. Splitting
  MX out is a product decision.
- Platform gaps: 13 candidates lack intl date data and 10 lack framework
  Material/Cupertino texts (English fallback in framework widgets),
  and `yue`/`jv`/`su` lack CLDR plural categories in `PLURAL_CATS`.
  Each is named per candidate in `candidates.json`.

No native speaker has reviewed any of this; definitions rest on the
repo's own support data and standard language facts, and everything
uncertain is marked UNKNOWN/BLOCKED rather than guessed.
