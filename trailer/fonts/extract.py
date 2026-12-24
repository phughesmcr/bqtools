"""Writes a font's outlines and kerning as text, for `film` to draw with.

uv run --with fonttools --with uharfbuzz --with skia-pathops python extract.py FONT OUT [WEIGHT]
"""

import io
import sys

import uharfbuzz as hb
from fontTools.misc.transform import Identity
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.removeOverlaps import removeOverlaps
from fontTools.varLib.instancer import instantiateVariableFont

source, out = sys.argv[1:3]
font = TTFont(source)
if len(sys.argv) > 3:
    font = instantiateVariableFont(font, {"wght": float(sys.argv[3])})
removeOverlaps(font)

data = io.BytesIO()
font.save(data)
face = hb.Face(data.getvalue())
shaper = hb.Font(face)
names = font.getBestCmap()
glyphs = font.getGlyphSet()
chars = [chr(c) for c in range(33, 127) if c in names] + [c for c in "×—’·…" if ord(c) in names]
features = {"liga": False, "calt": False, "clig": False, "dlig": False}


def advance(text):
    buffer = hb.Buffer()
    buffer.add_str(text)
    buffer.guess_segment_properties()
    hb.shape(shaper, buffer, features)
    return sum(p.x_advance for p in buffer.glyph_positions)


scale = 1000 / face.upem
with open(out, "w") as f:
    f.write(f"s {advance(' ') * scale:.0f}\n")
    for c in chars:
        pen = SVGPathPen(glyphs, ntos=lambda x: f"{x:.0f}")
        glyphs[names[ord(c)]].draw(TransformPen(pen, Identity.scale(scale)))
        # One command and its numbers at a time, with spaces between, so that reading it is easy.
        path = "".join(f" {ch} " if ch.isalpha() else ch.replace(",", " ") for ch in pen.getCommands())
        path = " ".join(path.replace("-", " -").split())
        f.write(f"g {ord(c)} {advance(c) * scale:.0f} {path}\n")
    if len(sys.argv) > 3:
        alone = {c: advance(c) for c in chars}
        for a in chars:
            for b in chars:
                kern = (advance(a + b) - alone[a] - alone[b]) * scale
                if abs(kern) >= 1:
                    f.write(f"k {ord(a)} {ord(b)} {kern:.0f}\n")
