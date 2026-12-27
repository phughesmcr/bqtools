# The trailer

One game that never stops, and five changes of its code. [film](film) plays [horde](../examples/horde), saves a line of its code five times while it runs, and films what happens.

1. `film` copies the code of the game into a folder of its own, compiles it, and opens the level, as `bqwindow` does.
2. A few keys go down and up, by [a script](film/script.blood). The player's eyes turn to the nearest machine by themselves.
3. On five beats of the music it saves a line in that folder. The compiler that watches the folder makes a new program, and the game goes on with it where it is. How long the compiler took stands beside the line, as it was in that run.
4. The game has a camera of its own, and draws eight pictures for each one of the film, so that what moves fast is blurred. The film stops the game's clock for six seconds, and nothing else is slowed or sped up.
5. Blood's `audio` package plays [the music](film/score.blood) over the sounds of the game.

The player can't die and has shells enough, which are typed at the console before the film starts, as anybody can. The machines sleep at first, which is a line of the code too. Everything else is the game as you get it. It goes the same way each time, as it takes the same steps.

## Make it

You need `ffmpeg`, which only encodes the result.

The trailer isn't a member of the workspace, so that checking the tools doesn't check it or fetch `audio`. To build it, add `"trailer/*"` to `members` in [workspace.blood](../workspace.blood) for now. Then, from the root of the repository:

```bash
blood pkg lock
blood test trailer/film/film_tests.blood
blood build film.main
mkdir -p trailer/out
sh examples/horde/make.sh trailer/out/horde
./film sound trailer/out/horde trailer/out/sound.wav
./film video trailer/out/horde 1080 | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1920x1080 -r 60 -i - -i trailer/out/sound.wav -vf scale=out_color_matrix=bt709,format=yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -preset slow -crf 17 -c:a aac -b:a 256k -shortest trailer/out/bqtools-trailer.mp4
```

When you're done, take `"trailer/*"` out again and run `blood pkg lock`.

`sound` and `video` also take parts of the film, as pairs of seconds. These make a short one of 15 seconds, which starts again where it ends:

```bash
./film sound trailer/out/horde trailer/out/short.wav 0 3 5 7 9 9.5 13 15 17 19 21 22 27 29 34 36.5
./film video trailer/out/horde 1080 0 3 5 7 9 9.5 13 15 17 19 21 22 27 29 34 36.5 | ffmpeg ...
```

To look at a few moments instead, name a folder, a height and some seconds, which writes a `.ppm` picture for each:

```bash
./film stills trailer/out/horde trailer/out 1080 0 13.4 22 36
```

The picture that a link to the repository shows is from just after the first save:

```bash
./film poster trailer/out/horde trailer/out/social.ppm 2.2 "Quake's whole kitchen sink, written in Blood."
ffmpeg -i trailer/out/social.ppm -vf crop=1280:640,format=yuvj444p -q:v 2 assets/social.jpg
```

GitHub doesn't take it from here. It's uploaded in the repository's settings, under Social preview.

The one for links to [the web page](../docs/playing/browser.md) says something else:

```bash
./film poster trailer/out/horde trailer/out/page.ppm 20.95 "Ten waves of horde, in your browser."
ffmpeg -i trailer/out/page.ppm -vf crop=1280:640,format=yuvj444p -q:v 3 assets/page.jpg
```

## When the game changes

[A test](film/film_tests.blood) fails when one of the five lines is no longer in the game's code as the film shows it. Any other change of the code, the level or the keys changes the fight as well, so look at the stills again, and at where the camera is. Light, textures, skins and sounds don't matter to it.

## The fonts

[JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) is under the [SIL Open Font License](fonts/JetBrainsMono-OFL.txt). The `.txt` files in [fonts](fonts) are outlines: [extract.py](fonts/extract.py) took them from the font, and [logo.py](fonts/logo.py) from the project's logo.
