# The trailer

A minute about bqtools, which is itself a Quake mod. [show](show) is the mod, in Blood. Every lamp, every line of text and the camera are entities, and their `think` functions run the show.

[film](film) films it:

1. `b2qc` turns the mod into QuakeC, and `bqcc` compiles that to `progs.dat`.
2. `qcserver` runs it on `qcvm`, 60 frames a second, on a level with nothing in it. `film` keeps what every entity was like on every frame.
3. It carves a wall with the text of those entities, and draws each frame in the light of the lamps that are on.
4. Blood's `audio` package plays the score, and a sound for each `sound()` that the mod called.

The two halls of lamps are [the lamps example](../examples/lamps), in QuakeC and in Blood, each in a VM of its own.

## Make it

You need `ffmpeg`, which only encodes the result.

The trailer isn't a member of the workspace, so that checking the tools doesn't check it or fetch `audio`. To build it, add `"trailer/*"` to `members` in [workspace.blood](../workspace.blood) for now. Then, from the root of the repository:

```bash
blood pkg lock
blood build film.main
mkdir -p trailer/out
./film sound trailer/out/sound.wav
./film video 1080 0 60 | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 60 -i - -i trailer/out/sound.wav -vf scale=out_color_matrix=bt709,format=yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -preset slow -crf 17 -c:a aac -b:a 256k -shortest trailer/out/bqtools-trailer.mp4
```

That takes about five minutes on an M4 Pro. When you're done, take `"trailer/*"` out again and run `blood pkg lock`.

To look at a few moments instead, name a folder, a height and some seconds, which writes a `.ppm` picture for each:

```bash
./film stills trailer/out 1080 0 13.4 49 55
```

The picture that a link to the repository shows is on the same wall:

```bash
./film poster trailer/out/social.ppm
ffmpeg -i trailer/out/social.ppm -vf scale=1280:640:flags=lanczos,format=yuvj444p -q:v 2 assets/social.jpg
```

GitHub doesn't take it from here. It's uploaded in the repository's settings, under Social preview.

The one for links to [the web page](../docs/playing/browser.md) says something else:

```bash
./film poster trailer/out/page.ppm "TEN WAVES OF HORDE" "IN YOUR BROWSER"
ffmpeg -i trailer/out/page.ppm -vf scale=1280:640:flags=lanczos,format=yuvj444p -q:v 3 assets/page.jpg
```

`./film info` says what the mod did, and how wide each line of text is.

## Where its numbers come from

[How fast it is](../docs/reference/speed.md) has them, and [a test](film/film_tests.blood) fails when they change there and not here. The 38 levels at the start take as long as they really do, though their lamps are spread evenly over that time. The race between compilers is 50 times slower than the real one, and says so.

## The fonts

[Cinzel](https://github.com/NDISCOVER/Cinzel) and [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) are under the SIL Open Font License, and [Departure Mono](https://github.com/rektdeckard/departure-mono) under the [MIT licence](fonts/DepartureMono-LICENSE). The `.txt` files in [fonts](fonts) are outlines from them, which [extract.py](fonts/extract.py) took. `logo.txt` is the project's logo, by [logo.py](fonts/logo.py).
