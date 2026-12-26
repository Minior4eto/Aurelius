"""Asset checks for the installed Quickshell directory."""
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path


class VisualAssets(unittest.TestCase):
    def test_local_icons(self):
        icons = Path(__file__).resolve().parents[1] / "desktop/quickshell/icons"
        for name in ("mark terminal sun moon photo controls network wifi volume mute "
                     "ram disk power calendar clock colours dock").split():
            with self.subTest(name=name):
                root = ET.parse(icons / (name + ".svg")).getroot()
                self.assertEqual(root.get("viewBox"), "0 0 24 24")
                self.assertTrue(root.find("{http://www.w3.org/2000/svg}path").get("d"))
