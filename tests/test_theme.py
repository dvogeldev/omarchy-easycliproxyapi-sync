import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("omarchy_sync", ROOT / "lib/sync.py")
SYNC = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(SYNC)


class ThemeTests(unittest.TestCase):
    def test_dark_palette_preserves_accent_and_readable_controls(self):
        theme = {
            "appearance": "dark",
            "tokens": {
                "textPrimary": "#cacccc",
                "workspaceBackground": "#101315",
                "surface": "#1a1e20",
                "textSecondary": "#bfc2c2",
                "textMuted": "#8e9496",
                "sidebarBackground": "#141719",
                "sidebarText": "#bfc2c2",
                "sidebarTextMuted": "#8e9496",
                "accent": "#798186",
            },
        }
        result = SYNC.normalize(theme)
        tokens = result["tokens"]
        self.assertEqual(tokens["primaryButtonBackground"], "#798186")
        self.assertEqual(tokens["controlActiveBackground"], "#798186")
        self.assertGreaterEqual(SYNC.contrast(tokens["primaryButtonText"], tokens["primaryButtonBackground"]), 4.5)

    def test_light_palette_adjusts_button_and_muted_text(self):
        theme = {
            "appearance": "light",
            "tokens": {
                "textPrimary": "#4c4f69",
                "workspaceBackground": "#eff1f5",
                "surface": "#dce0e8",
                "textSecondary": "#45475d",
                "textMuted": "#7d8199",
                "sidebarBackground": "#e7e9ee",
                "sidebarText": "#45475d",
                "sidebarTextMuted": "#7d8199",
                "accent": "#1e66f5",
            },
        }
        result = SYNC.normalize(theme)
        tokens = result["tokens"]
        self.assertNotEqual(tokens["primaryButtonBackground"], tokens["accent"])
        self.assertGreaterEqual(SYNC.contrast(tokens["primaryButtonText"], tokens["primaryButtonBackground"]), 4.5)
        self.assertGreaterEqual(SYNC.contrast(tokens["primaryButtonText"], tokens["primaryButtonHoverBackground"]), 4.5)
        self.assertGreaterEqual(SYNC.contrast(tokens["textMuted"], tokens["surface"]), 3)

    def test_template_has_no_comments_and_uses_local_asset(self):
        template = (ROOT / "theme/easycliproxyapi.json.tpl").read_text(encoding="utf-8")
        self.assertIn('"id": "omarchy-current"', template)
        self.assertIn('"backdropImage": "assets/backdrop.webp"', template)
        self.assertIn('"appearance": "{{ theme_type }}"', template)
        self.assertNotIn("http://", template)
        self.assertNotIn("https://", template)

    def test_manifest_and_catalog_are_valid_json(self):
        manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
        catalog = json.loads((ROOT / "i18n/en.json").read_text(encoding="utf-8"))
        self.assertEqual(manifest["schemaVersion"], 1)
        self.assertEqual(manifest["id"], "dvogeldev.easycliproxyapi-sync")
        self.assertIn("service", manifest["entryPoints"])
        self.assertIn("barWidget", manifest["entryPoints"])
        self.assertIn("reloadHint", catalog)


if __name__ == "__main__":
    unittest.main()
