import json
import shutil
import tempfile
import unittest
from pathlib import Path
from tools.validate_content import validate_foundation


class FoundationTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        base = Path(tmp.name)
        self.root = base / 'content'
        self.path = self.root / 'foundation'
        shutil.copytree('content/foundation', self.path)
        shutil.copytree('locales', base / 'locales')

    def test_stat_item(self):
        path = self.path / 'items.json'
        items = json.loads(path.read_text())
        items['extra'] = dict(items['wave'], shop_price=7)
        path.write_text(json.dumps(items))
        validate_foundation(self.root)

    def test_reject(self):
        for file, key, field, value in [
            ('balls','plain','trait','script'), ('abilities','jump','handler','unknown'),
            ('items','amp','name','no.key'), ('items','amp','icon','../private'),
            ('items','wave','shop_price',0), ('items','wave','rarity','unknown'),
            ('items','wave','script','test'), ('courses','yard','tee',[-1,5]),
            ('runs','dock','next','dock'), ('runs','dock','course','missing'),
            ('runs','shop_a','roll',2), ('runs','shop_b','type','boss'),
        ]:
            with self.subTest(file=file, key=key, field=field):
                path = self.path / (file+'.json')
                original = path.read_text()
                data = json.loads(original)
                data.get('nodes', data)[key][field] = value
                path.write_text(json.dumps(data))
                with self.assertRaises(ValueError):
                    validate_foundation(self.root)
                path.write_text(original)
