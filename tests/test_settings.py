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
    def test_layouts_preserve_modules_and_dock(self):
        old = json.loads(self.run_tool("state").stdout)["config"]
        del old["dock"]
        old["bar"] = {"height": 32, "layout": "floating"}
        self.path.write_text(json.dumps(old))
        self.assertEqual(self.run_tool("get", "dock.visibility").stdout.strip(), "intelligent")
        self.assertEqual(json.loads(self.path.read_text()), old)
        for key in ("bar.agents", "bar.power", "bar.date", "dock.visibility"):
            self.assertEqual(self.run_tool("set", key, "off").returncode, 0)
            self.assertEqual(self.run_tool("set", key, "bad").returncode, 1)
        for layout in ("full", "islands", "split", "minimal", "floating"):
            self.assertEqual(self.run_tool("set", "bar.layout", layout).returncode, 0)
            state = json.loads(self.path.read_text())
            self.assertEqual({k: state["bar"][k] for k in ("height", "layout", "agents", "date", "power")},
                             dict(height=32, layout=layout,
                                                agents="off", date="off", power="off"))
            self.assertEqual(state["dock"]["visibility"], "off")

    def test_network_migration_and_rollback(self):
        old = json.loads(self.run_tool("state").stdout)["config"]
        del old["bar"]["network"]
        old["bar"]["order"] = "disk,agents,clock,volume,scene,ram,power".split(",")
        self.path.write_text(json.dumps(old))
        original = self.path.read_bytes()
        expected = "disk,agents,clock,network,volume,scene,ram,power"
        self.assertEqual(self.run_tool("get", "bar.order").stdout.strip(), expected)
        self.assertEqual(self.path.read_bytes(), original)
        self.assertEqual(self.run_tool("set", "bar.network", "bad").returncode, 1)
        self.assertEqual(self.run_tool("set", "bar.network", "off").returncode, 0)
        self.assertEqual(self.run_tool("get", "bar.network").stdout.strip(), "off")
        self.assertEqual(self.run_tool("undo").returncode, 0)
        self.assertEqual(json.loads(self.path.read_text())["bar"], old["bar"])
        moved = expected.replace("network,volume", "volume,network")
        self.assertEqual(self.run_tool("set", "bar.order", moved).returncode, 0)
        self.assertEqual(self.run_tool("get", "bar.order").stdout.strip(), moved)
        self.assertEqual(self.run_tool("set", "bar.order", expected).returncode, 0)
        self.assertEqual(json.loads(self.path.read_text())["bar"], old["bar"])

    def test_visual_preferences(self):
        state = json.loads(self.run_tool("state").stdout)
        original = self.path.read_bytes()
        self.assertNotIn("style", json.loads(original))
        self.assertEqual(self.run_tool("get", "style.typeface").stdout.strip(), "serif")
        self.assertEqual(self.path.read_bytes(), original)
        style = dict(typeface="mono", weight="bold", size=120, position="left",
                     material="solid", radius=0)
        state["config"]["style"] = style
        save = ("save", state["revision"], json.dumps(state["config"]))
        self.assertEqual(self.run_tool(*save).returncode, 0)
        self.assertEqual(json.loads(self.path.read_text())["style"], style)
        self.assertEqual(self.run_tool("set", "style.typeface", "sans").returncode, 0)
        self.assertIn("elsewhere", self.run_tool(*save).stderr)
        self.assertEqual(self.run_tool("undo").returncode, 0)
        self.assertEqual(json.loads(self.path.read_text())["style"], style)
        for key, value in (("position", "lower"), ("material", "satin"), ("radius", "32"),
                           ("size", "70"), ("position", "right"), ("position", "center")):
            self.assertEqual(self.run_tool("set", "style."+key, value).returncode, 0)
            self.assertEqual(self.run_tool("get", "style."+key).stdout.strip(), value)

    def test_invalid_visual_preferences_preserve_file(self):
        state = json.loads(self.run_tool("state").stdout)
        original = self.path.read_bytes()
        for key, value in (("size", "69"), ("size", "121"), ("radius", "-1"), ("radius", "33"),
                           ("material", "fog"), ("position", "edge"), ("weight", "ultra"),
                           ("typeface", "custom")):
            self.assertEqual(self.run_tool("set", "style."+key, value).returncode, 1)
        for style in ({}, None, dict(state["config"]["style"], size=True)):
            state["config"]["style"] = style
            self.assertEqual(self.run_tool("save", state["revision"],
                                           json.dumps(state["config"])).returncode, 1)
        self.assertEqual(self.path.read_bytes(), original)

    def test_depth_clock_legacy_save_and_undo(self):
        state = json.loads(self.run_tool("state").stdout)
        self.assertEqual(state["config"]["wallpaper"]["depth"], "auto")
        original = self.path.read_bytes()
        self.assertNotIn("depth", json.loads(original)["wallpaper"])
        state["config"]["wallpaper"]["depth"] = "plain"
        self.assertEqual(self.run_tool("save", state["revision"], json.dumps(state["config"])).returncode, 0)
        self.assertEqual(self.run_tool("get", "wallpaper.depth").stdout.strip(), "plain")
        self.assertEqual(self.run_tool("set", "wallpaper.depth", "off").returncode, 0)
        before = self.path.read_bytes()
        self.assertEqual(self.run_tool("set", "wallpaper.depth", "bad").returncode, 1)
        self.assertEqual(self.path.read_bytes(), before)
        self.assertEqual(self.run_tool("undo").returncode, 0)
        self.assertEqual(self.run_tool("get", "wallpaper.depth").stdout.strip(), "plain")
        self.assertEqual(self.run_tool("set", "wallpaper.depth", "auto").returncode, 0)
        self.assertEqual(self.path.read_bytes(), original)

    def test_wallpaper_disappears(self):
        image = self.path.parent.parent / "秋 #1 %.PNG"
        image.touch()  # Qt handles decoding. The writer checks path and access.
        self.assertEqual(self.run_tool("set", "wallpaper.source", str(image)).returncode, 0)
        image.unlink()
        self.assertEqual(self.run_tool("set", "bar.height", "32").returncode, 0)
        self.assertEqual(self.run_tool("get", "wallpaper.source").stdout.strip(), str(image))
        self.assertEqual(self.run_tool("set", "wallpaper.source", "night").returncode, 0)
        self.assertEqual(self.run_tool("undo").returncode, 0)
        self.assertEqual(self.run_tool("get", "wallpaper.source").stdout.strip(), str(image))

    def test_invalid_wallpaper_preserves_state(self):
        state = json.loads(self.run_tool("state").stdout)
        before = self.path.read_bytes()
        folder = self.path.parent / "folder.jpg"
        folder.mkdir()
        for value in ("https://example.org/a.jpg", "//server/a.png", "relative.jpg",
                      str(folder), str(folder / "missing.jpeg"), str(self.path)):
            state["config"]["wallpaper"]["source"] = value
            for args in (("set", "wallpaper.source", value),
                         ("save", state["revision"], json.dumps(state["config"]))):
                self.assertEqual(self.run_tool(*args).returncode, 1)
                self.assertEqual(self.path.read_bytes(), before)

    def test_surface_bounds(self):
        for key, low, high in (("bar.opacity", 75, 100), ("bar.radius", 0, 32)):
            for value in (low, high):
                self.assertEqual(self.run_tool("set", key, str(value)).returncode, 0)
            for value in (low - 1, high + 1, 2.5):
                self.assertEqual(self.run_tool("set", key, str(value)).returncode, 1)
            self.assertEqual(self.run_tool("get", key).stdout.strip(), str(high))
            self.assertEqual(self.run_tool("undo").returncode, 0)
            self.assertEqual(self.run_tool("get", key).stdout.strip(), str(low))

    def test_module_groups(self):
        order = "disk,agents,clock,network,volume,scene,ram,power"
        for key, value in (("bar.order", order), ("bar.volume", "off"), ("dock.size", "large"),
                           ("bar.layout", "split")):
            self.assertEqual(self.run_tool("set", key, value).returncode, 0)
        before = self.path.read_bytes()
        for bad in (order + ",ram", order.replace("ram", "volume"), order.replace("clock", "foo"), ""):
            self.assertEqual(self.run_tool("set", "bar.order", bad).returncode, 1)
        self.assertEqual(self.run_tool("set", "dock.size", "huge").returncode, 1)
        self.assertEqual(self.path.read_bytes(), before)
        self.assertEqual(self.run_tool("get", "bar.order").stdout.strip(), order)
        self.assertEqual(self.run_tool("get", "bar.volume").stdout.strip(), "off")

    def test_dock_pins(self):
        order = "scene,terminal,calendar"
        self.assertEqual(self.run_tool("set", "dock.pins", order).returncode, 0)
        for invalid in ("", "terminal,terminal", "unknown", "terminal,"):
            self.assertEqual(self.run_tool("set", "dock.pins", invalid).returncode, 1)
        self.run_tool("set", "bar.layout", "islands")
        self.assertEqual(self.run_tool("get", "dock.pins").stdout.strip(), order)

    def test_conflict_and_undo(self):
        state = json.loads(self.run_tool("state").stdout)
        draft = state["config"]
        draft["palette"]["locks"]["accent"] = "#FF4545"
        save = ("save", state["revision"], json.dumps(draft))
        self.assertEqual(self.run_tool(*save).returncode, 0)
        draft["bar"]["height"] = 32
        self.assertIn("elsewhere", self.run_tool(*save[:2], json.dumps(draft)).stderr)
        self.assertEqual(self.height(), 34)
        self.assertEqual(self.run_tool("set", "wallpaper.source", "night").returncode, 0)
        self.assertEqual(self.run_tool("get", "palette.locks.accent").stdout.strip(), "#FF4545")
        self.assertEqual(self.run_tool("undo").returncode, 0)
        self.assertEqual(self.run_tool("get", "wallpaper.source").stdout.strip(), "dawn")

    def test_missing_scene_and_external_edits(self):
        state = json.loads(self.run_tool("state").stdout)["config"]
        for key, value in [("wallpaper.source", "missing"), ("palette.locks.accent", "red"),
                           ("bar.layout", "invalid"), ("palette.mode", "unknown")]:
            self.assertEqual(self.run_tool("set", key, value).returncode, 1)
        state["bar"]["height"] = 32
        self.path.write_text(json.dumps(state))
        self.assertEqual(self.height(), 32)
        self.path.write_text("{")
        self.assertEqual(self.run_tool("undo").returncode, 1)
        self.assertEqual(self.path.read_text(), "{")

    def test_migration(self):
        self.path.parent.mkdir()
        legacy = self.path.with_name("preferences.json")
        original = '{"version": 1, "bar": {"height": 31}}'
        legacy.write_text(original)
        self.assertEqual(self.height(), 31)
        self.assertTrue(self.path.exists())
        self.run_tool("set", "bar.height", "32")
        self.assertEqual(legacy.read_text(), original)

    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.env = dict(os.environ, XDG_CONFIG_HOME=scratch.name)
        self.path = Path(scratch.name) / "aurelius" / "config.json"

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
            self.assertEqual(json.loads(self.path.read_text())["bar"]["height"],
                             value)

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
                         ["config.json", "config.lock", "previous.json"])


if __name__ == "__main__":
    unittest.main()
