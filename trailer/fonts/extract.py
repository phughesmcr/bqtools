"""Writes the letters of a font as text, for `film` to draw with: a line for each, with its number in Unicode, how wide
it is, and its outline. All lengths are in thousandths of the font's size.

uv run --with fonttools --with skia-pathops python extract.py JetBrainsMono-Bold.ttf jetbrains-mono-bold.txt
"""

import sys

from fontTools.misc.transform import Identity
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.removeOverlaps import removeOverlaps

source, out = sys.argv[1:3]
font = TTFont(source)
removeOverlaps(font)
names = font.getBestCmap()
glyphs = font.getGlyphSet()
chars = [chr(c) for c in range(33, 127) if c in names] + [c for c in "×—’·…" if ord(c) in names]
scale = 1000 / font["head"].unitsPerEm

with open(out, "w") as f:
    for c in chars:
        pen = SVGPathPen(glyphs, ntos=lambda x: f"{x:.0f}")
        glyph = glyphs[names[ord(c)]]
        glyph.draw(TransformPen(pen, Identity.scale(scale)))
        # One command and its numbers at a time, with spaces between, so that reading it is easy.
        path = "".join(f" {ch} " if ch.isalpha() else ch.replace(",", " ") for ch in pen.getCommands())
        path = " ".join(path.replace("-", " -").split())
        f.write(f"{ord(c)} {glyph.width * scale:.0f} {path}\n")
