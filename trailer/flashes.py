#!/usr/bin/env python3
"""Measures how often a film flashes, as fast flashes can cause seizures.

    uv run --with numpy flashes.py FILM

It counts as WCAG does. A change is a tenth of the brightest white or more, where the darker side isn't bright itself.
A flash is a change and the one back. It counts when a quarter of any window changes at once, which is a third of the
picture wide and high. What only moves makes one place brighter and the next darker, so a window has changed by what
there is more of. The light of each window as a whole counts too, by the same steps. All of it is done again for red,
where WCAG only counts a red that is nearly pure, and this counts any. The film passes if no window has more than three
flashes in any second.
"""
import subprocess, sys

import numpy

WIDTH, HEIGHT, RATE = 96, 54, 60
SHARE = 0.25
# A step of light, and how bright the darker side may be. Red has no such bound.
STEP, BRIGHT = 0.1, 0.8
RED_STEP, ANY = 20 / 320, float("inf")
WINDOW, APART = (32, 18), 4
# How many pictures in a row are at once.
NEAR = 3


def read_film(path):
    """The light and the red of each cell of a coarse grid, for each picture."""
    command = ["ffmpeg", "-loglevel", "error", "-i", path, "-vf", f"fps={RATE},scale={WIDTH}:{HEIGHT}:flags=area",
               "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    data = subprocess.run(command, capture_output=True, check=True).stdout
    colours = numpy.frombuffer(data, numpy.uint8).reshape(-1, HEIGHT, WIDTH, 3) / 255.0
    linear = numpy.where(colours <= 0.04045, colours / 12.92, ((colours + 0.055) / 1.055) ** 2.4)
    red = linear @ numpy.array([1.0, -1.0, -1.0])
    return linear @ numpy.array([0.2126, 0.7152, 0.0722]), numpy.maximum(red, 0.0)


def changes_of(light, step, bright):
    """1 where a cell has become brighter by a step since it last was darkest, -1 the other way, and 0 elsewhere."""
    changes = numpy.zeros(light.shape, numpy.int8)
    low, high = light[0].copy(), light[0].copy()
    way = numpy.zeros(light[0].shape, int)
    for i in range(1, len(light)):
        now = light[i]
        up = (way <= 0) & (now - low >= step) & (low < bright)
        down = (way >= 0) & (high - now >= step) & (now < bright) & ~up
        changes[i][up], changes[i][down] = 1, -1
        way[up], way[down] = 1, -1
        high = numpy.where(up, now, numpy.maximum(high, now))
        low = numpy.where(down, now, numpy.minimum(low, now))
    return changes


def steps_of(light, step, bright):
    """When one light changes by a step, back and forth."""
    return numpy.nonzero(changes_of(light.reshape(-1, 1), step, bright)[:, 0])[0]


def times_of(ups, downs):
    """When a window as a whole changes, back and forth, from its shares that do in each picture."""
    times, last = [], 0
    for i in numpy.nonzero(abs(ups - downs) >= SHARE)[0]:
        way = 1 if ups[i] > downs[i] else -1
        if way != last:
            times.append(i)
            last = way
    return numpy.array(times)


def worst_of(light, step, bright):
    """For each second in which something changes, when it does in the window where it does so most often."""
    changes = changes_of(light, step, bright)
    # What changes within a few pictures does so at once.
    shares = []
    for way in (1, -1):
        now = changes == way
        shares.append(numpy.logical_or.reduce([numpy.roll(now, n, 0) for n in range(NEAR)]))
    worst = {}
    wide, high = WINDOW
    for top in range(0, HEIGHT - high + 1, APART):
        for left in range(0, WIDTH - wide + 1, APART):
            ups, downs = (s[:, top:top + high, left:left + wide].mean((1, 2)) for s in shares)
            whole = light[:, top:top + high, left:left + wide].mean((1, 2))
            for times in (times_of(ups, downs), steps_of(whole, step, bright)):
                for start in times:
                    near = times[(times >= start) & (times < start + RATE)]
                    if len(near) > len(worst.get(start // RATE, [])):
                        worst[start // RATE] = near
    return worst


def main():
    light, red = read_film(sys.argv[1])
    passed = True
    print("changes in the second that starts here, in the worst window. Six are three flashes")
    for name, worst in ("light", worst_of(light, STEP, BRIGHT)), ("red", worst_of(red, RED_STEP, ANY)):
        for second, times in sorted(worst.items()):
            if len(times) > 6:
                passed = False
                when = " ".join("%.2f" % (t / RATE) for t in times)
                print("  %s %2d s: %d, at %s" % (name, second, len(times), when))
            elif len(times) > 3:
                print("  %s %2d s: %d" % (name, second, len(times)))
    print("passed" if passed else "FAILED")
    sys.exit(not passed)


main()
