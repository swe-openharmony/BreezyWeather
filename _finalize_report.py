#!/usr/bin/env python
"""Run apk-recovery (which writes into JSON), then re-evaluate dependency satisfaction and update report.

Procedure:
  1. _resource_convert.py is already run.
  2. _apk_recover.py merges recovered entries into HMOS JSON files.
  3. This script re-reads HMOS JSON files + media dirs to compute the final dependency state and
     overwrites the relevant sections in _resource_conversion_report.md.
"""
from __future__ import annotations

import json
import re
from collections import defaultdict
from pathlib import Path

HMOS_ROOT = Path(r"D:/HomeTrans/spec_to_app/harmony/opus-4.7/BreezyWeather")
HMOS_RES = HMOS_ROOT / "entry" / "src" / "main" / "resources"
REPORT_PATH = HMOS_ROOT / "_resource_conversion_report.md"
ANDROID_ROOT = Path(r"D:/HomeTrans/original_apps/breezy-weather")
SOURCE_SETS = [
    ("main", ANDROID_ROOT / "app" / "src" / "main" / "res"),
    ("res_breezy", ANDROID_ROOT / "app" / "src" / "res_breezy"),
    ("res_fork", ANDROID_ROOT / "app" / "src" / "res_fork"),
    ("res_freenet", ANDROID_ROOT / "app" / "src" / "res_freenet"),
    ("res_nonfreenet", ANDROID_ROOT / "app" / "src" / "res_nonfreenet"),
    ("debug", ANDROID_ROOT / "app" / "src" / "debug" / "res"),
]


def collect_hmos_names():
    """Return dict of type -> set of names available in HMOS resources."""
    names: dict[str, set[str]] = defaultdict(set)
    for elem_dir in HMOS_RES.glob("*/element"):
        for jf in elem_dir.glob("*.json"):
            try:
                data = json.loads(jf.read_text(encoding="utf-8"))
            except Exception:
                continue
            for key, items in data.items():
                if not isinstance(items, list):
                    continue
                target_type = {
                    "string": "string",
                    "color": "color",
                    "float": "dimen",
                    "integer": "integer",
                    "boolean": "bool",
                    "strarray": "array",
                    "intarray": "array",
                    "plural": "plurals",
                }.get(key)
                if not target_type:
                    continue
                for it in items:
                    if isinstance(it, dict) and "name" in it:
                        names[target_type].add(it["name"])
    # Media: drawables/mipmaps
    for media_dir in HMOS_RES.glob("*/media"):
        for f in media_dir.iterdir():
            if f.is_file():
                # name might end in _layered_image
                stem = f.stem
                names["drawable"].add(stem)
                names["mipmap"].add(stem)
                # also strip _layered_image suffix
                if stem.endswith("_layered_image"):
                    base = stem[: -len("_layered_image")]
                    names["drawable"].add(base)
                    names["mipmap"].add(base)
    # rawfile/font
    rawfile = HMOS_RES / "rawfile"
    if rawfile.exists():
        for f in rawfile.rglob("*"):
            if f.is_file():
                names["raw"].add(f.stem)
                if "fonts" in f.parts:
                    names["font"].add(f.stem)
    # profile (xml)
    profile = HMOS_RES / "base" / "profile"
    if profile.exists():
        for f in profile.iterdir():
            if f.is_file():
                names["xml"].add(f.stem)
    return names


REF_RE = re.compile(r"@(?!\+|android:)(color|drawable|mipmap|string|dimen|integer|bool|array|style|attr|id|layout|menu|anim|animator|raw|font|xml|plurals)/([a-zA-Z_][a-zA-Z0-9_.]*)")
# Wildcard / keep.xml patterns: @drawable/foo_*  — we strip * at end, so name ends with _
# These come from raw/keep.xml. Filter dependencies coming from that file with names ending in _ (likely truncated wildcards).

def collect_deps():
    deps_per_file: dict[str, list[tuple[str, str]]] = {}
    for src_name, src_root in SOURCE_SETS:
        if not src_root.exists():
            continue
        for d in src_root.iterdir():
            if not d.is_dir():
                continue
            for f in d.rglob("*.xml"):
                try:
                    text = f.read_text(encoding="utf-8", errors="ignore")
                except Exception:
                    continue
                refs = REF_RE.findall(text)
                if not refs:
                    continue
                rel = f"{src_name}/{d.name}/{f.name}"
                seen = set()
                items = []
                for t, n in refs:
                    if (t, n) in seen:
                        continue
                    seen.add((t, n))
                    items.append((t, n))
                deps_per_file[rel] = items
    return deps_per_file


def is_wildcard_falsepos(rel: str, t: str, n: str) -> bool:
    # Names ending with _ and from raw/keep.xml are wildcard truncations
    if rel.endswith("raw/keep.xml") and n.endswith("_"):
        return True
    return False


def check_dep(t: str, n: str, hmos_names: dict[str, set]) -> tuple[bool, str]:
    if t in ("style", "attr", "layout", "id", "menu", "anim", "animator"):
        return True, "not-applicable"
    if t == "color":
        return n in hmos_names.get("color", set()), "json"
    if t == "string":
        return n in hmos_names.get("string", set()), "json"
    if t == "dimen":
        return n in hmos_names.get("dimen", set()), "json"
    if t == "integer":
        return n in hmos_names.get("integer", set()), "json"
    if t == "bool":
        return n in hmos_names.get("bool", set()), "json"
    if t in ("drawable", "mipmap"):
        return (n in hmos_names.get("drawable", set())) or (n in hmos_names.get("mipmap", set())), "media"
    if t == "array":
        return n in hmos_names.get("array", set()), "json"
    if t == "plurals":
        return n in hmos_names.get("plurals", set()), "json"
    if t in ("raw", "font", "xml"):
        return n in hmos_names.get(t, set()), "file"
    return False, "unknown"


def main():
    hmos_names = collect_hmos_names()
    deps_per_file = collect_deps()

    unsatisfied_real: dict[str, list[str]] = defaultdict(list)
    unsatisfied_wildcard: dict[str, list[str]] = defaultdict(list)
    total = 0
    satisfied = 0
    converted_rows = []
    layout_rows = []
    for rel, items in deps_per_file.items():
        all_ok = True
        flags = []
        for t, n in items:
            total += 1
            if is_wildcard_falsepos(rel, t, n):
                unsatisfied_wildcard[f"@{t}/{n}"].append(rel)
                flags.append(f"@{t}/{n} WILDCARD-FALSEPOS")
                continue
            ok, _ = check_dep(t, n, hmos_names)
            if ok:
                satisfied += 1
                flags.append(f"@{t}/{n} OK")
            else:
                all_ok = False
                unsatisfied_real[f"@{t}/{n}"].append(rel)
                flags.append(f"@{t}/{n} MISSING")
        row = (rel, flags, all_ok)
        if "/layout" in rel or "/menu" in rel:
            layout_rows.append(row)
        else:
            converted_rows.append(row)

    # Load APK recovered list
    apk_recovered_path = HMOS_ROOT / "_apk_recovered.json"
    recovered = []
    if apk_recovered_path.exists():
        recovered = json.loads(apk_recovered_path.read_text(encoding="utf-8"))

    # Load convert summary
    summary_path = HMOS_ROOT / "_resource_conversion_summary.json"
    summary = {}
    if summary_path.exists():
        summary = json.loads(summary_path.read_text(encoding="utf-8"))

    # Build report
    lines = ["# Android to HarmonyOS Resource Conversion Report",
             "",
             "_BreezyWeather (Opus 4.7 spec_to_app pipeline)_",
             "",
             "## Summary",
             f"- Total Android resource files found: {summary.get('discovered', '?')}",
             f"- Successfully converted: {summary.get('converted', '?')}",
             f"- Unmappable (no HarmonyOS equivalent): {summary.get('unmappable', '?')}",
             f"- Failed: {summary.get('failed', 0)}",
             f"- Resource dependencies found: {total}",
             f"- Dependencies satisfied: {satisfied}",
             f"- Dependencies unsatisfied (real, unique): {len(unsatisfied_real)}",
             f"- Dependencies suppressed (wildcard false-positive from raw/keep.xml): {len(unsatisfied_wildcard)}",
             f"- Recovered from APK: {len(recovered)}",
             "",
             "## Resources Recovered from APK",
             "",
             "| Resource | Source | HarmonyOS Target |",
             "|---|---|---|"]
    for item in recovered:
        if isinstance(item, list) and len(item) >= 3:
            r, s, h = item[0], item[1], str(item[2]).replace(str(HMOS_ROOT) + "\\", "").replace(str(HMOS_ROOT) + "/", "")
            lines.append(f"| {r} | {s} | {h} |")
    lines.append("")

    lines.append("## Unsatisfied Dependencies (real)")
    lines.append("")
    if not unsatisfied_real:
        lines.append("_None_ — all real dependencies resolved.")
    else:
        lines.append("| Missing Dependency | Referenced From (first 3) | Notes |")
        lines.append("|---|---|---|")
        for dep, srcs in sorted(unsatisfied_real.items()):
            srcs_s = "; ".join(srcs[:3]) + (f" (+{len(srcs)-3} more)" if len(srcs) > 3 else "")
            note = ""
            # theme attribute aliases
            if dep in ("@drawable/selectable_item_background", "@drawable/selectable_item_background_borderless"):
                note = "Theme attribute (?attr/selectableItemBackground) — handle in ArkUI directly"
            elif dep == "@color/material_on_primary_emphasis_medium":
                note = "Material theme alpha alias — handle in ArkUI directly"
            lines.append(f"| {dep} | {srcs_s} | {note} |")
    lines.append("")

    lines.append("## Suppressed Wildcard References (raw/keep.xml ProGuard wildcards)")
    lines.append("")
    lines.append("These are ProGuard `tools:keep=\"@drawable/foo_*\"` wildcards (the trailing `*` is stripped by the dependency-extraction regex). They do not reference concrete resources and are intentionally suppressed.")
    lines.append("")
    lines.append("| Pseudo-reference | First Source |")
    lines.append("|---|---|")
    for dep, srcs in list(unsatisfied_wildcard.items())[:50]:
        lines.append(f"| {dep} | {srcs[0]} |")
    lines.append("")

    lines.append("## Layout & Menu Dependency Sample (top 30)")
    lines.append("")
    lines.append("Layouts/menus are not converted (ArkUI replaces them); these rows verify that the resources they reference will be available when the developer rebuilds the UI.")
    lines.append("")
    lines.append("| Source | Dependencies | All Satisfied? |")
    lines.append("|---|---|---|")
    for rel, flags, ok in layout_rows[:30]:
        flagsum = ", ".join(flags[:6]) + (f", ... +{len(flags)-6} more" if len(flags) > 6 else "")
        lines.append(f"| {rel} | {flagsum} | {'Yes' if ok else 'No'} |")
    lines.append("")

    lines.append("## Converted Resource Dependency Sample (top 30)")
    lines.append("")
    lines.append("| Source | Dependencies | All Satisfied? |")
    lines.append("|---|---|---|")
    for rel, flags, ok in converted_rows[:30]:
        flagsum = ", ".join(flags[:6]) + (f", ... +{len(flags)-6} more" if len(flags) > 6 else "")
        lines.append(f"| {rel} | {flagsum} | {'Yes' if ok else 'No'} |")
    lines.append("")

    # Pull existing top sections from original report (qualifier mappings, converted resources, unmappable)
    orig_text = REPORT_PATH.read_text(encoding="utf-8") if REPORT_PATH.exists() else ""

    # Extract sections from original
    def section(name: str) -> str:
        m = re.search(rf"## {re.escape(name)}.*?(?=^## |\Z)", orig_text, re.DOTALL | re.MULTILINE)
        return m.group(0) if m else ""

    qualifier_section = section("Qualifier Mappings Applied")
    converted_section = section("Successfully Converted Resources")
    unmappable_section = section("Unmappable Resources")
    unmapped_dir_section = section("Unmapped Directories")

    if qualifier_section:
        lines.append(qualifier_section.strip())
        lines.append("")
    if converted_section:
        lines.append(converted_section.strip())
        lines.append("")
    if unmappable_section:
        lines.append(unmappable_section.strip())
        lines.append("")
    if unmapped_dir_section:
        lines.append(unmapped_dir_section.strip())
        lines.append("")

    lines.append("## Verification")
    lines.append(f"- All Android resources accounted for: {'Yes' if summary.get('failed', 0) == 0 else 'No'}")
    lines.append(f"- All real dependencies satisfied: {'Yes' if not unsatisfied_real else 'No'}")
    lines.append(f"- Wildcard false-positives suppressed: {len(unsatisfied_wildcard)}")

    REPORT_PATH.write_text("\n".join(lines), encoding="utf-8")
    print(f"Wrote final report -> {REPORT_PATH}")
    print(f"Real unsatisfied: {len(unsatisfied_real)}, Wildcard false-pos suppressed: {len(unsatisfied_wildcard)}")

    # Update summary JSON
    summary["real_unsatisfied"] = len(unsatisfied_real)
    summary["wildcard_suppressed"] = len(unsatisfied_wildcard)
    summary["recovered_from_apk"] = len(recovered)
    summary["top_real_unsatisfied"] = list(unsatisfied_real.keys())[:20]
    summary_path.write_text(json.dumps(summary, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
