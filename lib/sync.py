#!/usr/bin/env python3
"""Synchronize the Omarchy-generated EasyCLIProxyAPI theme and wallpaper."""

from __future__ import annotations

import json
import os
from pathlib import Path
import re
import shutil
import sys
import tempfile

THEME_ID = "omarchy-current"
APP_DIR = Path.home() / ".local/opt/EasyCLIProxyAPI"
RENDERED = Path.home() / ".local/state/omarchy/current/theme/easycliproxyapi.json"
DESTINATION = APP_DIR / "themes" / THEME_ID
CURRENT_BACKGROUND = Path.home() / ".local/state/omarchy/current/background"
SUPPORTED_IMAGES = {".png", ".jpg", ".jpeg", ".webp", ".avif"}
RESERVED_IDS = {
    "system", "light", "dark", "warm-sand-light", "cpa-warm-paper-light",
    "cpa-warm-dark", "graphite-dark", "midnight-dark", "sakura-light", "anime-light",
}


def rgb(color: str) -> list[float]:
    return [int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)]


def hex_color(channels: list[float]) -> str:
    return "#" + "".join(f"{max(0, min(255, round(c * 255))):02x}" for c in channels)


def mix(first: str, second: str, amount: float) -> str:
    return hex_color([a * (1 - amount) + b * amount for a, b in zip(rgb(first), rgb(second))])


def luminance(color: str) -> float:
    channels = [v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4 for v in rgb(color)]
    return .2126 * channels[0] + .7152 * channels[1] + .0722 * channels[2]


def contrast(first: str, second: str) -> float:
    a, b = luminance(first), luminance(second)
    return (max(a, b) + .05) / (min(a, b) + .05)


def move_toward(color: str, target: str, minimum: float, surface: str) -> str:
    if contrast(color, surface) >= minimum:
        return color
    for step in range(1, 101):
        candidate = mix(color, target, step / 100)
        if contrast(candidate, surface) >= minimum:
            return candidate
    raise ValueError(f"Cannot reach {minimum}:1 contrast against {surface}")


def accessible_button(accent: str, text: str, hover_target: str) -> tuple[str, str]:
    # Keep the original accent when possible; otherwise shift its fill just
    # enough to preserve readable text in both normal and hover states.
    for step in range(101):
        background = mix(accent, hover_target, step / 100)
        hover = mix(background, hover_target, min(1, step / 100 + .15))
        if contrast(text, background) >= 4.5 and contrast(text, hover) >= 4.5:
            return background, hover
    raise ValueError("Cannot create an accessible primary button")


def normalize(theme: dict) -> dict:
    tokens = theme["tokens"]
    dark = theme["appearance"] == "dark"
    foreground, background = tokens["textPrimary"], tokens["workspaceBackground"]
    surface = tokens["surface"]

    tokens["textSecondary"] = move_toward(tokens["textSecondary"], foreground, 4.5, surface)
    tokens["textMuted"] = move_toward(tokens["textMuted"], foreground, 3, surface)
    tokens["sidebarText"] = move_toward(tokens["sidebarText"], foreground, 4.5, tokens["sidebarBackground"])
    tokens["sidebarTextMuted"] = move_toward(tokens["sidebarTextMuted"], foreground, 3, tokens["sidebarBackground"])

    button_text = background if dark else foreground
    hover_target = foreground if dark else background
    button, hover = accessible_button(tokens["accent"], button_text, hover_target)
    tokens["primaryButtonBackground"] = button
    tokens["primaryButtonHoverBackground"] = hover
    tokens["primaryButtonText"] = button_text
    tokens["primaryButtonBorder"] = button
    tokens["primaryButtonHoverBorder"] = hover
    tokens["controlActiveBackground"] = button
    tokens["controlActiveThumb"] = button_text
    return theme


def validate(theme: dict, image: Path | None) -> None:
    if set(theme) - {"$schema", "schemaVersion", "id", "name", "description", "appearance", "windowBackground", "windowMaterial", "icon", "assets", "backdrop", "tokens"}:
        raise ValueError("Unexpected top-level theme field")
    if theme.get("schemaVersion") != 1 or theme.get("id") != THEME_ID or THEME_ID in RESERVED_IDS:
        raise ValueError("Invalid theme identity")
    if theme.get("appearance") not in {"light", "dark"}:
        raise ValueError("Invalid appearance")
    if not re.fullmatch(r"#[0-9a-fA-F]{6}", theme.get("windowBackground", "")):
        raise ValueError("Invalid window background")
    if not isinstance(theme.get("tokens"), dict):
        raise ValueError("Missing tokens")
    encoded = json.dumps(theme, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    if len(encoded) > 64 * 1024:
        raise ValueError("theme.json exceeds 64 KiB")
    if theme["assets"]["backdropImage"] != "assets/backdrop.webp":
        raise ValueError("Unexpected backdrop path")
    if image is None or not image.is_file() or image.is_symlink():
        raise ValueError("The current Omarchy wallpaper is unavailable or unsupported")
    if image.stat().st_size > 8 * 1024 * 1024:
        raise ValueError("The current Omarchy wallpaper exceeds 8 MiB")


def main() -> int:
    theme = normalize(json.loads(RENDERED.read_text(encoding="utf-8")))
    background = CURRENT_BACKGROUND.resolve(strict=True)
    if background.suffix.lower() not in SUPPORTED_IMAGES:
        raise ValueError(f"Unsupported wallpaper type: {background.suffix}")
    validate(theme, background)

    # Refuse to replace anything except our own generated theme.
    existing_manifest = DESTINATION / "theme.json"
    if existing_manifest.exists():
        existing = json.loads(existing_manifest.read_text(encoding="utf-8"))
        if existing.get("id") != THEME_ID:
            raise ValueError(f"Refusing to overwrite unrelated theme at {DESTINATION}")
    if DESTINATION.is_symlink():
        raise ValueError(f"Refusing to use symlinked theme directory: {DESTINATION}")

    (APP_DIR / "themes").mkdir(parents=True, exist_ok=True)
    staging = Path(tempfile.mkdtemp(prefix=".omarchy-current-", dir=APP_DIR / "themes"))
    try:
        (staging / "assets").mkdir()
        (staging / "theme.json").write_text(
            json.dumps(theme, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
        with background.open("rb") as source, (staging / "assets/backdrop.webp").open("wb") as target:
            shutil.copyfileobj(source, target)
        validate(json.loads((staging / "theme.json").read_text(encoding="utf-8")), staging / "assets/backdrop.webp")

        previous = APP_DIR / "themes/.omarchy-current-previous"
        if previous.exists():
            shutil.rmtree(previous)
        if DESTINATION.exists():
            DESTINATION.rename(previous)
        staging.rename(DESTINATION)
        if previous.exists():
            shutil.rmtree(previous)
    except Exception:
        shutil.rmtree(staging, ignore_errors=True)
        raise

    print(f"Updated {DESTINATION} from Omarchy theme '{os.environ.get('OMARCHY_THEME_NAME', 'current')}'")
    print("Reload custom themes in EasyCLIProxyAPI to apply the update.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:
        print(f"EasyCLIProxyAPI Omarchy sync failed: {error}", file=sys.stderr)
        raise SystemExit(1)
