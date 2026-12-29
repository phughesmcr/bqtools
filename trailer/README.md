# The trailer

A minute of what's here: four games in one engine, mods, live coding, the QuakeC compiler, the map tools, multiplayer, the game in lines of text for an agent, in a browser and on a phone, and mods written in Blood. Our own tools draw every picture, and every number and line of a program comes from a run. [film](film) makes it, and [the script](film/script.blood) says what's to be seen when.

- **The games** are played by [shots](shots), texts of a few lines each. They need your own copies, and nothing of the games is here. Quake II and Half-Life have only levels to walk about in.
- **Live coding** is Quake with the code that `bqcvm` decompiled. The file is saved in the middle of the fight, and the game goes on with the new code, as it does in `bqwindow`. It's one take. The player can't die, and the names of the constants aren't in Quake's program, so [the act](film/horde.blood) puts `IT_SHOTGUN` back.
- **Our own game**, [horde](../examples/horde), changes in the same way at the end. How long the compiler took stands beside the line. Some lines line the machines up in ranks before the act starts. While the last line is typed the clock stands still, and after it the game goes half as fast.
- **The level** is that game's. It's shown as its edges, as clay in an even light, with its textures, with its lamps, with the light that comes back from the walls, and finished.
- **The terminal, the server and the results** are what the programs printed. [record.py](record.py) wrote it down with its times, and [typist.py](typist.py) has what the compiler's language server says after each key. The film adds the windows, and the command where a program was started.
- **The race** has the times of [docs/reference/speed.md](../docs/reference/speed.md), 60 times slower.
- **The browser and the phone** are the web page in a Chrome without a window, which [browser.mjs](browser.mjs) plays.
- **The music** is written here too, for a large orchestra and [a workshop](film/score.blood): [its notes](film/orchestra.blood) are text, and [players.blood](film/players.blood) plays them with [recordings of single notes](#the-instruments). The [hall](film/hall.blood) is computed. It plays with the sounds of the games, and none of their music.

Eight moments make each picture, so that what moves fast is blurred.

## No flashes

Fast flashes can cause seizures. No more than three may come in any second, so a cut that's a quarter of a second long is as bright as the one before it, or a little brighter, and shots don't light up the room where a gun fires fast (`r_dynamic 0`). Measure the finished film when you change a cut, and the small one too, as they can differ. It follows the rule of [WCAG](https://www.w3.org/WAI/WCAG22/Understanding/three-flashes-or-below-threshold.html), but it is no certified test:

```bash
uv run --with numpy trailer/flashes.py OUT.mp4
```

## Make it

You need `ffmpeg`, Python 3, Node.js, `wasm-ld` and a Chrome. The trailer isn't a member of the workspace, so that checking the tools doesn't check it or fetch `audio`. GitHub's tests do check it. To build it, add `"trailer/*"` to `members` in [workspace.blood](../workspace.blood) for now, and run `blood pkg lock`. When you're done, take it out again and lock once more.

Make a folder for the work, outside of the repository or in `trailer/out`, with links to the games in `games`:

| Link | To |
|---|---|
| `quake` | The folder with Quake's `id1` in it, and with `ad` (Arcane Dimensions) and `copper` |
| `rerelease` | Quake's re-release, with `mg1` and `mg3` in it |
| `librequake` | LibreQuake |
| `hexen2`, `quake2`, `halflife` | The demos of Hexen II and Quake II, and Half-Life: Uplink |

Then, from the root of the repository:

```bash
sh trailer/prepare.sh WORK CHROME
sh trailer/make.sh WORK 1080 bqtools-trailer.mp4
```

`prepare.sh` fetches the instruments and runs the programs that the film shows. `make.sh` films five cuts at once, mixes the sound and joins them. It takes a while: try 360 instead of 1080 first. With how many at once and the numbers of a first and a last cut at its end, it films only those again.

To look at a few moments instead, name a folder, a height and some seconds. That writes a `.ppm` picture for each, without the sparks and flashes of what happened just before:

```bash
WORK/film stills WORK OUT 1080 2.5 20 58.4
```

Discord and GitHub take files up to [10 MB](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/attaching-files) for free. This makes one that fits:

```bash
sh trailer/small.sh bqtools-trailer.mp4 bqtools-trailer-small.mp4
```

The picture that stands for it is of the last blow. Name another second for another moment:

```bash
ffmpeg -ss 59.0 -i bqtools-trailer.mp4 -frames:v 1 -q:v 2 bqtools-trailer.jpg
```

## The web page and the pictures for links

[The web page](../docs/playing/browser.md) plays two parts of a fight in Horde behind its first words, without words of its own, under a dark veil. So a small file will do:

```bash
WORK/film page WORK 720 7.5 12 19.5 23.5 | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 60 -i - -r 30 -vf scale=out_color_matrix=bt709,format=yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:v libx264 -preset veryslow -crf 32 -movflags +faststart assets/page.mp4
```

The pictures for links are of two moments of that fight, from places of their own. One is for the repository, and the other for the web page:

```bash
WORK/film posters WORK trailer/out
ffmpeg -i trailer/out/social.ppm -vf crop=1280:640,format=yuvj444p -q:v 2 assets/social.jpg
ffmpeg -i trailer/out/page.ppm -vf crop=1280:640,format=yuvj444p -q:v 3 assets/page.jpg
```

GitHub doesn't take the first from here. It's uploaded in the repository's settings, under Social preview.

## When the game changes

[The tests](film/film_tests.blood) fail when a line that the film changes is no longer in Horde's code, or when the docs have other times for the race. Any other change of the code, the level or a shot changes what happens as well, so look at the stills again, and at where the camera is.

## The instruments

[instruments.txt](instruments.txt) has the address and the SHA-256 of each recording, and who plays it. None of them is in this repository: `prepare.sh` fetches them, about 770 MB. All are under [CC0](https://creativecommons.org/publicdomain/zero/1.0/), so nobody has to be named, but these people made the sound of it:

- [VSCO 2: Community Edition](https://versilian-studios.com/vsco-community/) by Versilian Studios: strings, brass and a harp. Sam Gossner and Simon Dalzell recorded it, and Elan Hickler of Soundemote cut the samples. The files are from [its repository](https://github.com/sgossner/VSCO-2-CE).
- [Versilian Community Sample Library](https://github.com/sgossner/VCSL) by Versilian Studios: timpani, a concert bass drum, gongs, cymbals, bells, chimes, a vibraphone and an anvil.
- [Big Rusty Drums](https://github.com/sfzinstruments/karoryfer.big-rusty-drums) by Karoryfer Samples: the toms, and a snare and a crash far off.
- [Legato vocal tutorial](https://github.com/sfzinstruments/legato_vocal_tutorial) by Karoryfer Samples: the men's voices.

The workshop, its gong and its bell are [the forge's recordings](../examples/forge/recordings/CREDITS.md), which people have put on Freesound under CC0.

## The fonts

[JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) is under the [SIL Open Font License](fonts/JetBrainsMono-OFL.txt). The `.txt` files in [fonts](fonts) are outlines, a letter in each line: [extract.py](fonts/extract.py) took them from the font, and [logo.py](fonts/logo.py) from the project's logo. Each script says at its top how to run it.
