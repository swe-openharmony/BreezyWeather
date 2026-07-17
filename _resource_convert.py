#!/usr/bin/env python
"""Android->HarmonyOS resource conversion for BreezyWeather.

Implements Steps 2-7 of the android2hmos_resources_convert skill.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import sys
import xml.etree.ElementTree as ET
from collections import defaultdict
from pathlib import Path
from typing import Any

from PIL import Image

# ---- Paths ----
ANDROID_ROOT = Path(r"D:/HomeTrans/original_apps/breezy-weather")
HMOS_ROOT = Path(r"D:/HomeTrans/spec_to_app/harmony/opus-4.7/BreezyWeather")
HMOS_RES = HMOS_ROOT / "entry" / "src" / "main" / "resources"
HMOS_APP_RES = HMOS_ROOT / "AppScope" / "resources"
REPORT_PATH = HMOS_ROOT / "_resource_conversion_report.md"

ANDROID_NS = "{http://schemas.android.com/apk/res/android}"


# ---- Source set roots scanned ----
SOURCE_SETS = [
    ("main", ANDROID_ROOT / "app" / "src" / "main" / "res"),
    ("res_breezy", ANDROID_ROOT / "app" / "src" / "res_breezy"),
    ("res_fork", ANDROID_ROOT / "app" / "src" / "res_fork"),
    ("res_freenet", ANDROID_ROOT / "app" / "src" / "res_freenet"),
    ("res_nonfreenet", ANDROID_ROOT / "app" / "src" / "res_nonfreenet"),
    ("debug", ANDROID_ROOT / "app" / "src" / "debug" / "res"),
]


# ---- Trackers ----
report: dict[str, Any] = {
    "discovered": 0,
    "converted": [],
    "unmappable": [],
    "unmapped_dir": [],
    "failed": [],
    "from_apk": [],
    "qualifier_mappings": defaultdict(int),
}

# Resource inventory: type -> name -> (qualifier, hmos_path)
converted_inventory: dict[str, dict[str, list[tuple[str, str]]]] = defaultdict(
    lambda: defaultdict(list)
)
# Aggregated value records per (qualifier, kind): list of (name, value, source_file)
value_records: dict[tuple[str, str], list[tuple[str, Any, str]]] = defaultdict(list)
# Aggregated arrays/plurals
array_str_records: dict[tuple[str, str], dict[str, list[str]]] = defaultdict(dict)
array_int_records: dict[tuple[str, str], dict[str, list[int]]] = defaultdict(dict)
plural_records: dict[tuple[str, str], dict[str, list[dict]]] = defaultdict(dict)


# ---- Qualifier parser ----
DENSITY_MAP = {
    "ldpi": "sdpi", "mdpi": "mdpi", "tvdpi": "ldpi", "hdpi": "ldpi",
    "xhdpi": "xldpi", "xxhdpi": "xxldpi", "xxxhdpi": "xxxldpi",
    "nodpi": None, "anydpi": None,
}
ORIENT_MAP = {"land": "horizontal", "port": "vertical"}
NIGHT_MAP = {"night": "dark", "notnight": "light"}
LANG_RE = re.compile(r"^[a-z]{2,3}$")
REGION_RE = re.compile(r"^r[A-Z]{2}$")
API_RE = re.compile(r"^v\d+$")
SCREEN_SIZE_RE = re.compile(r"^(sw|w|h)\d+dp$")
STRIPPED = {"ldrtl", "ldltr", "round", "notround", "highdr", "lowdr", "long", "notlong"}
SKIP_SCREEN_SIZE = {"small", "normal", "large", "xlarge"}


def parse_qualifiers(dirname: str) -> tuple[str | None, str | None]:
    """Parse Android resource dirname. Returns (resource_type, hmos_qualifier) or (None,None) to skip.
    hmos_qualifier == "base" means base; "" also means base.
    """
    parts = dirname.split("-")
    rtype = parts[0]
    quals = parts[1:]

    lang = None
    region = None
    orient = None
    night = None
    density = None  # None means base; "" intentionally no density

    i = 0
    while i < len(quals):
        q = quals[i]
        if API_RE.match(q):
            i += 1
            continue
        if q in STRIPPED:
            i += 1
            continue
        if q in SKIP_SCREEN_SIZE or SCREEN_SIZE_RE.match(q):
            return rtype, None  # skip
        if q in NIGHT_MAP:
            night = NIGHT_MAP[q]
            i += 1
            continue
        if q in ORIENT_MAP:
            orient = ORIENT_MAP[q]
            i += 1
            continue
        if q in DENSITY_MAP:
            density = DENSITY_MAP[q]  # None means anydpi/nodpi -> drop
            i += 1
            continue
        if LANG_RE.match(q):
            lang = q
            # check next for region
            if i + 1 < len(quals) and REGION_RE.match(quals[i + 1]):
                region = quals[i + 1][1:]
                i += 2
            else:
                i += 1
            continue
        # Unknown - just strip
        i += 1

    pieces = []
    if lang:
        pieces.append(lang + (("_" + region) if region else ""))
    if night:
        pieces.append(night)
    if orient:
        pieces.append(orient)
    if density:
        pieces.append(density)
    qualifier = "-".join(pieces) if pieces else "base"
    return rtype, qualifier


# ---- Resource scan ----
def scan_resource_dirs() -> list[tuple[str, Path, str, str]]:
    """Return list of (source_set, dir_path, resource_type, hmos_qualifier or None=skip)."""
    found = []
    for src_name, src_root in SOURCE_SETS:
        if not src_root.exists():
            continue
        for entry in sorted(src_root.iterdir()):
            if not entry.is_dir():
                continue
            rtype, qual = parse_qualifiers(entry.name)
            if rtype is None:
                continue
            found.append((src_name, entry, rtype, qual))
            report["qualifier_mappings"][f"{entry.name} -> {qual or 'SKIPPED'}"] += 1
            if qual is None:
                report["unmapped_dir"].append(
                    (str(entry), entry.name, "Unsupported qualifier: no HarmonyOS equivalent")
                )
    return found


# ---- Color/dimens/etc conversions ----
def fix_color(val: str) -> str:
    v = val.strip()
    if not v.startswith("#"):
        return v
    hex_ = v[1:]
    if len(hex_) == 8:
        return v.lower() if False else "#" + hex_  # keep
    if len(hex_) == 6:
        return "#ff" + hex_
    if len(hex_) == 4:
        # ARGB
        a, r, g, b = hex_
        return f"#{a*2}{r*2}{g*2}{b*2}"
    if len(hex_) == 3:
        r, g, b = hex_
        return f"#ff{r*2}{g*2}{b*2}"
    return v


DIM_RE = re.compile(r"^(-?\d+(?:\.\d+)?)([a-z]+)?$", re.I)
DIM_MAP = {"dp": "vp", "dip": "vp", "sp": "fp", "px": "px"}


def fix_dimen(val: str) -> str:
    v = val.strip()
    m = DIM_RE.match(v)
    if not m:
        return v
    num, unit = m.group(1), (m.group(2) or "").lower()
    if unit == "":
        return f"{num}vp"
    out_unit = DIM_MAP.get(unit)
    if out_unit:
        return f"{num}{out_unit}"
    if unit == "pt":
        return f"{float(num)*1.33:.2f}vp"
    if unit == "in":
        return f"{float(num)*160:.2f}vp"
    if unit == "mm":
        return f"{float(num)*6.3:.2f}vp"
    return f"{num}{unit}"


def decode_string_value(text: str | None, elem: ET.Element) -> str:
    # Try to capture inner content including markup; use string with re-serialized children
    # If element has children, serialize inner XML
    has_children = len(list(elem)) > 0
    if has_children:
        parts = []
        if elem.text:
            parts.append(elem.text)
        for child in elem:
            # serialize as XML
            parts.append(ET.tostring(child, encoding="unicode"))
            if child.tail:
                parts.append(child.tail)
        s = "".join(parts)
    else:
        s = text or ""
    # Decode common Android escapes
    s = s.replace("\\'", "'").replace('\\"', '"').replace("\\n", "\n").replace("\\t", "\t")
    # If wrapped in quotes, strip
    if len(s) >= 2 and s[0] == '"' and s[-1] == '"':
        s = s[1:-1]
    return s


# ---- Values XML processing ----
def process_values_dir(dir_path: Path, qualifier: str, source_set: str):
    """Parse all values XML files, aggregate into per-qualifier value_records."""
    for xml_file in sorted(dir_path.glob("*.xml")):
        try:
            tree = ET.parse(xml_file)
        except ET.ParseError as e:
            report["failed"].append((str(xml_file), f"XML parse error: {e}"))
            continue
        root = tree.getroot()
        if root.tag != "resources":
            continue
        for child in root:
            tag = child.tag
            name = child.get("name")
            if not name:
                continue
            src = f"{source_set}/{dir_path.name}/{xml_file.name}"
            try:
                if tag == "string":
                    val = decode_string_value(child.text, child)
                    value_records[(qualifier, "string")].append((name, val, src))
                elif tag == "color":
                    val = (child.text or "").strip()
                    if val.startswith("@"):
                        # store as reference; convert to $color:
                        ref = val
                        value_records[(qualifier, "color")].append((name, ref, src))
                    else:
                        value_records[(qualifier, "color")].append((name, fix_color(val), src))
                elif tag == "dimen":
                    val = (child.text or "").strip()
                    if val.startswith("@"):
                        value_records[(qualifier, "float")].append((name, val, src))
                    else:
                        value_records[(qualifier, "float")].append((name, fix_dimen(val), src))
                elif tag == "integer":
                    val = (child.text or "").strip()
                    try:
                        v = int(val)
                    except ValueError:
                        v = val
                    value_records[(qualifier, "integer")].append((name, v, src))
                elif tag == "bool":
                    val = (child.text or "").strip().lower()
                    value_records[(qualifier, "boolean")].append((name, val == "true", src))
                elif tag == "string-array":
                    items = [(it.text or "") for it in child.findall("item")]
                    array_str_records[(qualifier, "strarray")][name] = items
                elif tag == "integer-array":
                    items = []
                    for it in child.findall("item"):
                        t = (it.text or "0").strip()
                        try:
                            items.append(int(t))
                        except ValueError:
                            items.append(0)
                    array_int_records[(qualifier, "intarray")][name] = items
                elif tag == "array":
                    # Generic array - treat as strarray
                    items = [(it.text or "") for it in child.findall("item")]
                    array_str_records[(qualifier, "strarray")][name] = items
                elif tag == "plurals":
                    quants = []
                    for it in child.findall("item"):
                        q = it.get("quantity")
                        v = decode_string_value(it.text, it)
                        if q:
                            quants.append({"quantity": q, "value": v})
                    plural_records[(qualifier, "plural")][name] = quants
                elif tag in ("style", "attr", "declare-styleable", "item", "eat-comment", "public", "id"):
                    report["unmappable"].append((src + f"#{tag}/{name}", f"<{tag}> has no HarmonyOS equivalent"))
                # other tags ignored silently
            except Exception as e:
                report["failed"].append((src + f"#{tag}/{name}", str(e)))


# ---- Drawable conversion (XML -> SVG) ----
def normalize_color(c: str) -> tuple[str, float]:
    """Return (rrggbb hex, opacity) from Android color string. If reference, return (None, 1.0)."""
    c = c.strip()
    if not c.startswith("#"):
        return c, 1.0  # unresolved ref
    hex_ = c[1:]
    if len(hex_) == 8:
        a = int(hex_[0:2], 16)
        return "#" + hex_[2:], a / 255.0
    if len(hex_) == 6:
        return "#" + hex_, 1.0
    if len(hex_) == 4:
        a = int(hex_[0] * 2, 16)
        return f"#{hex_[1]*2}{hex_[2]*2}{hex_[3]*2}", a / 255.0
    if len(hex_) == 3:
        return f"#{hex_[0]*2}{hex_[1]*2}{hex_[2]*2}", 1.0
    return c, 1.0


def strip_dp(s: str) -> str:
    s = s.strip()
    m = DIM_RE.match(s)
    return m.group(1) if m else s


def vector_to_svg(root: ET.Element) -> str:
    w = strip_dp(root.get(ANDROID_NS + "width") or "24")
    h = strip_dp(root.get(ANDROID_NS + "height") or "24")
    vw = root.get(ANDROID_NS + "viewportWidth") or w
    vh = root.get(ANDROID_NS + "viewportHeight") or h
    alpha = root.get(ANDROID_NS + "alpha")
    svg_attrs = [
        'xmlns="http://www.w3.org/2000/svg"',
        f'width="{w}"', f'height="{h}"', f'viewBox="0 0 {vw} {vh}"',
    ]
    if alpha:
        svg_attrs.append(f'opacity="{alpha}"')

    parts = [f"<svg {' '.join(svg_attrs)}>"]

    def render_path(p: ET.Element, parent_attrs: dict | None = None) -> str:
        d = p.get(ANDROID_NS + "pathData", "")
        fill_color = p.get(ANDROID_NS + "fillColor")
        fill_alpha = p.get(ANDROID_NS + "fillAlpha")
        stroke_color = p.get(ANDROID_NS + "strokeColor")
        stroke_width = p.get(ANDROID_NS + "strokeWidth")
        stroke_alpha = p.get(ANDROID_NS + "strokeAlpha")
        stroke_cap = p.get(ANDROID_NS + "strokeLineCap")
        stroke_join = p.get(ANDROID_NS + "strokeLineJoin")
        fill_type = p.get(ANDROID_NS + "fillType")

        attrs = [f'd="{d}"']
        if fill_color:
            if fill_color.startswith("@"):
                # unresolved fill
                attrs.append('fill="#000000"')
            else:
                fc, op = normalize_color(fill_color)
                attrs.append(f'fill="{fc}"')
                if fill_alpha:
                    attrs.append(f'fill-opacity="{fill_alpha}"')
                elif op < 1.0:
                    attrs.append(f'fill-opacity="{op:.3f}"')
        else:
            attrs.append('fill="#000000"')
        if stroke_color:
            if not stroke_color.startswith("@"):
                sc, sop = normalize_color(stroke_color)
                attrs.append(f'stroke="{sc}"')
                if stroke_alpha:
                    attrs.append(f'stroke-opacity="{stroke_alpha}"')
                elif sop < 1.0:
                    attrs.append(f'stroke-opacity="{sop:.3f}"')
        if stroke_width:
            attrs.append(f'stroke-width="{strip_dp(stroke_width)}"')
        if stroke_cap:
            attrs.append(f'stroke-linecap="{stroke_cap}"')
        if stroke_join:
            attrs.append(f'stroke-linejoin="{stroke_join}"')
        if fill_type:
            attrs.append(f'fill-rule="{fill_type.lower()}"')
        return f"<path {' '.join(attrs)}/>"

    def render_group(g: ET.Element) -> str:
        tx = g.get(ANDROID_NS + "translateX") or "0"
        ty = g.get(ANDROID_NS + "translateY") or "0"
        sx = g.get(ANDROID_NS + "scaleX") or "1"
        sy = g.get(ANDROID_NS + "scaleY") or "1"
        rot = g.get(ANDROID_NS + "rotation") or "0"
        px = g.get(ANDROID_NS + "pivotX") or "0"
        py = g.get(ANDROID_NS + "pivotY") or "0"
        xforms = []
        if tx != "0" or ty != "0":
            xforms.append(f"translate({tx},{ty})")
        if sx != "1" or sy != "1":
            xforms.append(f"scale({sx},{sy})")
        if rot != "0":
            xforms.append(f"rotate({rot},{px},{py})")
        attr = f' transform="{" ".join(xforms)}"' if xforms else ""
        inner = []
        for c in g:
            tag = c.tag.split("}")[-1]
            if tag == "path":
                inner.append(render_path(c))
            elif tag == "group":
                inner.append(render_group(c))
            elif tag == "clip-path":
                # inline ignored as inline-clip is complex; approximate
                pass
        return f"<g{attr}>{''.join(inner)}</g>"

    for c in root:
        tag = c.tag.split("}")[-1]
        if tag == "path":
            parts.append(render_path(c))
        elif tag == "group":
            parts.append(render_group(c))
        elif tag == "clip-path":
            pass
    parts.append("</svg>")
    return "\n".join(parts)


def shape_to_svg(root: ET.Element) -> str:
    shape_type = root.get(ANDROID_NS + "shape", "rectangle")
    size_w = "100"
    size_h = "100"
    size_el = root.find("size")
    if size_el is not None:
        size_w = strip_dp(size_el.get(ANDROID_NS + "width", "100"))
        size_h = strip_dp(size_el.get(ANDROID_NS + "height", "100"))

    # color
    solid_color = None
    solid = root.find("solid")
    if solid is not None:
        c = solid.get(ANDROID_NS + "color")
        if c and not c.startswith("@"):
            solid_color, _ = normalize_color(c)
    fill = solid_color or "none"

    stroke_attrs = []
    stroke = root.find("stroke")
    if stroke is not None:
        sc = stroke.get(ANDROID_NS + "color")
        sw = stroke.get(ANDROID_NS + "width")
        if sc and not sc.startswith("@"):
            scc, _ = normalize_color(sc)
            stroke_attrs.append(f'stroke="{scc}"')
        if sw:
            stroke_attrs.append(f'stroke-width="{strip_dp(sw)}"')

    corners_r = "0"
    corners = root.find("corners")
    if corners is not None:
        r = corners.get(ANDROID_NS + "radius")
        if r:
            corners_r = strip_dp(r)

    svg_open = f'<svg xmlns="http://www.w3.org/2000/svg" width="{size_w}" height="{size_h}" viewBox="0 0 {size_w} {size_h}">'

    if shape_type == "oval":
        try:
            cx = float(size_w) / 2
            cy = float(size_h) / 2
        except ValueError:
            cx = cy = 50
        body = f'<ellipse cx="{cx}" cy="{cy}" rx="{cx}" ry="{cy}" fill="{fill}" {" ".join(stroke_attrs)}/>'
    elif shape_type == "line":
        try:
            y = float(size_h) / 2
        except ValueError:
            y = 1
        body = f'<line x1="0" y1="{y}" x2="{size_w}" y2="{y}" {" ".join(stroke_attrs) or "stroke=\"#000\""}/>'
    elif shape_type == "ring":
        inner_r = root.get(ANDROID_NS + "innerRadius", "0")
        thick = root.get(ANDROID_NS + "thickness", "5")
        try:
            ir = float(strip_dp(inner_r))
            th = float(strip_dp(thick))
            cx = float(size_w) / 2
            cy = float(size_h) / 2
            cr = ir + th / 2
            body = f'<circle cx="{cx}" cy="{cy}" r="{cr}" fill="none" stroke="{fill if fill!="none" else "#000"}" stroke-width="{th}"/>'
        except ValueError:
            body = f'<circle cx="50" cy="50" r="40" fill="{fill}"/>'
    else:  # rectangle
        body = f'<rect x="0" y="0" width="{size_w}" height="{size_h}" rx="{corners_r}" ry="{corners_r}" fill="{fill}" {" ".join(stroke_attrs)}/>'

    return svg_open + body + "</svg>"


def layer_list_to_svg(root: ET.Element) -> str:
    parts = ['<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">']
    for item in root.findall("item"):
        # find shape child
        for child in item:
            tag = child.tag.split("}")[-1]
            if tag == "shape":
                # extract solid color
                sc = child.find("solid")
                color = "#cccccc"
                if sc is not None:
                    c = sc.get(ANDROID_NS + "color")
                    if c and not c.startswith("@"):
                        color, _ = normalize_color(c)
                corners = child.find("corners")
                rad = "0"
                if corners is not None:
                    r = corners.get(ANDROID_NS + "radius")
                    if r:
                        rad = strip_dp(r)
                parts.append(f'<rect x="0" y="0" width="100" height="100" rx="{rad}" ry="{rad}" fill="{color}"/>')
            elif tag == "vector":
                # Inline a vector layer - emit just paths
                pass
    parts.append("</svg>")
    return "\n".join(parts)


def selector_default_to_svg(root: ET.Element) -> str | None:
    """Find default item (no state_*) or last item; convert its child drawable to SVG."""
    items = root.findall("item")
    default = None
    for it in items:
        has_state = any(k.startswith(ANDROID_NS + "state_") for k in it.attrib)
        if not has_state:
            default = it
            break
    if default is None and items:
        default = items[-1]
    if default is None:
        return None
    # child drawable
    for child in default:
        tag = child.tag.split("}")[-1]
        if tag == "shape":
            return shape_to_svg(child)
        if tag == "vector":
            return vector_to_svg(child)
    # Else might just have android:drawable ref; cannot convert
    return None


def convert_xml_drawable(xml_file: Path) -> tuple[str | None, str]:
    """Returns (svg_text, kind). Kind one of: vector|shape|layer-list|selector|unmappable."""
    try:
        tree = ET.parse(xml_file)
    except ET.ParseError as e:
        return None, f"parse_error:{e}"
    root = tree.getroot()
    tag = root.tag.split("}")[-1]
    if tag == "vector":
        return vector_to_svg(root), "vector"
    if tag == "shape":
        return shape_to_svg(root), "shape"
    if tag == "layer-list":
        return layer_list_to_svg(root), "layer-list"
    if tag == "selector":
        s = selector_default_to_svg(root)
        if s:
            return s, "selector"
        return None, "selector_unconvertible"
    if tag in ("ripple", "animated-vector", "animated-selector", "transition", "inset", "scale", "rotate", "level-list"):
        return None, tag
    if tag == "adaptive-icon":
        return None, "adaptive-icon"
    return None, f"unknown:{tag}"


# ---- Color lookup for adaptive icon backgrounds ----
def lookup_color_hex(color_name: str, qualifier: str = "base") -> str | None:
    """Resolve @color/<name> chain to a hex value from value_records."""
    visited = set()
    cur = color_name
    while cur and cur not in visited:
        visited.add(cur)
        # Look in this qualifier, then base
        for q in (qualifier, "base"):
            for n, v, _ in value_records.get((q, "color"), []):
                if n == cur:
                    if isinstance(v, str) and v.startswith("@color/"):
                        cur = v.split("/", 1)[1]
                        break
                    if isinstance(v, str) and v.startswith("#"):
                        return v
                    return None
            else:
                continue
            break
        else:
            return None
    return None


def generate_color_png(hex_color: str, out_path: Path):
    h = hex_color.lstrip("#")
    if len(h) == 8:
        a = int(h[0:2], 16)
        r = int(h[2:4], 16)
        g = int(h[4:6], 16)
        b = int(h[6:8], 16)
    elif len(h) == 6:
        a = 255
        r = int(h[0:2], 16)
        g = int(h[2:4], 16)
        b = int(h[4:6], 16)
    else:
        a = 255
        r = g = b = 0
    img = Image.new("RGBA", (108, 108), (r, g, b, a))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path)


def convert_adaptive_icon(xml_file: Path, qualifier: str, target_media: Path) -> dict[str, Any]:
    """Parse adaptive-icon XML, generate layered-image JSON. Returns deps info."""
    deps: list[str] = []
    try:
        tree = ET.parse(xml_file)
    except ET.ParseError as e:
        return {"error": str(e), "deps": deps}
    root = tree.getroot()
    out: dict[str, str] = {}

    def resolve_layer(elem: ET.Element, key: str):
        if elem is None:
            return
        ref = elem.get(ANDROID_NS + "drawable")
        if not ref:
            return
        deps.append(ref)
        if ref.startswith("@drawable/") or ref.startswith("@mipmap/"):
            n = ref.split("/", 1)[1]
            out[key] = f"$media:{n}"
        elif ref.startswith("@color/"):
            cn = ref.split("/", 1)[1]
            hexv = lookup_color_hex(cn, qualifier)
            if not hexv:
                # fall back: use plain default
                hexv = "#ffFFFFFF"
            png_name = f"{cn}_bg.png"
            target_media.mkdir(parents=True, exist_ok=True)
            generate_color_png(hexv, target_media / png_name)
            out[key] = f"$media:{cn}_bg"

    bg = root.find("background")
    fg = root.find("foreground")
    mono = root.find("monochrome")
    resolve_layer(bg, "background")
    resolve_layer(fg, "foreground")
    if mono is not None:
        ref = mono.get(ANDROID_NS + "drawable")
        if ref:
            deps.append(ref)

    out_json = {"layered-image": out}
    target_media.mkdir(parents=True, exist_ok=True)
    base_name = xml_file.stem
    out_path = target_media / f"{base_name}_layered_image.json"
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(out_json, f, indent=2)
    return {"out": str(out_path), "deps": deps}


# ---- Media copy ----
IMAGE_EXT = {".png", ".jpg", ".jpeg", ".gif", ".webp", ".bmp", ".svg"}
RAW_EXT_NEVER = set()


def process_drawable_dir(dir_path: Path, qualifier: str, kind: str, source_set: str):
    """Process drawable/mipmap dir. kind = 'drawable' or 'mipmap'."""
    target = HMOS_RES / qualifier / "media"
    for f in sorted(dir_path.iterdir()):
        if not f.is_file():
            continue
        name = f.name
        stem = f.stem
        suffix = f.suffix.lower()
        src_record = f"{source_set}/{dir_path.name}/{name}"
        try:
            if suffix in IMAGE_EXT:
                target.mkdir(parents=True, exist_ok=True)
                dest = target / name
                # Sanitize HMOS name: must start with lowercase letter, allowed [a-z0-9_]
                # Most are already fine for breezy-weather. Just keep stem.
                shutil.copy2(f, dest)
                converted_inventory[kind][stem].append((qualifier, str(dest)))
                report["converted"].append((src_record, str(dest), kind, "image copy"))
            elif suffix == ".xml":
                # XML drawable - detect type
                # Quick adaptive-icon detection
                try:
                    head = open(f, "r", encoding="utf-8", errors="ignore").read(2048)
                except Exception:
                    head = ""
                if "<adaptive-icon" in head:
                    info = convert_adaptive_icon(f, qualifier, target)
                    if "out" in info:
                        converted_inventory["mipmap"][stem].append((qualifier, info["out"]))
                        converted_inventory["drawable"][stem].append((qualifier, info["out"]))
                        report["converted"].append((src_record, info["out"], "adaptive-icon", f"deps: {info['deps']}"))
                else:
                    svg_text, kind_d = convert_xml_drawable(f)
                    if svg_text:
                        target.mkdir(parents=True, exist_ok=True)
                        dest = target / f"{stem}.svg"
                        with open(dest, "w", encoding="utf-8") as out:
                            out.write(svg_text)
                        converted_inventory[kind][stem].append((qualifier, str(dest)))
                        report["converted"].append((src_record, str(dest), f"xml-{kind_d}", "->svg"))
                    else:
                        report["unmappable"].append((src_record, f"XML drawable kind={kind_d}"))
            else:
                # Unknown file type - copy to media
                target.mkdir(parents=True, exist_ok=True)
                dest = target / name
                shutil.copy2(f, dest)
                converted_inventory[kind][stem].append((qualifier, str(dest)))
                report["converted"].append((src_record, str(dest), kind, "copy"))
        except Exception as e:
            report["failed"].append((src_record, str(e)))


def process_raw_dir(dir_path: Path, source_set: str):
    target = HMOS_RES / "rawfile"
    target.mkdir(parents=True, exist_ok=True)
    for f in sorted(dir_path.iterdir()):
        if f.is_file():
            try:
                shutil.copy2(f, target / f.name)
                converted_inventory["raw"][f.stem].append(("base", str(target / f.name)))
                report["converted"].append((f"{source_set}/{dir_path.name}/{f.name}", str(target / f.name), "raw", "copy"))
            except Exception as e:
                report["failed"].append((str(f), str(e)))


def process_font_dir(dir_path: Path, source_set: str):
    target = HMOS_RES / "rawfile" / "fonts"
    target.mkdir(parents=True, exist_ok=True)
    for f in sorted(dir_path.iterdir()):
        if f.is_file():
            if f.suffix.lower() in (".ttf", ".otf", ".ttc"):
                try:
                    shutil.copy2(f, target / f.name)
                    converted_inventory["font"][f.stem].append(("base", str(target / f.name)))
                    report["converted"].append((f"{source_set}/{dir_path.name}/{f.name}", str(target / f.name), "font", "copy"))
                except Exception as e:
                    report["failed"].append((str(f), str(e)))
            else:
                report["unmappable"].append((f"{source_set}/{dir_path.name}/{f.name}", "Font XML family def"))


def process_xml_dir(dir_path: Path, source_set: str):
    target = HMOS_RES / "base" / "profile"
    target.mkdir(parents=True, exist_ok=True)
    for f in sorted(dir_path.iterdir()):
        if f.is_file() and f.suffix.lower() == ".xml":
            # Copy as-is for inspection; many xml/ resources are config that ArkUI doesn't use
            try:
                dest = target / f.name
                shutil.copy2(f, dest)
                converted_inventory["xml"][f.stem].append(("base", str(dest)))
                report["converted"].append((f"{source_set}/{dir_path.name}/{f.name}", str(dest), "xml-profile", "copy"))
            except Exception as e:
                report["failed"].append((str(f), str(e)))


# ---- Write aggregated JSON files (merge with template) ----
def merge_into_json(target_path: Path, key: str, items: list[dict]):
    """Merge items into target JSON file at given key."""
    existing = {key: []}
    if target_path.exists():
        try:
            existing = json.loads(target_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            existing = {key: []}
    if key not in existing or not isinstance(existing[key], list):
        existing[key] = []
    # Build map from name to existing entry; Android source wins on key conflict
    by_name = {e["name"]: e for e in existing[key] if isinstance(e, dict) and "name" in e}
    for it in items:
        by_name[it["name"]] = it
    existing[key] = list(by_name.values())
    target_path.parent.mkdir(parents=True, exist_ok=True)
    target_path.write_text(json.dumps(existing, indent=2, ensure_ascii=False), encoding="utf-8")


def emit_aggregated_values():
    # Strings
    for (qual, kind), entries in value_records.items():
        if not entries:
            continue
        target_dir = HMOS_RES / qual / "element"
        if kind == "string":
            seen = {}
            for n, v, _ in entries:
                seen[n] = {"name": n, "value": v}
            merge_into_json(target_dir / "string.json", "string", list(seen.values()))
        elif kind == "color":
            seen = {}
            for n, v, _ in entries:
                if isinstance(v, str) and v.startswith("@color/"):
                    # convert to $color: reference
                    seen[n] = {"name": n, "value": f"$color:{v.split('/',1)[1]}"}
                else:
                    seen[n] = {"name": n, "value": v}
            merge_into_json(target_dir / "color.json", "color", list(seen.values()))
        elif kind == "float":
            seen = {}
            for n, v, _ in entries:
                if isinstance(v, str) and v.startswith("@dimen/"):
                    seen[n] = {"name": n, "value": f"$float:{v.split('/',1)[1]}"}
                else:
                    seen[n] = {"name": n, "value": v}
            merge_into_json(target_dir / "float.json", "float", list(seen.values()))
        elif kind == "integer":
            seen = {}
            for n, v, _ in entries:
                seen[n] = {"name": n, "value": v}
            merge_into_json(target_dir / "integer.json", "integer", list(seen.values()))
        elif kind == "boolean":
            seen = {}
            for n, v, _ in entries:
                seen[n] = {"name": n, "value": v}
            merge_into_json(target_dir / "boolean.json", "boolean", list(seen.values()))

    # str arrays
    for (qual, kind), arrmap in array_str_records.items():
        target_dir = HMOS_RES / qual / "element"
        items = []
        for name, vals in arrmap.items():
            items.append({"name": name, "value": [{"value": v} for v in vals]})
        merge_into_json(target_dir / "strarray.json", "strarray", items)

    for (qual, kind), arrmap in array_int_records.items():
        target_dir = HMOS_RES / qual / "element"
        items = []
        for name, vals in arrmap.items():
            items.append({"name": name, "value": [{"value": v} for v in vals]})
        merge_into_json(target_dir / "intarray.json", "intarray", items)

    for (qual, kind), pmap in plural_records.items():
        target_dir = HMOS_RES / qual / "element"
        items = []
        for name, quants in pmap.items():
            items.append({"name": name, "value": quants})
        merge_into_json(target_dir / "plural.json", "plural", items)


# ---- Dependency analysis ----
REF_RE = re.compile(r"@(?!\+|android:)(color|drawable|mipmap|string|dimen|integer|bool|array|style|attr|id|layout|menu|anim|animator|raw|font|xml|plurals)/([a-zA-Z_][a-zA-Z0-9_.]*)")


def collect_dependencies():
    """Walk source dirs again, extract all @type/name references."""
    deps_per_file: dict[str, list[tuple[str, str]]] = {}
    for src_name, src_root in SOURCE_SETS:
        if not src_root.exists():
            continue
        for entry in src_root.iterdir():
            if not entry.is_dir():
                continue
            for f in entry.rglob("*.xml"):
                try:
                    txt = f.read_text(encoding="utf-8", errors="ignore")
                except Exception:
                    continue
                refs = REF_RE.findall(txt)
                if refs:
                    rel = f"{src_name}/{entry.name}/{f.name}"
                    # dedupe
                    seen = []
                    sset = set()
                    for t, n in refs:
                        if (t, n) not in sset:
                            sset.add((t, n))
                            seen.append((t, n))
                    deps_per_file[rel] = seen
    return deps_per_file


def check_satisfied(t: str, n: str) -> bool:
    if t in ("style", "attr", "layout", "id", "menu", "anim", "animator"):
        return True  # not applicable / unmappable type
    if t == "color":
        for q, rows in value_records.items():
            if q[1] == "color":
                for nn, _, _ in rows:
                    if nn == n:
                        return True
        return False
    if t == "string":
        for q, rows in value_records.items():
            if q[1] == "string":
                for nn, _, _ in rows:
                    if nn == n:
                        return True
        return False
    if t == "dimen":
        for q, rows in value_records.items():
            if q[1] == "float":
                for nn, _, _ in rows:
                    if nn == n:
                        return True
        return False
    if t == "integer":
        for q, rows in value_records.items():
            if q[1] == "integer":
                for nn, _, _ in rows:
                    if nn == n:
                        return True
        return False
    if t == "bool":
        for q, rows in value_records.items():
            if q[1] == "boolean":
                for nn, _, _ in rows:
                    if nn == n:
                        return True
        return False
    if t in ("drawable", "mipmap"):
        return n in converted_inventory.get("drawable", {}) or n in converted_inventory.get("mipmap", {})
    if t == "array":
        for q, m in array_str_records.items():
            if n in m:
                return True
        for q, m in array_int_records.items():
            if n in m:
                return True
        return False
    if t == "plurals":
        for q, m in plural_records.items():
            if n in m:
                return True
        return False
    if t in ("raw", "font", "xml"):
        return n in converted_inventory.get(t, {})
    return False


def main():
    print("[1/6] Scanning Android resource directories...")
    dirs = scan_resource_dirs()
    print(f"  Found {len(dirs)} resource directories.")

    # First pass: collect values so adaptive-icon color resolution works
    print("[2/6] Processing values directories...")
    for src_name, dir_path, rtype, qual in dirs:
        if qual is None:
            continue
        if rtype == "values":
            process_values_dir(dir_path, qual, src_name)

    print("[3/6] Processing drawables/mipmaps/raw/font/xml...")
    for src_name, dir_path, rtype, qual in dirs:
        if qual is None:
            continue
        if rtype == "drawable":
            process_drawable_dir(dir_path, qual, "drawable", src_name)
        elif rtype == "mipmap":
            process_drawable_dir(dir_path, qual, "mipmap", src_name)
        elif rtype == "raw":
            process_raw_dir(dir_path, src_name)
        elif rtype == "font":
            process_font_dir(dir_path, src_name)
        elif rtype == "xml":
            process_xml_dir(dir_path, src_name)
        elif rtype in ("layout", "menu", "anim", "animator", "color", "transition", "interpolator"):
            # Log as unmappable
            for f in dir_path.iterdir():
                if f.is_file():
                    report["unmappable"].append((f"{src_name}/{dir_path.name}/{f.name}", f"{rtype} has no HarmonyOS equivalent"))

    print("[4/6] Emitting aggregated value JSON files...")
    emit_aggregated_values()

    # Count discovered = sum of all files in all dirs
    total_files = 0
    for src_name, src_root in SOURCE_SETS:
        if not src_root.exists():
            continue
        for entry in src_root.iterdir():
            if entry.is_dir():
                for f in entry.rglob("*"):
                    if f.is_file():
                        total_files += 1
    report["discovered"] = total_files

    print("[5/6] Analyzing dependencies...")
    deps_per_file = collect_dependencies()
    unsatisfied: dict[str, list[str]] = defaultdict(list)
    satisfied_count = 0
    total_deps = 0
    dep_rows = []
    layout_menu_rows = []
    for rel, refs in deps_per_file.items():
        all_ok = True
        flags = []
        for t, n in refs:
            total_deps += 1
            ok = check_satisfied(t, n)
            if ok:
                satisfied_count += 1
                flags.append(f"@{t}/{n} OK")
            else:
                all_ok = False
                flags.append(f"@{t}/{n} MISSING")
                unsatisfied[f"@{t}/{n}"].append(rel)
        row = (rel, flags, all_ok)
        if "/layout" in rel or "/menu" in rel:
            layout_menu_rows.append(row)
        else:
            dep_rows.append(row)

    print(f"  Total dep refs: {total_deps}, satisfied: {satisfied_count}, unsatisfied: {len(unsatisfied)} unique")

    print("[6/6] Writing report...")
    write_report(deps_per_file, unsatisfied, dep_rows, layout_menu_rows, total_deps, satisfied_count)
    print(f"  Report at {REPORT_PATH}")
    print(f"  Discovered: {report['discovered']}, Converted: {len(report['converted'])}, Unmappable: {len(report['unmappable'])}, Failed: {len(report['failed'])}")
    print(f"  Unsatisfied unique deps: {len(unsatisfied)}")
    # Output summary numbers as JSON sentinel
    summary = {
        "discovered": report["discovered"],
        "converted": len(report["converted"]),
        "unmappable": len(report["unmappable"]),
        "failed": len(report["failed"]),
        "unsatisfied_unique": len(unsatisfied),
        "top_unsatisfied": list(unsatisfied.keys())[:20],
    }
    (HMOS_ROOT / "_resource_conversion_summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")


def write_report(deps_per_file, unsatisfied, dep_rows, layout_menu_rows, total_deps, satisfied_count):
    lines = ["# Android to HarmonyOS Resource Conversion Report", "",
             "## Summary",
             f"- Total Android resource files found: {report['discovered']}",
             f"- Successfully converted: {len(report['converted'])}",
             f"- Unmappable (no HarmonyOS equivalent): {len(report['unmappable'])}",
             f"- Failed: {len(report['failed'])}",
             f"- Resource dependencies found: {total_deps}",
             f"- Dependencies satisfied: {satisfied_count}",
             f"- Dependencies unsatisfied (unique): {len(unsatisfied)}",
             f"- Recovered from APK: {len(report['from_apk'])}",
             "",
             "## Qualifier Mappings Applied", "",
             "| Android Qualifier Dir | HarmonyOS Qualifier | Count |", "|---|---|---|"]
    for k, c in sorted(report["qualifier_mappings"].items()):
        lines.append(f"| {k.split(' -> ')[0]} | {k.split(' -> ')[1]} | {c} |")
    lines.append("")

    lines.append("## Successfully Converted Resources (first 200 of {0})".format(len(report["converted"])))
    lines.append("")
    lines.append("| Android Source | HarmonyOS Target | Type | Notes |")
    lines.append("|---|---|---|---|")
    for src, dest, kind, notes in report["converted"][:200]:
        dest_short = str(dest).replace(str(HMOS_ROOT) + os.sep, "")
        lines.append(f"| {src} | {dest_short} | {kind} | {notes} |")
    lines.append("")

    lines.append("## Unmappable Resources")
    lines.append("")
    lines.append("| Android Source | Reason |")
    lines.append("|---|---|")
    for src, reason in report["unmappable"][:200]:
        lines.append(f"| {src} | {reason} |")
    if len(report["unmappable"]) > 200:
        lines.append(f"| ...({len(report['unmappable'])-200} more)... | |")
    lines.append("")

    lines.append("## Unmapped Directories (Unsupported Qualifiers)")
    lines.append("")
    lines.append("| Android Source Dir | Reason |")
    lines.append("|---|---|")
    for path, name, reason in report["unmapped_dir"]:
        lines.append(f"| {name} | {reason} |")
    lines.append("")

    lines.append("## Resource Dependency Map")
    lines.append("")
    lines.append("### Converted Resource Dependencies (sample of {0})".format(len(dep_rows)))
    lines.append("")
    lines.append("| Source | Dependencies | All Satisfied? |")
    lines.append("|---|---|---|")
    for rel, flags, ok in dep_rows[:60]:
        flagsum = ", ".join(flags[:8]) + (f", ... +{len(flags)-8} more" if len(flags) > 8 else "")
        lines.append(f"| {rel} | {flagsum} | {'Yes' if ok else 'No'} |")
    lines.append("")

    lines.append("### Layout & Menu Dependencies (sample of {0})".format(len(layout_menu_rows)))
    lines.append("")
    lines.append("| Source | Dependencies | All Satisfied? |")
    lines.append("|---|---|---|")
    for rel, flags, ok in layout_menu_rows[:60]:
        flagsum = ", ".join(flags[:8]) + (f", ... +{len(flags)-8} more" if len(flags) > 8 else "")
        lines.append(f"| {rel} | {flagsum} | {'Yes' if ok else 'No'} |")
    lines.append("")

    lines.append("## Unsatisfied Dependencies ({0} unique)".format(len(unsatisfied)))
    lines.append("")
    lines.append("| Missing Dependency | Referenced From (first 3) |")
    lines.append("|---|---|")
    for dep, srcs in list(unsatisfied.items())[:100]:
        srcs_s = "; ".join(srcs[:3]) + (f" (+{len(srcs)-3} more)" if len(srcs) > 3 else "")
        lines.append(f"| {dep} | {srcs_s} |")
    if len(unsatisfied) > 100:
        lines.append(f"| ...({len(unsatisfied)-100} more)... | |")
    lines.append("")

    if report["from_apk"]:
        lines.append("## Resources Recovered from APK")
        lines.append("")
        lines.append("| Resource | Source | HarmonyOS Target |")
        lines.append("|---|---|---|")
        for r in report["from_apk"]:
            lines.append(f"| {r[0]} | {r[1]} | {r[2]} |")
        lines.append("")

    if report["failed"]:
        lines.append("## Failed Conversions")
        lines.append("")
        lines.append("| Source | Error |")
        lines.append("|---|---|")
        for src, err in report["failed"][:100]:
            lines.append(f"| {src} | {err} |")
        lines.append("")

    lines.append("## Verification")
    lines.append(f"- All resources accounted for: {'Yes' if len(report['failed']) == 0 else 'No'}")
    lines.append(f"- All dependencies satisfied: {'Yes' if len(unsatisfied) == 0 else 'No'}")
    lines.append("")
    REPORT_PATH.write_text("\n".join(lines), encoding="utf-8")


if __name__ == "__main__":
    main()
