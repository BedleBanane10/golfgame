import unittest
from pathlib import Path
from tools.validate_content import load, validate_builds, validate_trial


class BuildTests(unittest.TestCase):
    def setUp(self):
        self.stock = load(Path("content/economy.json"))["stock"]
        self.catalog = load(Path("content/builds.json"))

    def test_combination(self):
        self.stock["example"] = ["Beispiel", "Test", 2, 1.1]
        self.catalog["definitions"].append(dict(
            id="example", kind="item", rarity="legendary", en="Example",
            rules=[dict(on="equip", op="multiply_drag"), dict(on="equip", op="multiply_capture")]))
        validate_builds(self.catalog, self.stock)

    def test_invalid_rule(self):
        for rule in [dict(on="equip", op="script"), dict(on="equip", op="set_wall"),
                     dict(on="rolling_tick", op="grant_stroke", once="bonus"),
                     dict(on="budget_empty", op="grant_stroke", once="bonus")]:
            with self.subTest(rule=rule), self.assertRaises(ValueError):
                self.catalog["definitions"][0]["rules"] = [rule]
                validate_builds(self.catalog, self.stock)

    def test_duplicate(self):
        self.catalog["definitions"].append(self.catalog["definitions"][0])
        with self.assertRaises(ValueError):
            validate_builds(self.catalog, self.stock)

    def test_trial_rejects_unregistered_operations(self):
        for group, ident in [('items', 'sand'), ('abilities', 'ability.anchor')]:
            trial = load(Path('content/trial.json'))
            trial[group][ident]['op'] = 'script'
            with self.assertRaises(ValueError):
                validate_trial(trial, self.stock)
