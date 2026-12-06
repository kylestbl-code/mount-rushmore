"""Write an artboard from an .rml file as a static SVG, in its design pose.

    python tools/rml_to_svg.py game/mountain.rml exports/Mountain.svg

Rive has no SVG export, so this redraws the artboard from its source. It covers
what mountain.rml uses: nodes and shapes (position, scale, opacity), point paths,
rectangles, ellipses, solid fills and strokes, clipping, draw rules, transform
constraints and the multiply blend mode. Animations and data binding are ignored,
and anything with zero opacity (the reaction-only mouths and squints) is left out.
"""
import math
import sys
import xml.etree.ElementTree as ET

CIRCLE = 0.5522847493
TRANSFORMS = ("Artboard", "Node", "Shape")
PATHS = ("PointsPath", "Rectangle", "Ellipse")


def num(el, key, default=0.0):
    return float(el.get(key, default))


def fmt(v):
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def mul(m, n):
    a, b, c, d, e, f = m
    A, B, C, D, E, F = n
    return (a * A + c * B, b * A + d * B, a * C + c * D, b * C + d * D,
            a * E + c * F + e, b * E + d * F + f)


class Doc:
    def __init__(self, path):
        self.root = ET.parse(path).getroot()
        self.artboard = self.root.find("Artboard")
        self.parent = {c: p for p in self.root.iter() for c in p}
        self.by_id = {e.get("id"): e for e in self.root.iter() if e.get("id")}
        self._world = {}

    def local(self, el):
        if el.tag == "Artboard":
            return (1, 0, 0, 1, 0, 0)
        return (num(el, "scaleX", 1), 0, 0, num(el, "scaleY", 1), num(el, "x"), num(el, "y"))

    def world(self, el):
        if el in self._world:
            return self._world[el]
        con = el.find("TransformConstraint")
        if con is not None:
            m = self.world(self.by_id[con.get("targetId")])
        elif el.tag == "Artboard":
            m = self.local(el)
        else:
            m = mul(self.world(self.parent[el]), self.local(el))
        self._world[el] = m
        return m

    def chain(self, el):
        while el is not None and el.tag != "Rive":
            yield el
            el = self.parent.get(el)

    def opacity(self, el):
        o = 1.0
        for a in self.chain(el):
            o *= num(a, "opacity", 1)
        return o

    def clips(self, el):
        out = []
        for a in self.chain(el):
            for c in a.findall("ClippingShape"):
                out.append(c.get("sourceId"))
        return tuple(reversed(out))

    def draw_order(self):
        """Shapes from front to back, with draw rules applied."""
        order = [e for e in self.artboard.iter("Shape")]
        for rules in self.artboard.iter("DrawRules"):
            target = self.by_id.get(rules.get("drawTargetId"))
            if target is None:
                continue
            owner = self.parent[rules]
            moved = [e for e in owner.iter("Shape")]
            anchor = self.by_id[target.get("drawableId")]
            order = [e for e in order if e not in moved]
            i = order.index(anchor)
            if target.get("placementValue") == "after":
                i += 1
            order[i:i] = moved
        return order


# ---- geometry ---------------------------------------------------------------

def polar(pos, rot, dist):
    return (pos[0] + math.cos(rot) * dist, pos[1] + math.sin(rot) * dist)


def vertices(path):
    """Each vertex as (pos, in, out, radius, is_cubic), in the shape's space."""
    ox, oy = num(path, "x"), num(path, "y")
    out = []
    if path.tag == "Rectangle":
        w, h = num(path, "width"), num(path, "height")
        l, t = ox - w * num(path, "originX", 0.5), oy - h * num(path, "originY", 0.5)
        r = num(path, "cornerRadiusTL")
        for p in ((l, t), (l + w, t), (l + w, t + h), (l, t + h)):
            out.append((p, p, p, r, False))
    elif path.tag == "Ellipse":
        w, h = num(path, "width"), num(path, "height")
        cx = ox + w * (0.5 - num(path, "originX", 0.5))
        cy = oy + h * (0.5 - num(path, "originY", 0.5))
        rx, ry = w / 2, h / 2
        kx, ky = rx * CIRCLE, ry * CIRCLE
        out = [
            ((cx, cy - ry), (cx - kx, cy - ry), (cx + kx, cy - ry), 0, True),
            ((cx + rx, cy), (cx + rx, cy - ky), (cx + rx, cy + ky), 0, True),
            ((cx, cy + ry), (cx + kx, cy + ry), (cx - kx, cy + ry), 0, True),
            ((cx - rx, cy), (cx - rx, cy + ky), (cx - rx, cy - ky), 0, True),
        ]
    else:
        for v in path:
            p = (ox + num(v, "x"), oy + num(v, "y"))
            if v.tag == "StraightVertex":
                out.append((p, p, p, num(v, "radius"), False))
            elif v.tag == "CubicDetachedVertex":
                out.append((p, polar(p, num(v, "inRotation"), num(v, "inDistance")),
                            polar(p, num(v, "outRotation"), num(v, "outDistance")), 0, True))
            elif v.tag == "CubicMirroredVertex":
                r, d = num(v, "rotation"), num(v, "distance")
                out.append((p, polar(p, r, -d), polar(p, r, d), 0, True))
            elif v.tag == "CubicAsymmetricVertex":
                r = num(v, "rotation")
                out.append((p, polar(p, r, -num(v, "inDistance")),
                            polar(p, r, num(v, "outDistance")), 0, True))
    return out


def ideal_distance(to_prev, to_next, radius):
    cross = to_prev[0] * to_next[1] - to_prev[1] * to_next[0]
    dot = to_prev[0] * to_next[0] + to_prev[1] * to_next[1]
    angle = abs(math.atan2(cross, dot))
    if angle == 0:
        return radius
    k = (4 / 3) * math.tan(math.pi / (2 * ((2 * math.pi) / angle))) * radius
    k *= (1 + math.cos(angle)) if angle < math.pi / 2 else (2 - math.sin(angle))
    return min(radius, k)


def path_d(path):
    vs = vertices(path)
    closed = path.tag != "PointsPath" or path.get("isClosed") == "true"
    n = len(vs)
    if n < 2:
        return ""
    cmds = []
    P = lambda p: f"{fmt(p[0])} {fmt(p[1])}"

    def corner(i):
        """A rounded straight vertex: (start, control1, control2, end) or None."""
        pos, _, _, radius, cubic = vs[i]
        if cubic or radius <= 0 or (not closed and i in (0, n - 1)):
            return None
        pv, nv = vs[(i - 1) % n], vs[(i + 1) % n]
        prev_pt = pv[2] if pv[4] else pv[0]
        next_pt = nv[1] if nv[4] else nv[0]
        tp = (prev_pt[0] - pos[0], prev_pt[1] - pos[1])
        tn = (next_pt[0] - pos[0], next_pt[1] - pos[1])
        lp, ln = math.hypot(*tp), math.hypot(*tn)
        if lp == 0 or ln == 0:
            return None
        tp, tn = (tp[0] / lp, tp[1] / lp), (tn[0] / ln, tn[1] / ln)
        r = min(lp / 2, ln / 2, radius)
        k = r - ideal_distance(tp, tn, r)
        at = lambda t, s: (pos[0] + t[0] * s, pos[1] + t[1] * s)
        return at(tp, r), at(tp, k), at(tn, k), at(tn, r)

    first = corner(0)
    if first:
        start = start_in = first[0]
        cmds.append(f"M{P(first[0])}C{P(first[1])} {P(first[2])} {P(first[3])}")
        out, prev_cubic, start_cubic = first[3], False, False
    else:
        pos, vin, vout, _, cubic = vs[0]
        start, start_in, start_cubic = pos, vin, cubic
        cmds.append(f"M{P(pos)}")
        out, prev_cubic = (vout if cubic else pos), cubic

    for i in range(1, n):
        pos, vin, vout, _, cubic = vs[i]
        if cubic:
            cmds.append(f"C{P(out)} {P(vin)} {P(pos)}")
            out, prev_cubic = vout, True
            continue
        c = corner(i)
        target = c[0] if c else pos
        cmds.append(f"C{P(out)} {P(target)} {P(target)}" if prev_cubic else f"L{P(target)}")
        if c:
            cmds.append(f"C{P(c[1])} {P(c[2])} {P(c[3])}")
            out = c[3]
        else:
            out = pos
        prev_cubic = False

    if closed:
        if prev_cubic or start_cubic:
            cmds.append(f"C{P(out)} {P(start_in)} {P(start)}")
        cmds.append("Z")
    return "".join(cmds)


def shape_d(shape):
    return "".join(path_d(p) for p in shape if p.tag in PATHS)


# ---- output -----------------------------------------------------------------

def colour(paint):
    c = paint.find("SolidColor")
    if c is None:
        return None, 0
    v = c.get("colorValue")
    return "#" + v[2:].lower(), int(v[:2], 16) / 255


def matrix(m):
    if m == (1, 0, 0, 1, 0, 0):
        return ""
    return ' transform="matrix(' + " ".join(fmt(v) for v in m) + ')"'


def convert(src, dst):
    doc = Doc(src)
    ab = doc.artboard
    W, H = num(ab, "width"), num(ab, "height")

    clip_ids, defs = {}, []
    for el in ab.iter():
        for c in el.findall("ClippingShape"):
            sid = c.get("sourceId")
            if sid in clip_ids:
                continue
            source = doc.by_id[sid]
            name = "clip-" + (source.get("name") or sid).replace(" ", "-") + "-" + sid.split(":")[-1]
            clip_ids[sid] = name
            parts = [f'<path d="{shape_d(s)}"{matrix(doc.world(s))}/>' for s in source.iter("Shape")]
            defs.append(f'<clipPath id="{name}">{"".join(parts)}</clipPath>')

    used, body, open_clips = set(), [], ()

    def set_clips(want):
        nonlocal open_clips
        keep = 0
        while keep < min(len(want), len(open_clips)) and want[keep] == open_clips[keep]:
            keep += 1
        for _ in open_clips[keep:]:
            body.append("</g>")
        for sid in want[keep:]:
            body.append(f'<g clip-path="url(#{clip_ids[sid]})">')
        open_clips = want

    for shape in reversed(doc.draw_order()):
        # A feathered fill is a soft shadow (the frame's inner edge). SVG has no
        # plain equivalent, and drawn solid it would cover the picture, so leave it out.
        paints = [p for p in shape if p.tag in ("Fill", "Stroke")
                  and not any(f.get("isEnabled", "true") != "false" for f in p.iter("Feather"))]
        opacity = doc.opacity(shape)
        d = shape_d(shape)
        if not paints or opacity <= 0 or not d:
            continue
        set_clips(doc.clips(shape))

        name = shape.get("name") or "shape"
        ident, k = name, 2
        while ident in used:
            ident, k = f"{name}-{k}", k + 1
        used.add(ident)

        def attrs(p):
            col, alpha = colour(p)
            alpha *= opacity
            if p.tag == "Fill":
                a = f' fill="{col}"'
                if alpha < 0.999:
                    a += f' fill-opacity="{fmt(alpha)}"'
                if p.get("fillRule") == "evenOdd":
                    a += ' fill-rule="evenodd"'
                return a
            a = f' stroke="{col}" stroke-width="{fmt(num(p, "thickness", 1))}"'
            if alpha < 0.999:
                a += f' stroke-opacity="{fmt(alpha)}"'
            if p.get("cap"):
                a += f' stroke-linecap="{p.get("cap")}"'
            if p.get("join"):
                a += f' stroke-linejoin="{p.get("join")}"'
            return a

        blend = shape.get("blendModeValue")
        style = f' style="mix-blend-mode:{blend}"' if blend else ""
        common = f'{matrix(doc.world(shape))}{style} d="{d}"'
        tags = [p.tag for p in paints]
        if tags == ["Fill", "Stroke"]:
            body.append(f'<path id="{ident}"{attrs(paints[0])}{attrs(paints[1])}{common}/>')
        elif len(paints) == 1:
            none = ' fill="none"' if tags[0] == "Stroke" else ""
            body.append(f'<path id="{ident}"{none}{attrs(paints[0])}{common}/>')
        else:
            body.append(f'<g id="{ident}">')
            for p in paints:
                none = ' fill="none"' if p.tag == "Stroke" else ""
                body.append(f'<path{none}{attrs(p)}{common}/>')
            body.append("</g>")
    set_clips(())

    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{fmt(W)}" height="{fmt(H)}" '
           f'viewBox="0 0 {fmt(W)} {fmt(H)}">\n<title>{ab.get("name")}</title>\n'
           f'<defs>\n' + "\n".join(defs) + "\n</defs>\n" + "\n".join(body) + "\n</svg>\n")
    with open(dst, "w", encoding="utf-8", newline="\n") as f:
        f.write(svg)
    print(f"{dst}: {len(used)} shapes, {len(defs)} clips, {fmt(W)} x {fmt(H)}")


if __name__ == "__main__":
    convert(sys.argv[1], sys.argv[2])
