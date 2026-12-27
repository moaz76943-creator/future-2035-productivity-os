# App vocabulary illustrations
The app's study screen resolves an optional image from the stable **source**
concept key, not a word's spelling, display section or translation. It shows
the image on the answer side only; a card's own attached image takes priority.
A missing image or unavailable network never blocks study. Old pack cards are
eligible only when both displayed labels resolve to the same unique literal pair
in their selected packs. Loose translation fallbacks are deliberately not linked.

**App index:** `app_media_index.json` maps each vetted source key to one image
ID, and an image can belong to exactly one canonical source key (one word or
one sentence). That entry shares its image across all its available
translations. A distinct word, synonym or sentence needs different artwork.
A duplicate copy of the same item in another category does not get a second
mapping. Verify that all manifest image IDs are unique across source keys.
Archive entries describe byte ranges of the verified WebP member in the exact
ZIP, compression method 0 (stored) or 8 (deflate), and decoded byte length.
The five original approved ZIPs are referenced by their verified immutable
commit rather than copied. New approved ZIPs may be stored next to the manifest.
Current primary/zoom index: 1,500 independently curated Dot concepts, including 96 approved sentences
restored from the original archives. Existing bindings were retained; 61 other
previously overlapping keys and 81 awaiting provenance review are not added. All locale holds remain.
Do not overwrite an archive in place; use a new name for a new revision.
Data isn't included in Flutter assets. The first matching answer fetches only the relevant 256 px WebP range.
Zoom fetches its 512 px edition when requested; the bounded app cache is
50 MiB and preserves no whole ZIP on disk. Legacy servers may return a
bounded whole archive in memory as a fallback.

Only link a depicted sense that exists in the catalog. Check both meanings
and canonical keys; exclude policy rejections and superseded designs.
Figures are structural coverage, not a translation quality audit or certification.
This PR does not modify vocabulary translations, user rows, schema or release settings.
