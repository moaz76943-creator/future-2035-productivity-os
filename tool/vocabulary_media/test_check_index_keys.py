import gzip, json, tempfile, unittest
from pathlib import Path

from check_index_keys import check, slug

class CheckIndexKeysTest(unittest.TestCase):
    def _files(self, items):
        tmp = Path(tempfile.mkdtemp())
        concepts = tmp / "concepts.jsonl.gz"
        with gzip.open(concepts, "wt", encoding="utf8") as f:
            f.write(json.dumps({"branch": "home.furniture", "en": "chair"}) + "\n")
        index = tmp / "index.json"
        index.write_text(json.dumps({"items": items}), encoding="utf8")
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

if __name__ == "__main__":
    unittest.main()
