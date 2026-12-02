import json
import shutil
import tempfile
import unittest
from pathlib import Path

from tools.validate_content import EXAMPLE, validate


class ContentTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / 'copy'
        shutil.copytree(EXAMPLE, self.root)
        self.path = self.root / 'defs/brake.json'
        self.data = json.loads(self.path.read_text())

    def invalid(self, fragment):
        self.path.write_text(json.dumps(self.data))
        with self.assertRaisesRegex(ValueError, fragment):
            validate(self.root)

    def test_examples(self):
        self.assertEqual(set(validate(self.root)), {'ability.brake', 'challenge.zone_stop'})

    def test_localization(self):
        (self.root / 'locale/en.json').write_text('{}')
        self.invalid('missing')

    def test_dependency(self):
        self.data['requires'] = ['ability.absent']
        self.invalid('missing dependency')

    def test_cycle(self):
        self.data['requires'] = ['ability.brake']
        self.invalid('cycle')

    def test_invalid_number(self):
        self.data['rules'][0]['effects'][0]['value'] = True
        self.invalid('ratio')

    def test_inconsistent_conditions(self):
        self.data['rules'][0]['none'] = ['rolling']
        self.invalid('incompatible')

    def test_reward_farming(self):
        rule = self.data['rules'][0]
        rule.update(on='rolling_tick', effects=[{'op': 'restore_strokes', 'value': 1}])
        self.invalid('every physics tick')

    def test_duplicate_id(self):
        shutil.copy(self.path, self.root / 'defs/copy.json')
        self.invalid('duplicate id')

    def test_unknown_field(self):
        self.data['probabilty'] = 1
        self.invalid('expected fields')

    def test_no_script_dispatch(self):
        self.data['rules'][0]['effects'][0]['op'] = 'run_script'
        self.invalid('unknown effect')
