import csv
import io
import tempfile
import unittest
from collections import defaultdict
from pathlib import Path

import translate_all_langs as translator


class MasterCsvTest(unittest.TestCase):
    def test_empty_and_legacy_pronunciations_survive_as_blank_fields(self):
        source = io.StringIO()
        writer = csv.writer(source)
        writer.writerow(translator.HEADER)
        rows = [
            ["fr", "fr_001", "1", "noun", "home", "garden", "زهرة", "fleur", ""],
            ["en", "en_002", "1", "noun", "home", "garden", "شجرة", "tree", "legacy"],
        ]
        writer.writerows(rows)
        store = defaultdict(dict)
        self.assertEqual(translator.read_csv_text(source.getvalue(), store), 2)
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "master.csv"
            translator.save_master(store, str(path))
            with path.open(encoding="utf-8", newline="") as stream:
                result = list(csv.reader(stream))
        self.assertEqual(result[0], translator.HEADER)
        self.assertCountEqual(result[1:], [row[:8] + [""] for row in rows])

    def test_translation_preserves_script_validation_without_ipa(self):
        self.assertEqual(translator.validate_item("fr", "fleur", "legacy"), (True, ("fleur", "")))
        self.assertFalse(translator.validate_item("ja", "flower", "")[0])
        self.assertFalse(translator.validate_item("fr", "", "")[0])
