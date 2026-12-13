# App vocabulary illustrations
The app's study screen resolves an optional image from the stable **source**
concept key, not a word's spelling, display section or translation. It shows
the image on the answer side only; a card's own attached image takes priority.
A missing image or unavailable network never blocks study. Old pack cards are
eligible only when both displayed labels resolve to the same unique literal pair
in their selected packs. Loose translation fallbacks are deliberately not linked.

**App index:** `app_media_index.json` maps each vetted source key to one image
ID. Genuine synonyms may point to the same image, regardless of language.
Archive entries describe byte ranges of the verified WebP member in the exact
ZIP, compression method 0 (stored) or 8 (deflate), and decoded byte length.
The five original approved ZIPs are referenced by their verified immutable
commit rather than copied. New approved ZIPs may be stored next to the manifest.
Do not overwrite an archive in place; use a new name for a new revision.
Data isn't included in Flutter assets. The first matching card may fetch its
archive; the app keeps at most two small archives in memory, no permanent storage.

Only link a depicted sense that exists in the catalog. Check both meanings
and canonical keys; exclude policy rejections and superseded designs.
Figures are structural coverage, not a translation quality audit or certification.
This PR does not modify vocabulary translations, user rows, schema or release settings.
