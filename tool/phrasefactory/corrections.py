"""Confirmed fixes found by the automatic check (language, English seed) -> corrected text.
Applied by ingest.py. The same cells may still be wrong in the already merged content packs: see docs/NEEDS_NATIVE_REVIEW.md."""
FIXES = {
    ('de', 'does it contain milk'): 'Enthält es Milch',          # was 'Enthält das Milch' (article/gender error)
    ('sk', 'is there a toilet nearby'): 'Je tu blízko toaleta',  # was 'poblízku' (not Slovak)
    ('sl', 'my back hurts'): 'Boli me hrbet',                    # was 'Bolí me' (accent not Slovenian)
}
