# The trailer

One game that never stops, and five changes of its code. [film](film) plays [horde](../examples/horde), saves a line of its code five times while it runs, and films what happens.

1. `film` copies the code of the game into a folder of its own, compiles it, and opens the level, as `bqwindow` does.
2. A few keys go down and up, by [a script](film/script.blood). The player's eyes turn to the nearest machine by themselves.
3. On five beats of the music it saves a line in that folder. The compiler that watches the folder makes a new program, and the game goes on with it where it is. How long the compiler took stands beside the line, as it was in that run.
4. The game has a camera of its own, and draws eight pictures for each one of the film, so that what moves fast is blurred. The film stops the game's clock for six seconds, and nothing else is slowed or sped up.
5. Blood's `audio` package plays [the music](film/score.blood) over the sounds of the game.

The player can't die and has shells enough: that's typed at the console before the film starts, as anybody can do. The machines sleep at first, which is a line of the code too. Everything else is the game as you get it. It goes the same way each time, as it takes the same steps.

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

GitHub takes films up to [10 MB](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/attaching-files) for a repository on its free plan. This makes the long one fit:

```bash
cd trailer/out
for pass in 1 2; do ffmpeg -y -i bqtools-trailer.mp4 -vf scale=1280:720:flags=lanczos -c:v libx264 -preset slower -b:v 1720k -pass $pass -c:a aac -b:a 128k bqtools-trailer-small.mp4; done
cd ../..
```

[The web page](../docs/playing/browser.md) plays two parts without words or sound behind its own first words, under a dark veil. So a small file will do:

```bash
./film video trailer/out/horde 720 7.5 12 19.5 23.5 | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 60 -i - -r 30 -vf scale=out_color_matrix=bt709,format=yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -preset veryslow -crf 32 -movflags +faststart assets/page.mp4
```

To look at a few moments instead, name a folder, a height and some seconds, from the first to the last. That writes a `.ppm` picture for each:

```bash
./film stills trailer/out/horde trailer/out 1080 0 13.4 22 36
```

The pictures for links are of two moments of the film, from places of their own. One is for the repository, and the other for the web page:

```bash
./film posters trailer/out/horde trailer/out
ffmpeg -i trailer/out/social.ppm -vf crop=1280:640,format=yuvj444p -q:v 2 assets/social.jpg
ffmpeg -i trailer/out/page.ppm -vf crop=1280:640,format=yuvj444p -q:v 3 assets/page.jpg
```

GitHub doesn't take the first from here. It's uploaded in the repository's settings, under Social preview.

## When the game changes

[A test](film/film_tests.blood) fails when one of the five lines is no longer in the game's code as the film shows it. Any other change of the code, the level or the keys changes the fight as well, so look at the stills again, and at where the camera is. Light, textures, skins and sounds don't matter to it.

## The fonts

[JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) is under the [SIL Open Font License](fonts/JetBrainsMono-OFL.txt). The `.txt` files in [fonts](fonts) are outlines, a letter in each line: [extract.py](fonts/extract.py) took them from the font, and [logo.py](fonts/logo.py) from the project's logo. Each script says at its top how to run it.
