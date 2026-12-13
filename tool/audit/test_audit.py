"""Small offline regression cases. Run with unittest discover -s tool/audit."""
from pathlib import Path
from unittest import TestCase

from run import Content, SIZE, scan


class AuditTest(TestCase):
    @classmethod
    def setUpClass(cls):
        cls.content = Content()

    def check(self, path, data):
        return scan(Path(path), data.encode(), self.content)

    def test_csv_round_trip_never_rewrites_input(self):
        raw = '\ufeffbranch,en,id,fr\r\na,"hello, there",halo,\r\nb,"two\nlines",,mot\r\n'
        result = self.check('hand/test.csv', raw)
        self.assertEqual(result['count'], 2)
        self.assertFalse(result['findings'])

    def test_script_rules_include_pack_only_scripts_and_sparse_rows(self):
        raw = 'branch,en,km,am,my,vi\na,garden,example,example,example,φongtranslation\n'
        result = self.check('hand/sample.csv', raw)
        self.assertEqual({x[1] for x in result['findings'] if x[-1] == 'script'},
                         {'km', 'am', 'my', 'vi'})

    def test_latin_lookalike_in_a_long_cyrillic_phrase(self):
        raw = ('branch,en,mk\n'
               'a,I do not know yet,Сè уште не знам\n'
               'a,I do not know yet,Сѐ уште не знам\n'
               'a,SIM card,SIM картичка\n')
        self.assertEqual(self.check('hand/sample.csv', raw)['findings'],
                         [[2, 'mk', 'vocabulary', 'script']])

    def test_invalid_format(self):
        for name, raw in [('test.csv', 'branch,en,id\na,"unfinished'),
                          ('test.json', '{"x":1,"x":2}'),
                          ('built/lang.json', '{"count":1,"items":[]}')]:
            self.assertEqual(self.check(name, raw)['findings'][0][2], 'format')

    def test_width_pronunciation_and_encoding(self):
        raw = 'lang,id,lvl,pos,main,sub,ar,target,pron\nde,1,1,n,a,b,,das Haus,invalid\nde,2'
        findings = self.check('test.csv', raw)['findings']
        self.assertEqual([x[-1] for x in findings], ['pronunciation', 'width'])
        self.assertTrue(scan(Path('bad.csv'), b'\xff', self.content)['findings'])

    def test_overlay_and_placeholders(self):
        raw = '{"@@locale":"en_GB","repeatUnitDays":"{count, plural, other{days}}"}'
        self.assertFalse(self.check('app_en_GB.arb', raw)['findings'])
        changed = self.check('app_en_GB.arb', raw.replace('count', 'value'))
        self.assertIn('placeholders', [x[-1] for x in changed['findings']])

    def test_changed_chunk_only(self):
        raw = 'branch,en,fr\n' + 'a,green,vert\n' * SIZE
        first = self.check('test.csv', raw + 'a,red,rouge')['hashes']
        second = self.check('test.csv', raw + 'a,blue,bleu')['hashes']
        self.assertEqual(len(first[0]), 12)
        self.assertEqual(first[0], second[0])
        self.assertNotEqual(first[1], second[1])
        self.assertNotEqual(first[0], self.check('test.csv', raw.replace('fr', 'es'))['hashes'][0])

    def test_redaction_and_limit(self):
        result = self.check('sample.kt', 'val password = "exampleOnly"\n' + 'x\n' * 399)
        self.assertEqual({x[-1] for x in result['findings']}, {'size', 'credentials'})
        self.assertNotIn('exampleOnly', str(result))
