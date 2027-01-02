# Vocabulary media index compatibility

Production still uses the original format-1 pair at `content-packs/vocabulary/app_media_index.json` and `app_media_index_512.json`. This change does not rewrite those indexes or any assets. Per-scale v1 roots retain the 1 MiB cap.

For larger catalogs, the application understands format 2: a root lists at most 256 two-hex-digit buckets for a fixed generation. Buckets use the low byte of FNV-1a over the exact ASCII concept key. Root filenames stay unchanged. A requested shard is fetched from the same fixed repository and directory, with its name derived from the optional scale, validated generation, and bucket. Each shard is individually restricted to 256 KiB and at most 512 keys. A root itself is capped at 16 KiB for format 2. The client retains at most eight parsed shards and does not eagerly load the others. The same 50 MiB file cache includes roots, shards and pictures.

Validate the real v1 pair and stage the migration locally (never overwrite the live root pair from the writer):

```sh
python tool/vocabulary_media/shard_indexes.py \
  content-packs/vocabulary/app_media_index.json \
  content-packs/vocabulary/app_media_index_512.json \
  --out /tmp/deep-focus-media-v2
python -m unittest discover -s tool/vocabulary_media
```

When approved, deploy the format-2-capable app before changing the remote format. Publish the immutable generation shards first, verify the file listing, and update both small roots together. Do not edit published shard bytes in place. Keep previous generations for at least the supported offline window. The root generation must match between display and zoom; partial deployments fall back to the primary size. Do not remove the prior version or change assets in this draft.

The Flutter tests under `test/widget/flashcards/final_catalog_review_images_test.dart` require the catalog and true ZIP files in the checkout. They use real exact-key ranges and a controlled HTTP fixture, not an Android device or deployed network endpoint. Keep this v1 integration fixture available when switching the live catalogs to v2.
