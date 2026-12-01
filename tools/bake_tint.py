"""Write the tinted colours into game/mountain.rml.

    python tools/bake_tint.py

The grey art is kept in art/mountain-grey.rml. This reads each colour from
there, applies the recipe below (the same arithmetic as tools/tint_svg.py),
and writes the result into game/mountain.rml, matching colours by their id.
Nothing but colour values changes, so it can be run again after the recipe
or the grey art changes. Edit grey colours in art/mountain-grey.rml, not in
game/mountain.rml, or the next run overwrites them.

A shape's tint comes from the first rule its own name starts with; if none
does, from the nearest group above it whose name does; otherwise BASE.
"""
import os
import re
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from tint_svg import tint  # noqa: E402

PINK, BLUE, RED = "FA96C8", "469BCA", "FA6E64"
CRUSH = 0.25
BASE = [(PINK, 0.75)]
WASHINGTON = BASE + [(BLUE, 0.15), ("*", 0.94)]     # and 6% darker
JEFFERSON = BASE + [(RED, 0.20)]
LINCOLN = BASE + [(BLUE, 0.10)]
# Set outright. Kyle made the frame the sky colour in the Rive editor on 2026-12-01.
FIXED = {"sky": "FFC98A", "sky-beam": "FFE2B8", "frame": "FFC98A"}
UNTOUCHED = set()

RULES = [                                            # first match wins
    ("washington-shadow", BASE), ("jefferson-shadow-on-rock", JEFFERSON),
    ("jefferson-shadow", BASE),
    ("back-rock-top", BASE), ("back-rock-side", BASE), ("back-rock", JEFFERSON),
    ("jefferson", JEFFERSON), ("mid-rock", JEFFERSON),
    ("cliffs-shade-right", LINCOLN), ("cliffs-right", LINCOLN), ("lincoln", LINCOLN),
    ("chin-rock", LINCOLN), ("corner-rock", LINCOLN),
    ("washington", WASHINGTON), ("base", WASHINGTON), ("left-crag", WASHINGTON),
    ("rock-mid", WASHINGTON), ("cliffs", WASHINGTON),
]

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GREY, OUT = os.path.join(ROOT, "art", "mountain-grey.rml"), os.path.join(ROOT, "game", "mountain.rml")


def rule_for(name):
    for prefix, stack in RULES:
        if name.startswith(prefix):
            return stack
    return None


def main():
    grey = {i: c for c, i in re.findall(
        r'<SolidColor colorValue="(\w{8})"[^>]*\bid="([^"]+)"', open(GREY, encoding="utf-8").read())}
    raw = open(OUT, "rb").read().decode("utf-8")
    root = ET.fromstring(raw)
    parent = {c: p for p in root.iter() for c in p}
    new, missing = {}, []
    for shape in root.iter("Shape"):
        name = shape.get("name") or ""
        stack, el = rule_for(name), shape
        while stack is None and el in parent:
            el = parent[el]
            stack = rule_for(el.get("name") or "")
        for colour in shape.iter("SolidColor"):
            cid = colour.get("id")
            if name in UNTOUCHED:
                continue
            if cid not in grey:
                missing.append(name)
                continue
            g = grey[cid]
            if name in FIXED:
                new[cid] = g[:2] + FIXED[name]
            else:
                new[cid] = g[:2] + tint("#" + g[2:], stack or BASE, CRUSH)[1:].upper()

    def swap(m):
        return f'<SolidColor colorValue="{new.get(m.group(3), m.group(1))}"{m.group(2)}id="{m.group(3)}"'

    out = re.sub(r'<SolidColor colorValue="(\w{8})"([^>]*?\b)id="([^"]+)"', swap, raw)
    open(OUT, "wb").write(out.encode("utf-8"))
    print(f"{len(new)} colours written to game/mountain.rml")
    if missing:
        print("NOT TINTED (no grey colour on record; add them to art/mountain-grey.rml):", sorted(set(missing)))


if __name__ == "__main__":
    main()
