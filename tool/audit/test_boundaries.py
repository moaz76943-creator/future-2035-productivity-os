"""Offline file and HTTP policy tests. Never use credentials or a live provider."""
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from urllib.request import Request

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from ai.provider_http import open_provider, _NoRedirect
from runner_paths import project_file


class BoundaryTests(unittest.TestCase):
    def test_project_files(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            (root / 'lib').mkdir()
            (root / 'lib/link').symlink_to(root)
            self.assertEqual(project_file('lib/example.dart', root=root), root / 'lib/example.dart')
            for name in ('/lib/example.dart', 'lib/../private', 'tool/config.env',
                         'lib/link/sample', 'docs/.env', 'assets/key.properties'):
                self.assertIsNone(project_file(name, root=root))

    def test_redirect_denied(self):
        req = Request('https://example.org')
        for code in (301, 302, 303, 307, 308):
            self.assertIsNone(_NoRedirect().redirect_request(
                req, None, code, '', {}, 'https://example.net'))

    @patch('urllib.request.build_opener')
    def test_provider_transport(self, build):
        for url in ('http://example.org', 'https://name@example.org', 'http://127.0.0.1:11434/other'):
            with self.assertRaises(ValueError):
                open_provider(Request(url), 1)
        build.assert_not_called()
        req = Request('https://example.org')
        open_provider(req, 5)
        self.assertIsInstance(build.call_args.args[0], _NoRedirect)
        build.return_value.open.assert_called_once_with(req, timeout=5)
