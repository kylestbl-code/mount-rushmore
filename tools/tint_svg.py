"""Tint a greyscale SVG the way a solid set to the Color blend mode does.

    python tools/tint_svg.py in.svg out.svg --color FA6E64 --opacity 0.8 --crush 0.25

For every fill and stroke colour it keeps the brightness of the grey and takes
hue and saturation from the tint (the Color blend mode), mixes that back over
the grey by --opacity, then darkens the darks with --crush (0 = off; lights are
left alone). The input is an SVG written by tools/rml_to_svg.py, where every
shape carries its Rive name as its id.

  --layers FA96C8:1,469BCA:0.8   several solids stacked, bottom first (colour:opacity)
  --skip sky,sky-beam,frame      names (or name prefixes ending in *) left untouched
  --map washington=FA9E58,...    a different tint for shapes whose name starts with
                                 a prefix; everything else gets --color or --layers.
                                 A value can be a stack joined with +, and the first
                                 matching prefix wins:
                                 lincoln-rock=FA96C8:0.5,lincoln=FA96C8:0.5+469BCA:0.25
                                 A stack can end with a brightness step: +x0.94 is 6% darker.

It prints nothing about Rive and changes nothing in the project: it is for
choosing the look. The same arithmetic can then rewrite the colours in the .rml.
"""
import argparse
import re


def rgb(h):
    h = h.lstrip("#")
    if len(h) == 3:
        h = "".join(c * 2 for c in h)
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def hexa(c):
    return "#" + "".join(f"{round(max(0, min(1, v)) * 255):02x}" for v in c)


def lum(c):
    return 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


def set_lum(c, l):
    """The Color blend mode's core step, as in the W3C compositing spec."""
    d = l - lum(c)
    c = [v + d for v in c]
    L, n, x = lum(c), min(c), max(c)
    if n < 0:
        c = [L + (v - L) * L / (L - n) for v in c]
    if x > 1:
        c = [L + (v - L) * (1 - L) / (x - L) for v in c]
    return c


def crush(v, k):
    """Darkens darks, leaves lights: 0 stays 0, 1 stays 1, the pull fades toward white."""
    return v * (1 - k * (1 - v) ** 2)


def tint(grey, layers, k):
    """layers: (colour, opacity) pairs, bottom first, each a Color-blend solid."""
    c = rgb(grey)
    for colour, opacity in layers:
        if colour == "*":          # a brightness step: x0.94 is 6% darker
            c = [v * opacity for v in c]
            continue
        blended = set_lum(rgb(colour), lum(c))
        c = [b + (t - b) * opacity for b, t in zip(c, blended)]
    return hexa([crush(v, k) for v in c])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--color", default="FA6E64")
    ap.add_argument("--opacity", type=float, default=0.8)
    ap.add_argument("--crush", type=float, default=0.25)
    ap.add_argument("--skip", default="sky,sky-beam,frame")
    ap.add_argument("--map", default="")
    ap.add_argument("--layers", default="",
                    help="stacked tints, bottom first, e.g. FA96C8:1,469BCA:0.8; replaces --color/--opacity")
    a = ap.parse_args()

    skip = [s for s in a.skip.split(",") if s]
    def stack_of(text):
        """FA96C8:0.5+469BCA:0.25 -> [(colour, opacity), ...], bottom first"""
        return [("*", float(l[1:])) if l.startswith("x") else (l.split(":")[0], float(l.split(":")[1]))
                for l in re.split(r"[+,]", text) if l]

    layers = stack_of(a.layers)
    rules = []
    for r in a.map.split(","):
        if r:
            prefix, value = r.split("=")
            rules.append((prefix, stack_of(value) if (":" in value or value.startswith("x")) else [(value, a.opacity)]))

    def skipped(name):
        return any(name == s or (s.endswith("*") and name.startswith(s[:-1])) for s in skip)

    def stack_for(name):
        for prefix, stack in rules:
            if name.startswith(prefix):
                return stack
        return layers or [(a.color, a.opacity)]

    out, name = [], ""
    for line in open(a.src, encoding="utf-8").read().split("\n"):
        m = re.search(r'<(?:path|g) id="([^"]+)"', line)
        if m:
            name = m.group(1)
        if line.startswith("<clipPath") or not name or skipped(name):
            out.append(line)
            continue
        stack = stack_for(name)
        line = re.sub(r'(fill|stroke)="(#[0-9a-fA-F]{3,6})"',
                      lambda g: f'{g.group(1)}="{tint(g.group(2), stack, a.crush)}"', line)
        out.append(line)
        if line.startswith("</g>"):
            name = ""
    open(a.dst, "w", encoding="utf-8", newline="\n").write("\n".join(out))
    print(f"{a.dst}: base {layers or [(a.color, a.opacity)]}, {len(rules)} prefix rules, crush {a.crush}, skipped {skip}")


if __name__ == "__main__":
    main()
