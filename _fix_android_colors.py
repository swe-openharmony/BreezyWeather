"""Replace any '@android:color/...' value in color.json with a static #aarrggbb fallback.

Material You system_accent/neutral/error palettes map to Material 3 baseline tones.
We do a best-effort mapping by suffix tone (0..1000) using a neutral-gray ramp,
and a primary/secondary/tertiary baseline hue for accent1/2/3 and error.
Anything we don't recognize collapses to #ff888888.
"""
import json, re, sys
from pathlib import Path

# Tone -> grayscale value (Material 3 neutral palette, approximation)
TONE_GRAY = {
    0: "000000", 10: "1a1a1a", 50: "808080", 100: "1a1a1a", 200: "333333",
    300: "4d4d4d", 400: "666666", 500: "808080", 600: "999999", 700: "b3b3b3",
    800: "cccccc", 900: "e6e6e6", 1000: "ffffff",
}

# Per-palette base hue rgb (approximate Material You baselines)
PALETTE_BASE = {
    "accent1":   (0x65, 0x55, 0x8f),  # primary purple-ish
    "accent2":   (0x62, 0x59, 0x71),  # secondary
    "accent3":   (0x7e, 0x52, 0x60),  # tertiary
    "neutral1":  (0x80, 0x80, 0x80),
    "neutral2":  (0x80, 0x7d, 0x82),
    "error":     (0xb3, 0x26, 0x1a),
}

# tone -> luminance scale factor (rough Material tone curve)
TONE_LUM = {
    0: 0.0, 10: 0.06, 50: 0.20, 100: 0.10, 200: 0.20, 300: 0.30,
    400: 0.40, 500: 0.55, 600: 0.65, 700: 0.75, 800: 0.85, 900: 0.93, 1000: 1.0,
}

def mix(base, lum):
    # Blend base color with white/black per luminance: <0.5 → toward black, >0.5 → toward white
    r, g, b = base
    if lum <= 0.5:
        f = lum / 0.5
        r = int(r * f); g = int(g * f); b = int(b * f)
    else:
        f = (lum - 0.5) / 0.5
        r = int(r + (255 - r) * f)
        g = int(g + (255 - g) * f)
        b = int(b + (255 - b) * f)
    return f"#ff{r:02x}{g:02x}{b:02x}"

PATTERN = re.compile(r"@android:color/system_(accent[123]|neutral[12]|error|primary|secondary|tertiary|background|surface)[_a-z]*_?(\d+)?")

# Specific names that have no tone numeric
SPECIAL = {
    "@android:color/system_secondary_container_light": "#ffe8def8",
    "@android:color/system_secondary_container_dark":  "#ff4a4458",
    "@android:color/system_primary_container_light":   "#ffeaddff",
    "@android:color/system_primary_container_dark":    "#ff4f378b",
    "@android:color/system_background_light":          "#fffffbfe",
    "@android:color/system_background_dark":           "#ff1c1b1f",
    "@android:color/system_surface_light":             "#fffffbfe",
    "@android:color/system_surface_dark":              "#ff1c1b1f",
}

def convert(value: str) -> str:
    if value in SPECIAL:
        return SPECIAL[value]
    m = PATTERN.match(value)
    if not m:
        return "#ff888888"
    palette = m.group(1)
    tone_s = m.group(2)
    tone = int(tone_s) if tone_s else 500
    base = PALETTE_BASE.get(palette, (0x88, 0x88, 0x88))
    lum = TONE_LUM.get(tone, 0.5)
    return mix(base, lum)

def fix_file(p: Path):
    data = json.loads(p.read_text(encoding="utf-8"))
    n = 0
    for item in data.get("color", []):
        v = item.get("value", "")
        if isinstance(v, str) and v.startswith("@android:color/"):
            item["value"] = convert(v)
            n += 1
    p.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return n

total = 0
for arg in sys.argv[1:]:
    p = Path(arg)
    if p.exists():
        n = fix_file(p)
        total += n
        print(f"{p}: fixed {n}")
print(f"TOTAL: {total}")
