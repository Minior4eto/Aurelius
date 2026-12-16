"""Storage-layer tests for tools/settings.py. No visible bar is involved."""
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "tools" / "settings.py"


class Settings(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.env = dict(os.environ, XDG_CONFIG_HOME=scratch.name)
        self.path = Path(scratch.name) / "aurelius" / "preferences.json"

    def run_tool(self, *args):
        return subprocess.run([sys.executable, "-B", str(SCRIPT), *args],
                              env=self.env, capture_output=True, text=True)

    def height(self):
        result = self.run_tool("get", "bar.height")
        self.assertEqual(result.returncode, 0, result.stderr)
        return int(result.stdout)

    def test_default_does_not_create_a_file(self):
        self.assertEqual(self.height(), 34)
        self.assertFalse(self.path.exists())

    def test_34_to_32_to_34(self):
        for value in (34, 32, 34):
            self.assertEqual(self.run_tool("set", "bar.height", str(value)).returncode, 0)
            self.assertEqual(self.height(), value)
            self.assertEqual(json.loads(self.path.read_text()),
                             {"version": 1, "bar": {"height": value}})

    def test_invalid_input_preserves_the_file(self):
        self.run_tool("set", "bar.height", "32")
        before = self.path.read_bytes()
        for args in (("bar.height", "23"), ("bar.height", "65"), ("bar.height", "-1"),
                     ("bar.height", "32.5"), ("bar.height", "tall"), ("bar.height", ""),
                     ("bar.width", "32")):
            with self.subTest(args=args):
                self.assertEqual(self.run_tool("set", *args).returncode, 1)
                self.assertEqual(self.path.read_bytes(), before)

    def test_bad_file_is_never_overwritten(self):
        self.path.parent.mkdir(parents=True)
        for text in ("{", '{"version": 2, "bar": {"height": 34}}',
                     '{"version": true, "bar": {"height": 34}}',
                     '{"version": 1, "bar": {"height": true}}',
                     '{"version": 1, "bar": {"height": 34}, "extra": 1}'):
            with self.subTest(text=text):
                self.path.write_text(text)
                self.assertEqual(self.run_tool("set", "bar.height", "32").returncode, 1)
                self.assertEqual(self.path.read_text(), text)

    def test_symlink_is_refused(self):
        self.path.parent.mkdir(parents=True)
        target = self.path.parent / "generated.json"
        target.write_text('{"version": 1, "bar": {"height": 34}}')
        self.path.symlink_to(target)
        self.assertEqual(self.run_tool("set", "bar.height", "32").returncode, 1)
        self.assertTrue(self.path.is_symlink())

    def test_concurrent_writers_leave_one_valid_file(self):
        writers = [subprocess.Popen([sys.executable, "-B", str(SCRIPT), "set", "bar.height", str(v)],
                                    env=self.env) for v in range(30, 50)]
        self.assertEqual([w.wait() for w in writers], [0] * 20)
        self.assertIn(self.height(), range(30, 50))
        self.assertEqual(sorted(p.name for p in self.path.parent.iterdir()),
                         ["preferences.json", "preferences.lock"])


if __name__ == "__main__":
    unittest.main()
