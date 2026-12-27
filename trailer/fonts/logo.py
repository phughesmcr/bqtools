"""Writes the name in `assets/bqtools.svg` as two letters, in the form that extract.py writes: 1 is the splash, and 2
the letters on it. The splash is cut where the letters and the small line under them are, with a gap around them.

uv run --with fonttools --with skia-pathops python logo.py ../../assets/bqtools.svg logo.txt
"""

import re
import sys
import xml.etree.ElementTree as ET

import pathops
from fontTools.misc.transform import Identity
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.svgLib.path import parse_path

NS = "{http://www.w3.org/2000/svg}"
root = ET.parse(sys.argv[1]).getroot()
named = {e.get("id"): e for e in root.iter() if e.get("id")}


def moved(at, text):
    """`at` after a `transform` of the SVG."""
    for name, numbers in re.findall(r"(\w+)\(([^)]*)\)", text or ""):
        n = [float(x) for x in numbers.replace(",", " ").split()]
        if name == "translate":
            at = at.translate(n[0], n[1] if len(n) > 1 else 0)
        elif name == "scale":
            at = at.scale(*n)
        elif name == "rotate":
            at = at.rotate(n[0] * 3.141592653589793 / 180)
    return at


def shapes(e, at, fill="#000", masked=False):
    """Every path under `e`, with its colour and whether the mask cuts it."""
    at, fill = moved(at, e.get("transform")), e.get("fill", fill)
    masked = masked or e.get("mask") is not None
    if e.tag == NS + "use":
        yield from shapes(named[e.get("href")[1:]], at, fill, masked)
    elif e.tag == NS + "path":
        path = pathops.Path()
        parse_path(e.get("d"), TransformPen(path.getPen(allow_open_paths=False), at))
        yield path, fill, masked
    elif e.tag in (NS + "g", NS + "svg"):
        for child in e:
            yield from shapes(child, at, fill, masked)


def join(paths):
    """All of the paths as one."""
    whole = pathops.Path()
    for p in paths:
        whole = pathops.op(whole, p, pathops.PathOp.UNION)
    return whole


def cut(a, b):
    """What's left of `a` without `b`."""
    return pathops.op(a, b, pathops.PathOp.DIFFERENCE)


# Flipped, as a font's outlines have their y axis upwards.
start = Identity.scale(1, -1)
drawn = [group for group in root if group.tag == NS + "g"]
splat_at = moved(start, drawn[0].get("transform"))
all_shapes = list(shapes(drawn[0], start))
holes = join(p for p, fill, _ in (s for e in named["q"] if e.get("fill") is None for s in shapes(e, splat_at)))
letter_groups = [g for g in drawn[1] if g.tag == NS + "g"]
letters = join(p for p, _, _ in shapes(letter_groups[0], start))
line = join(p for p, _, _ in shapes(letter_groups[1], start))
fat = pathops.Path(letters)
fat.stroke(8, pathops.LineCap.ROUND_CAP, pathops.LineJoin.ROUND_JOIN, 4)
fat.convertConicsToQuads()
fat = join([fat, letters, line])
drop = join(p for p, fill, _ in all_shapes if fill == "#dc1f3a")
splat = join(p for p, fill, _ in all_shapes if fill != "#dc1f3a")
splat = cut(cut(cut(splat, drop), holes), fat)
letters = join([letters, cut(cut(drop, holes), fat)])

with open(sys.argv[2], "w") as f:
    for number, path in enumerate([splat, letters], 1):
        pen = SVGPathPen(None, ntos=lambda x: f"{x:.1f}".removesuffix(".0"))
        path.draw(pen)
        text = "".join(f" {ch} " if ch.isalpha() else ch.replace(",", " ") for ch in pen.getCommands())
        text = " ".join(text.replace("-", " -").split())
        right = path.bounds[2]
        f.write(f"{number} {right:.0f} {text}\n")
