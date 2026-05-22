#!/usr/bin/env python
"""Recover missing dependencies by scanning the apktool-decompiled APK.

Targets only true library-resource misses, ignoring wildcard refs from keep.xml.
"""
from __future__ import annotations

import json
import re
import shutil
import xml.etree.ElementTree as ET
from pathlib import Path

HMOS_RES = Path(r"D:/HomeTrans/spec_to_app/harmony/opus-4.7/BreezyWeather/entry/src/main/resources")
DECOMP = Path(r"D:/HomeTrans/spec_to_app/harmony/opus-4.7/BreezyWeather/_apk_decompiled/res")

# Targets we actually want to recover (library resources that real code/styles reference)
# Skip @drawable/weather_*_ and @drawable/shortcuts_*_ — those are ProGuard wildcards from keep.xml
TARGETS = {
    "color": [
        "secondary_text_default_material_light",
        "secondary_text_default_material_dark",
        "material_grey_800",
        "material_on_primary_emphasis_medium",
    ],
    "drawable": [
        "selectable_item_background",
        "selectable_item_background_borderless",
    ],
    "dimen": [
        "design_snackbar_padding_vertical",
        "design_snackbar_padding_horizontal",
        "design_snackbar_extra_spacing_horizontal",
        "mtrl_toolbar_default_height",
    ],
    "integer": [
        "design_snackbar_text_max_lines",
    ],
    "string": [
        "bottom_sheet_behavior",
    ],
    "raw": [
        "aboutlibraries",
    ],
    "font": [
        "robotoflex_family",
    ],
}

ANDROID_NS = "{http://schemas.android.com/apk/res/android}"
DIM_RE = re.compile(r"^(-?\d+(?:\.\d+)?)([a-z]+)?$", re.I)
DIM_MAP = {"dp": "vp", "dip": "vp", "sp": "fp", "px": "px"}

recovered: list[tuple[str, str, str]] = []  # (resource, source, hmos target)


def fix_color(val: str) -> str:
    v = val.strip()
    if not v.startswith("#"):
        return v
    h = v[1:]
    if len(h) == 8:
        return "#" + h
    if len(h) == 6:
        return "#ff" + h
    if len(h) == 4:
        a, r, g, b = h
        return f"#{a*2}{r*2}{g*2}{b*2}"
    if len(h) == 3:
        r, g, b = h
        return f"#ff{r*2}{g*2}{b*2}"
    return v


def fix_dimen(val: str) -> str:
    v = val.strip()
    m = DIM_RE.match(v)
    if not m:
        return v
    n, u = m.group(1), (m.group(2) or "").lower()
    if not u:
        return f"{n}vp"
    return f"{n}{DIM_MAP.get(u, u)}"


def find_in_values(xml_files, kind, name):
    """Find <{kind} name="{name}"> entries in any values XML. Returns list of (value, qualifier_dir_name)."""
    hits = []
    for xf in xml_files:
        try:
            tree = ET.parse(xf)
        except ET.ParseError:
            continue
        root = tree.getroot()
        for child in root:
            t = child.tag
            n = child.get("name")
            if n != name:
                continue
            if kind == "color" and t == "color":
                hits.append((((child.text or "").strip()), xf.parent.name))
            elif kind == "drawable" and t in ("color", "drawable"):
                # drawable can be defined as ref in values
                hits.append((((child.text or "").strip()), xf.parent.name))
            elif kind == "dimen" and t == "dimen":
                hits.append((((child.text or "").strip()), xf.parent.name))
            elif kind == "integer" and t == "integer":
                hits.append((((child.text or "").strip()), xf.parent.name))
            elif kind == "string" and t == "string":
                # decode
                hits.append(((child.text or ""), xf.parent.name))
    return hits


def values_xml_paths():
    paths = []
    for d in DECOMP.iterdir():
        if d.is_dir() and d.name.startswith("values"):
            for f in d.glob("*.xml"):
                paths.append(f)
    return paths


def qualifier_to_hmos(android_qual: str) -> str:
    """Map APK qualifier dir name like values, values-night, values-en-rUS to HMOS qualifier."""
    parts = android_qual.split("-")
    parts = parts[1:]  # drop 'values' or 'drawable' etc
    lang = night = density = None
    region = None
    for q in parts:
        if q in ("ldpi", "mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi", "tvdpi"):
            density = {"ldpi": "sdpi", "mdpi": "mdpi", "tvdpi": "ldpi", "hdpi": "ldpi",
                       "xhdpi": "xldpi", "xxhdpi": "xxldpi", "xxxhdpi": "xxxldpi"}[q]
        elif q == "night":
            night = "dark"
        elif q == "notnight":
            night = "light"
        elif re.match(r"^v\d+$", q):
            continue
        elif re.match(r"^[a-z]{2,3}$", q):
            lang = q
        elif re.match(r"^r[A-Z]{2}$", q):
            region = q[1:]
        elif re.match(r"^(sw|w|h)\d+dp$", q) or q in ("ldrtl", "ldltr", "round", "notround", "watch", "tv"):
            return None  # skip
    pieces = []
    if lang:
        pieces.append(lang + (("_" + region) if region else ""))
    if night:
        pieces.append(night)
    if density:
        pieces.append(density)
    return "-".join(pieces) if pieces else "base"


def merge_into_json(target_path: Path, key: str, items: list[dict]):
    existing = {key: []}
    if target_path.exists():
        try:
            existing = json.loads(target_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            existing = {key: []}
    if key not in existing or not isinstance(existing[key], list):
        existing[key] = []
    by_name = {e["name"]: e for e in existing[key] if isinstance(e, dict) and "name" in e}
    for it in items:
        if it["name"] not in by_name:
            by_name[it["name"]] = it
    existing[key] = list(by_name.values())
    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.write_text(json.dumps(existing, indent=2, ensure_ascii=False), encoding="utf-8")


def recover_value(kind, name, hmos_kind, json_key):
    hits = find_in_values(values_xml_paths(), kind, name)
    if not hits:
        return False
    by_qual = {}
    for val, dirname in hits:
        hq = qualifier_to_hmos(dirname)
        if hq is None:
            continue
        if val.startswith("@"):
            # Could be reference like @android:color/...; skip for value JSON, but track
            continue
        if kind == "color":
            v = fix_color(val)
        elif kind == "dimen":
            v = fix_dimen(val)
        elif kind == "integer":
            try:
                v = int(val)
            except ValueError:
                continue
        else:
            v = val
        by_qual.setdefault(hq, []).append({"name": name, "value": v})
    for hq, items in by_qual.items():
        target = HMOS_RES / hq / "element" / f"{hmos_kind}.json"
        merge_into_json(target, json_key, items)
        recovered.append((f"@{kind}/{name}", f"apk:res/{kind}", str(target)))
    return bool(by_qual)


def recover_drawable(name):
    """Try to find name.* file in res/drawable* and copy to HMOS media."""
    found = False
    for d in DECOMP.iterdir():
        if not d.is_dir():
            continue
        if not (d.name.startswith("drawable") or d.name.startswith("mipmap")):
            continue
        for f in d.iterdir():
            if not f.is_file():
                continue
            if f.stem == name:
                # Map qualifier
                hq = qualifier_to_hmos(d.name)
                if hq is None:
                    continue
                target_dir = HMOS_RES / hq / "media"
                target_dir.mkdir(parents=True, exist_ok=True)
                # If it's XML, try to convert; else copy
                if f.suffix.lower() == ".xml":
                    # Quick check: if shape/vector/layer-list/selector, convert via existing script
                    text = f.read_text(encoding="utf-8", errors="ignore")
                    if "<vector" in text or "<shape" in text or "<layer-list" in text or "<selector" in text:
                        # Reuse simple inline conversion
                        import importlib.util
                        spec = importlib.util.spec_from_file_location("conv", r"D:/HomeTrans/spec_to_app/harmony/opus-4.7/BreezyWeather/_resource_convert.py")
                        conv = importlib.util.module_from_spec(spec)
                        spec.loader.exec_module(conv)
                        svg, _ = conv.convert_xml_drawable(f)
                        if svg:
                            (target_dir / f"{name}.svg").write_text(svg, encoding="utf-8")
                            recovered.append((f"@drawable/{name}", f"apk:{d.name}/{f.name}", str(target_dir / f"{name}.svg")))
                            found = True
                            continue
                    # Else log as unmappable
                    continue
                else:
                    shutil.copy2(f, target_dir / f.name)
                    recovered.append((f"@drawable/{name}", f"apk:{d.name}/{f.name}", str(target_dir / f.name)))
                    found = True
    return found


def recover_raw(name):
    raw_root = DECOMP.parent / "res" / "raw"
    if not raw_root.exists():
        return False
    found = False
    for f in raw_root.iterdir():
        if f.is_file() and f.stem == name:
            target_dir = HMOS_RES / "rawfile"
            target_dir.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, target_dir / f.name)
            recovered.append((f"@raw/{name}", f"apk:raw/{f.name}", str(target_dir / f.name)))
            found = True
    # Also check assets/
    assets = DECOMP.parent / "assets"
    if assets.exists():
        for f in assets.rglob(name + ".*"):
            if f.is_file():
                target_dir = HMOS_RES / "rawfile"
                target_dir.mkdir(parents=True, exist_ok=True)
                shutil.copy2(f, target_dir / f.name)
                recovered.append((f"@raw/{name}", f"apk:assets/{f.relative_to(assets)}", str(target_dir / f.name)))
                found = True
    return found


def recover_font(name):
    for d in DECOMP.iterdir():
        if d.is_dir() and d.name.startswith("font"):
            for f in d.iterdir():
                if f.stem == name:
                    target_dir = HMOS_RES / "rawfile" / "fonts"
                    target_dir.mkdir(parents=True, exist_ok=True)
                    if f.suffix.lower() in (".ttf", ".otf", ".ttc"):
                        shutil.copy2(f, target_dir / f.name)
                        recovered.append((f"@font/{name}", f"apk:{d.name}/{f.name}", str(target_dir / f.name)))
                        return True
                    elif f.suffix.lower() == ".xml":
                        # Family XML — copy raw to fonts dir; HMOS uses different format but at least asset is present
                        shutil.copy2(f, target_dir / f.name)
                        recovered.append((f"@font/{name}", f"apk:{d.name}/{f.name}", str(target_dir / f.name)))
                        return True
    return False


def main():
    print("[apk-recover] Recovering missing dependencies from decompiled APK...")
    for kind, names in TARGETS.items():
        for name in names:
            if kind in ("color", "dimen", "integer", "string"):
                map_kind = {"color": "color", "dimen": "float", "integer": "integer", "string": "string"}[kind]
                ok = recover_value(kind, name, map_kind, map_kind)
                print(f"  {kind}/{name}: {'OK' if ok else 'NOT FOUND'}")
            elif kind == "drawable":
                ok = recover_drawable(name)
                print(f"  drawable/{name}: {'OK' if ok else 'NOT FOUND'}")
            elif kind == "raw":
                ok = recover_raw(name)
                print(f"  raw/{name}: {'OK' if ok else 'NOT FOUND'}")
            elif kind == "font":
                ok = recover_font(name)
                print(f"  font/{name}: {'OK' if ok else 'NOT FOUND'}")
    out = Path(r"D:/HomeTrans/spec_to_app/harmony/opus-4.7/BreezyWeather/_apk_recovered.json")
    out.write_text(json.dumps(recovered, indent=2), encoding="utf-8")
    print(f"  Recovered {len(recovered)} entries -> {out}")


if __name__ == "__main__":
    main()
