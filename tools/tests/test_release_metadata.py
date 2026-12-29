import re
import unittest
from pathlib import Path

from ci.godot import project_build


class ReleaseMetadata(unittest.TestCase):
    def test_links_and_scope(self):
        config = dict(re.findall(r'^config/(\w+)="([^"]+)"$', Path("project.godot").read_text(), re.M))
        readme = Path("README.md").read_text()
        build = project_build()
        tag = f"v{config['version']}-build.{build}"
        self.assertIn(f"/download/{tag}/Hafengruen-B{build}.ipa", readme)
        self.assertIn(f"/download/{tag}/SHA256SUMS.txt", readme)
        self.assertIn("/tag/" + config["gameplay_base"], readme)
        self.assertIn(config["test_topic"], readme)
        self.assertIn(len(config["test_points"].split(" · ")), range(3, 6))
