# bqweb

Plays Quake and Hexen II in a web page, with nothing to install. The game is the same library as in [bqwindow](../bqwindow/README.md), [play](../../pkg/play/README.md), as WebAssembly. Around it are one HTML file and two JavaScript modules.

```bash
sh apps/bqweb/page.sh ~/librequake
python3 -m http.server --bind 127.0.0.1 --directory bqweb-page
```

The script makes a folder, `bqweb-page`, with all that the page needs. It takes Blood and `wasm-ld`, which comes with LLVM's `lld`. Then open <http://127.0.0.1:8000>. A browser doesn't load modules from a file, so it takes a server, and any that has plain files will do.

## What to play

- **LibreQuake**, if its folder was there for the script. That's the one with `id1` in it, from an archive of [its releases](https://github.com/lavenderdotpet/LibreQuake/releases). The one called `lite` has 50 MB of game and 29 MB of music, and `full` has four times the game. A link can go straight to a level: `?level=lq_e0m1`.
- **Your own files.** Drop them on the page, or choose them: the folder that has `id1` or `data1` in it, with mods beside it, or a mod, a `.pak` or a `.bsp` alone. What lacks Quake itself gets LibreQuake for that. The page reads your files into its memory, and sends them nowhere.
- **Levels of Quake II and Half-Life**, [to look around in](../bqwindow/README.md#quake-ii-and-half-life). Drop `baseq2` or `valve`, or a `.bsp` alone, which says itself which game it's for. Half-Life's can have its `.wad` files along. Without its textures a level is chequered.

Click to give the game the mouse, and press Esc for the menu. Alt and Enter fill the screen. The keys are [those of bqwindow](../bqwindow/README.md#mouse-and-keys). A gamepad works too, if the browser knows its buttons. A mod's own menu, [its `menu.dat`](../bqwindow/README.md), opens before the one here.

When you go to another tab or window, the game waits, and a click or a key goes on with it. With `cl_inactive 1` it doesn't wait while the page can still be seen, but a browser stops a page in a hidden tab in any case. While the console is open, copying takes the line that you began, or else all of its text.

Saves and settings stay in the browser's storage, for this page alone. Every game has its own, and LibreQuake's are apart from those of your own files. They're gone if you clear the site's data.

## LibreQuake's licence

LibreQuake isn't in this repository. Its models, textures, sounds and levels are under the BSD licence with three clauses, and its game code and `pop.lmp` under the GPL, version 2. Both let you pass it on, if the notices come along. So the script copies `id1/docs` as well, and doesn't work without it. The page links to the licences and the credits. Whoever puts such a folder on a public server has to leave them there, and our `LICENSE` and `COPYRIGHT` too.

## How fast it is

Blood 0.0.23 makes WebAssembly for one core, with SIMD. This is how long a picture takes in Node 26 on an M4 Pro, while the player turns, next to the same code as a native program. It's the median of 30 times 20 pictures, in the best of three runs, in milliseconds. The computer was busy with other work, so only compare the columns with each other.

| Level and size | WebAssembly | Without SIMD | Native, one core | Native, all 12 |
|---|---|---|---|---|
| `e1m1`, 640 x 400 | 6.0 | 6.7 | 1.6 | 0.5 |
| `start`, 640 x 400 | 8.3 | 7.7 | 1.9 | 0.6 |
| `e1m1`, 1280 x 720 | 18.9 | 22.8 | 5.5 | 1.3 |

So one core of WebAssembly takes about four times as long as a native one. The game itself runs 72 frames a second, and one takes 0.02 ms in `start`, 0.07 in `e1m1` and 0.17 in `e4m7`, before any monster has seen the player. A sixtieth of a second of sound takes 0.04 ms.

**With a graphics card** the browser draws the view, with WebGL 2, and the module only says what is in it. Then the view has all pixels of the window. In Chrome 159 on that computer, turning in `lq_e1m1` and `lq_e4m7`, a picture took the page 0.5 to 1 ms, and there were 60 a second in windows from 1280 x 800 to 3840 x 2160. The page can't see how long the card itself takes. We compared the two in six levels, in a view of 640 x 352. Of its 225,280 pixels, fewer than 180 differ by more than 8 of 255. In five of the levels some 80 to 250 differ at all, and in `lq_e0m2` 7,900, nearly all of them by 1 or 2 in its foggy sky. The options have who draws, smooth edges and clear floors, as [in bqwindow](../bqwindow/README.md#the-view).

The module draws where there's no card, where the browser doesn't know `EXT_clip_control`, if the card gives up, and with `vid_renderer sw`. The browser's own way to do without a card doesn't count as one.

The view that the module draws has as many pixels as the computer can draw in time, and the browser enlarges it. It starts with 256,000, which is 640 x 400, and looks after every 30 pictures whether that should be more or fewer. Text, the menu and the status bar are sharp at any size, and in the game's own letters. What those lack, such as accents, comes from the browser. In Chrome, turning in three of LibreQuake's levels, that gave 59 to 60 pictures a second in windows from 1280 x 800 to 3840 x 2160, with 760 to 920 pixels across the view. In a recording that we made for `start`, at one and at two pixels to a point, the status bar in Chrome was the same as bqwindow's in every pixel, and the list of players and a story looked the same.

The module has 6.2 MB. With LibreQuake's 50 MB in it, it takes some 130 MB of memory, and the most that it can have is 4 GB.

## What it doesn't do

- **Others to play with.** A page can't open the sockets that Quake's servers use. It would take WebSockets or WebRTC, and a server that knows them, so the menu has nothing about other players. Nor can several share one screen yet, as in [bqwindow](../bqwindow/README.md).
- **Your language.** At first the texts are in English, as nothing tells the page which one the browser has.
- **More than one core.** Blood has no threads in WebAssembly yet. A long wait, such as for a large level, stops the page.
- **Pictures by `F12`.** The browser has that key, and its own way to take one.
- **A phone or a tablet.** There's nothing on the screen to touch.

We tried it in Chrome 159 on a Mac, without a window: LibreQuake, Quake, a mission pack, the demos of Hexen II and Quake II, and a level for Half-Life that we made, with made keys, clicks and drops, and a made gamepad. The menus of FTEQW's base game and of Nuclide open too, the second from only a part of its files. Nobody has tried it in Safari or Firefox yet, nor with a real gamepad, nor listened to it there.

## The files

| File | |
|---|---|
| [index.html](index.html) | What shows before a game starts |
| [bqweb.js](bqweb.js) | The page: its files, keys, mouse, speakers and storage. Its class `Game` talks to the module, and Node can use that too |
| [card.js](card.js) | The view by the graphics card: takes the steps of [reel](../../pkg/reel/README.md) |
| [web.blood](web.blood) | What the module exports. It asks the page for nothing, and keeps all files in memory |
| [game.blood](game.blood) | The game between two calls |
| [canvas.blood](canvas.blood) | What shows, as sheets that the page lays over each other |
| [easel.blood](easel.blood) | What the graphics card gets for the view |
| [crosshair.blood](crosshair.blood) | The mark in the middle of the view |
| [sharpness.blood](sharpness.blood) | How many pixels the view gets without a card |
| [keys.blood](keys.blood) | What a browser says about keys, for the game. [grip](../../pkg/grip/README.md) knows what a gamepad does |
| [parcel.blood](parcel.blood) | Where dropped files go |
| [page.sh](page.sh) | Puts the page together |
| [test.mjs](test.mjs) | Plays a level in the module with Node, without Quake's files |
