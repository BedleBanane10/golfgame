import pathlib
import re
import subprocess
import sys
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parents[1] / "agent_log.py"


class AgentLogTests(unittest.TestCase):
    def run_command(self, code, *args):
        result = subprocess.run(
            [sys.executable, str(SCRIPT), *args, "--", sys.executable, "-c", code],
            capture_output=True, text=True, check=False,
        )
        match = re.search(r"raw log: (.*); lines: ", result.stdout)
        self.assertIsNotNone(match)
        path = pathlib.Path(match.group(1))
        self.addCleanup(path.unlink, missing_ok=True)
        return result, path.read_text()

    def test_success_short(self):
        result, raw = self.run_command("print('ok')")
        self.assertEqual(result.returncode, 0)
        self.assertIn("ok", result.stdout)
        self.assertEqual(raw.strip(), "ok")

    def test_failure_bounded(self):
        result, raw = self.run_command(
            "import sys; [print(i) for i in range(10)]; print('failure', file=sys.stderr, flush=True); sys.exit(7)",
            "--head", "2", "--tail", "2",
        )
        self.assertEqual(result.returncode, 7)
        self.assertIn("7 lines omitted", result.stdout)
        self.assertIn("failure", raw)
        self.assertIn("9", raw)

    def test_zero_bounds(self):
        result, raw = self.run_command("print('hidden')", "--head", "0", "--tail", "0")
        self.assertEqual(result.returncode, 0)
        self.assertIn("1 lines omitted", result.stdout)
        self.assertNotIn("hidden", result.stdout)
        self.assertIn("hidden", raw)


if __name__ == "__main__":
    unittest.main()
