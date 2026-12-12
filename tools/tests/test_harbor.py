import json
import shutil
import tempfile
import unittest
from pathlib import Path

from tools.validate_content import validate_harbor


class HarborTests(unittest.TestCase):
    def test_real_definitions(self):
        validate_harbor(Path('content'))

    def test_invalid_definitions(self):
        for file, old, new in [('courses', 'shop', 'other'), ('economy', 'brass', 'script'),
                               ('courses', 1.4, -1), ('economy', 1.15, -2)]:
            with self.subTest(old=old), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp) / 'content'
                shutil.copytree('content', root)
                path = root / (file+'.json')
                path.write_text(path.read_text().replace(json.dumps(old), json.dumps(new)))
                with self.assertRaises(ValueError):
                    validate_harbor(root)
