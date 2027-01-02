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


class RequestPrivacyTest(unittest.TestCase):
    def test_key_stays_out_of_url_and_redirects(self):
        from unittest.mock import patch
        from urllib.request import HTTPRedirectHandler

        for body in (None, {"text": "test"}):
            with patch.object(translator, "open_provider") as send:
                send.return_value.__enter__.return_value.read.return_value = b'{}'
                translator.http_json("https://generativelanguage.googleapis.com/v1beta/models",
                                     payload=body, api_key="sample")
                request = send.call_args.args[0]
                self.assertNotIn("sample", request.full_url)
                self.assertEqual(request.get_header("X-goog-api-key"), "sample")
                redirect = HTTPRedirectHandler().redirect_request(
                    request, None, 302, "Found", {}, "https://example.org/")
                self.assertFalse(redirect.has_header("X-goog-api-key"))


class CandidateTests(unittest.TestCase):
    def setUp(self):
        self.ring = translator.KeyRing(["sample"])
        self.model = translator.APPROVED_MODELS[0]
        self.en = ["en", "en_0001", "1", "noun", "home", "garden", "زهرة", "flower", ""]
        self.fr = ["fr", "fr_0002", "1", "noun", "home", "garden", "شجرة", "arbre", ""]
        self.store = defaultdict(dict)
        self.store['fr']['home', 'garden', 'شجرة'] = self.fr

    def test_wrong_model_and_endpoint_never_send(self):
        from unittest.mock import patch
        with patch.object(translator, 'open_provider') as send:
            with self.assertRaises(ValueError):
                translator.call_gemini(self.ring, 'unlisted', 'test')
            for url in ('https://example.org/v1beta/models',
                        'https://generativelanguage.googleapis.com/other'):
                with self.assertRaises(ValueError):
                    translator.http_json(url, api_key='sample')
            send.assert_not_called()

    def test_only_allowlisted_models_in_priority_order(self):
        from unittest.mock import patch
        entries = [{'name': f'models/{name}', 'supportedGenerationMethods': ['generateContent']}
                   for name in ('unlisted', translator.APPROVED_MODELS[-1], self.model)]
        with patch.object(translator, 'http_json', return_value={'models': entries}):
            actual = [name for _, name, _ in translator.discover_models(self.ring)]
        self.assertEqual(actual, [self.model, translator.APPROVED_MODELS[-1]])

    def translate(self):
        return translator.translate_language(self.ring, [self.model], 'fr', 'français',
                                             [self.en], self.store, 1, 0)

    def test_invalid_target_and_ambiguous_or_missing_index_are_retried(self):
        from unittest.mock import patch
        ok = {'i': 1, 'target': 'fleur', 'pron': 'legacy'}
        responses = [[{'i': True, 'target': 'missing'}, {'i': []}, {'i': 1, 'target': None}],
                     [ok, {'i': 1, 'target': 'arbre'}], [ok]]
        with patch.object(translator, 'call_gemini', side_effect=responses) as fake:
            self.assertEqual(self.translate(), (1, 0))
            self.assertEqual(fake.call_count, 3)
        row = self.store['fr']['home', 'garden', 'زهرة']
        self.assertEqual(row[7:], ['fleur', ''])
        self.assertEqual(row[1], 'fr_0003')
        self.assertEqual(self.store['fr']['home', 'garden', 'شجرة'], self.fr)

    def test_caps_and_schema(self):
        from unittest.mock import patch
        with patch.object(translator.levels, 'lang_cap', return_value={'max_items': 1}), \
                patch.object(translator, 'call_gemini') as send:
            self.assertEqual(self.translate(), (0, 0))
            send.assert_not_called()
        for malformed in ['new,columns\n', ','.join(translator.HEADER) + '\nfr,no-width\n']:
            with self.assertRaises(ValueError):
                translator.read_csv_text(malformed, self.store)
        self.assertFalse(translator.validate_item('fr', 'two\nlines', '')[0])
        self.assertFalse(translator.validate_item('fr', 'φotographie', '')[0])

    def test_translation_logs_do_not_repeat_response_content(self):
        from contextlib import redirect_stdout
        from unittest.mock import patch
        output = io.StringIO()
        with patch.object(translator, 'call_gemini', side_effect=OSError('private details')), \
                redirect_stdout(output):
            self.assertEqual(self.translate(), (0, 1))
        self.assertNotIn('private details', output.getvalue())

    def test_pack_updates_add_only_and_remove_obsolete_field_values(self):
        import json
        import master_sync
        with tempfile.TemporaryDirectory() as work:
            folder = Path(work)
            before = {'lang': 'en', 'items': {'home.garden.flower': 'flower',
                                              'home.garden.tree': 'tree'}}
            (folder / 'en.json').write_text(json.dumps(before))
            old = {'lang': 'fr', 'items': {'home.garden.flower': 'fleur'}, 'pron': {'old': 'legacy'}}
            (folder / 'fr.json').write_text(json.dumps(old))
            self.store['en']['home', 'garden', 'زهرة'] = self.en
            self.store['en']['home', 'garden', 'شجرة'] = [*self.en[:6], 'شجرة', 'tree', '']
            self.store['fr']['home', 'garden', 'زهرة'] = [*self.fr[:6], 'زهرة', 'rose', '']
            for i in range(650):
                self.store['fr']['other', 'other', str(i)] = self.fr
            master_sync.update_packs(folder, self.store)
            loaded = json.loads((folder / 'fr.json').read_bytes())
            self.assertEqual(loaded['items'], {'home.garden.flower': 'fleur', 'home.garden.tree': 'arbre'})
            self.assertEqual(loaded['pron'], {})
            self.assertEqual(json.loads((folder / 'en.json').read_bytes()), before)
            self.assertEqual(json.loads((folder / 'ar.json').read_bytes())['items']['home.garden.tree'],
                             'شجرة')
