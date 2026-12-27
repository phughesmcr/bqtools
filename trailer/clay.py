#!/usr/bin/env python3
"""Takes the lamps out of Horde's level and puts it under an even grey sky, for the film to show it as bare clay.

    python3 clay.py start.map OUT.map
"""
import re, sys

SKY = {
    "_sunlight": "110", "_sunlight_mangle": "250 -50 0", "_sunlight_penumbra": "20", "_sunlight2": "150",
    "_sunlight2_dirt": "1", "_dirt": "1", "_dirtdepth": "160", "_dirtgain": "0.7", "_minlight": "70",
    "_minlight_dirt": "1",
}

with open(sys.argv[1]) as file:
    text = file.read()
# The level's own light goes, and so do all lamps, and the surfaces that shine.
text = re.sub(r'"_(sunlight|bounce|dirt|minlight)\w*" "[^"]*"\n', "", text)
text = re.sub(r'"_surface" "[^"]*"\n', "", text)
text = re.sub(r'"classname" "light[^"]*"', '"classname" "info_notnull"', text)
text = text.replace('"light" "', '"_was" "')
sky = "".join(f'"{key}" "{value}"\n' for key, value in SKY.items())
text = text.replace('"sky" "dusk"\n', '"sky" "dusk"\n' + sky, 1)
with open(sys.argv[2], "w") as file:
    file.write(text)
