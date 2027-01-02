import hashlib
import json
from pathlib import Path
import unittest

from shard_indexes import bucket, build, encoded, MAX_ROOT, MAX_SHARD


def fixture(scale, count):
    items = {f"home.items.sample_{n:05d}": f"id-{n}" for n in range(count)}
    return dict(
        format=1,
        items=items,
        archives={"arc": {"ref": "a" * 40, "name": f"deep-focus-legacy-dual-{scale}-01.zip", "bytes": 4000}},
        files={v: dict(archive="arc", offset=30, length=31, size=31, method=0) for v in items.values()},
        locale_holds={"ar": ["home.items.sample_00000"]},
    )


class ShardTest(unittest.TestCase):
    def test_30k_round_trip_and_caps(self):
        primary, zoom = fixture(256, 30000), fixture(512, 30000)
        self.assertGreater(len(encoded(primary)), 1 << 20)
        docs = build(primary, zoom)
        self.assertEqual(len(docs), 514)
        self.assertEqual(docs, build(primary, zoom))
        for stem, source in (("app_media_index", primary), ("app_media_index_512", zoom)):
            root = json.loads(docs[stem + ".json"])
            self.assertLessEqual(len(docs[stem + ".json"]), MAX_ROOT)
            found = {}
            for slot in root["shards"]:
                data = docs[f"{stem}-{root['generation']}-{slot}.json"]
                self.assertLessEqual(len(data), MAX_SHARD)
                shard = json.loads(data)
                self.assertTrue(all(bucket(k) == slot for k in shard["items"]))
                self.assertFalse(set(found) & shard["items"].keys())
                found.update(shard["items"])
            self.assertEqual(found, source["items"])

    def test_actual_v1_preserves_approved_bindings_and_bounded_conversion(self):
        path = Path("content-packs/vocabulary")
        primary = json.loads((path / "app_media_index.json").read_bytes())
        zoom = json.loads((path / "app_media_index_512.json").read_bytes())
        self.assertEqual(primary["items"], zoom["items"])
        baseline = json.loads(Path("test/fixtures/approved_catalog_baseline.json").read_bytes())
        self.assertEqual(baseline["version"], 1)
        protected = set()
        for group in baseline["groups"]:
            keys = group["keys"]
            self.assertTrue(keys)
            self.assertEqual(len(set(keys)), len(keys))
            self.assertFalse(protected.intersection(keys))
            protected.update(keys)
            for size, index in ((256, primary), (512, zoom)):
                records = []
                for key in keys:
                    card = index["items"][key]
                    f = index["files"][card]
                    a = index["archives"][f["archive"]]
                    records.append([key, card, f["archive"], f["offset"], f["length"],
                                    f["size"], f["method"], a["name"], a["ref"], a["bytes"]])
                digest = hashlib.sha256(json.dumps(records, separators=(",", ":"),
                                                   ensure_ascii=False).encode()).hexdigest()
                self.assertEqual(digest, group[f"sha256_{size}"], group["name"])
        self.assertTrue(protected)
        self.assertEqual(primary["locale_holds"], zoom["locale_holds"])
        for locale, keys in baseline["locale_holds"].items():
            self.assertTrue(set(keys).issubset(primary["locale_holds"][locale]), locale)
        docs = build(primary, zoom)
        self.assertLessEqual(max(map(len, docs.values())), MAX_SHARD)

    def test_wrong_path_and_range_fail_before_output(self):
        primary, zoom = fixture(256, 4), fixture(512, 4)
        primary["archives"]["arc"]["name"] = "../deep-focus-legacy-dual-256-01.zip"
        with self.assertRaisesRegex(ValueError, "filename"):
            build(primary, zoom)
        primary = fixture(256, 4)
        primary["files"]["id-0"]["offset"] = 3999
        with self.assertRaisesRegex(ValueError, "range"):
            build(primary, zoom)


if __name__ == "__main__":
    unittest.main()
