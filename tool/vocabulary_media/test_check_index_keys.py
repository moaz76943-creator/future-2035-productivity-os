import gzip, json, tempfile, unittest
from pathlib import Path

import check_index_keys
from check_index_keys import check, slug

check_index_keys.KNOWN_ORPHANS = set()
check_index_keys.KNOWN_COLLISIONS = set()
check_index_keys.KNOWN_HOLDS_WITHOUT_ITEM = set()

class CheckIndexKeysTest(unittest.TestCase):
    def _files(self, items, extra_concepts=(), holds=None):
        tmp = Path(tempfile.mkdtemp())
        concepts = tmp / "concepts.jsonl.gz"
        with gzip.open(concepts, "wt", encoding="utf8") as f:
            f.write(json.dumps({"branch": "home.furniture", "en": "chair"}) + "\n")
            for branch, en in extra_concepts:
                f.write(json.dumps({"branch": branch, "en": en}) + "\n")
        index = tmp / "index.json"
        data = {"items": items}
        if holds is not None:
            data["locale_holds"] = holds
        index.write_text(json.dumps(data), encoding="utf8")
        return str(concepts), [str(index)]

    def test_slug_matches_dart_picture_key(self):
        self.assertEqual(slug("  T-shirt "), "t_shirt")
        self.assertEqual(slug("3D printer"), "3d_printer")

    def test_matched_key_passes_and_new_orphan_fails(self):
        concepts, indexes = self._files({"home.furniture.chair": "id-1"})
        self.assertEqual(check(concepts, indexes), [])
        concepts, indexes = self._files({"home.furniture.chair": "id-1",
                                          "home.furniture.ghost": "id-2"})
        self.assertEqual(len(check(concepts, indexes)), 1)

    def test_duplicate_image_id_fails(self):
        concepts, indexes = self._files({"home.furniture.chair": "id-1",
                                          "home.furniture.table": "id-1"})
        self.assertTrue(any("duplicate" in p for p in check(concepts, indexes)))


class NegativeGuardTest(unittest.TestCase):
    def _files(self, items, **kw):
        return CheckIndexKeysTest._files(self, items, **kw)

    def test_new_collision_fails(self):
        concepts, indexes = self._files(
            {"home.furniture.chair": "id-1"},
            extra_concepts=[("home.furniture", "chair,")])
        self.assertTrue(any("collision" in p for p in check(concepts, indexes)))

    def test_hold_without_item_fails(self):
        concepts, indexes = self._files(
            {"home.furniture.chair": "id-1"},
            holds={"af": ["home.furniture.ghost"]})
        self.assertTrue(any("hold" in p for p in check(concepts, indexes)))

    def test_stale_known_orphan_fails(self):
        check_index_keys.KNOWN_ORPHANS = {"home.furniture.gone"}
        try:
            concepts, indexes = self._files({"home.furniture.chair": "id-1"})
            self.assertTrue(any("stale" in p for p in check(concepts, indexes)))
        finally:
            check_index_keys.KNOWN_ORPHANS = set()

if __name__ == "__main__":
    unittest.main()
