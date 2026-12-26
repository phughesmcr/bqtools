# bqweb

Plays Quake and Hexen II in a web page, with nothing to install. The game is the same library as in [bqwindow](../bqwindow/README.md), [play](../../pkg/play/README.md), as WebAssembly. Around it are one HTML file and one JavaScript module.

```bash
sh apps/bqweb/page.sh ~/librequake
python3 -m http.server --bind 127.0.0.1 --directory bqweb-page
```

The script makes a folder, `bqweb-page`, with all that the page needs. It takes Blood and `wasm-ld`, which comes with LLVM's `lld`. Then open <http://127.0.0.1:8000>. A browser doesn't load modules from a file, so it takes a server, and any that has plain files will do.

## What to play

- **LibreQuake**, if its folder was there for the script. That's the one with `id1` in it, from an archive of [its releases](https://github.com/lavenderdotpet/LibreQuake/releases). The one called `lite` has 50 MB of game and 29 MB of music, and `full` has four times the game. A link can go straight to a level: `?level=lq_e0m1`.
- **Your own files.** Drop them on the page, or choose them: the folder that has `id1` or `data1` in it, with mods beside it, or a mod, a `.pak` or a `.bsp` alone. What lacks Quake itself gets LibreQuake for that. The page reads your files into its memory, and sends them nowhere.

Click to give the game the mouse, and press Esc for the menu. Alt and Enter fill the screen. The keys are [those of bqwindow](../bqwindow/README.md#mouse-and-keys). A gamepad works too, if the browser knows its buttons.

Saves and settings stay in the browser's storage, for this page alone. Every game has its own, and LibreQuake's are apart from those of your own files. They're gone if you clear the site's data.

## LibreQuake's licence

LibreQuake isn't in this repository. Its models, textures, sounds and levels are under the BSD licence with three clauses, and its game code and `pop.lmp` under the GPL, version 2. Both let you pass it on, if the notices come along. So the script copies `id1/docs` as well, and doesn't work without it. The page links to the licences and the credits. Whoever puts such a folder on a public server has to leave them there, and our `LICENSE` and `COPYRIGHT` too.

## How fast it is

Blood 0.0.22 makes WebAssembly for one core, with SIMD. This is how long a picture takes in Node 26 on an M4 Pro, while the player turns, next to the same code as a native program. It's the median of 600 pictures, in two runs, in milliseconds. The computer was busy with other work, so only compare the columns with each other.

| Level and size | WebAssembly | Without SIMD | Native, one core | Native, all 12 |
|---|---|---|---|---|
| `e1m1`, 640 x 400 | 5.6, 6.3 | 6.9, 7.1 | 1.7, 1.7 | 0.9, 0.8 |
| `start`, 640 x 400 | 8.5, 8.3 | 9.1, 9.3 | 2.2, 2.3 | 1.4, 0.8 |
| `e1m1`, 1280 x 720 | 19.4, 21.7 | 22.1, 31.1 | 5.8, 6.6 | 2.8, 2.0 |

So one core of WebAssembly takes three to four times as long as a native one. A frame of the game takes 0.01 ms, and a sixtieth of a second of sound 0.04 ms.

The view therefore has as many pixels as the computer can draw in time, and the browser enlarges it. It starts with 256,000, which is 640 x 400, and looks after every 30 pictures whether that should be more or fewer. Text, the menu and the status bar are sharp at any size. In Chrome, turning in three of LibreQuake's levels, that gave 59 to 60 pictures a second in windows from 1280 x 800 to 3840 x 2160, with 760 to 920 pixels across the view.

The module has 5.3 MB. With LibreQuake's 50 MB in it, it takes some 130 MB of memory, and the most that it can have is 4 GB.

## What it doesn't do

- **Others to play with.** A page can't open the sockets that Quake's servers use. It would take WebSockets or WebRTC, and a server that knows them, so the menu has nothing about other players.
- **More than one core.** Blood has no threads in WebAssembly yet. A long wait, such as for a large level, stops the page.
- **Pictures by `F12`.** The browser has that key, and its own way to take one.
- **A phone or a tablet.** There's nothing on the screen to touch.

We tried it in Chrome 159 on a Mac, without a window: LibreQuake, Quake, a mission pack and Hexen II's demo, with made keys, clicks and drops, and a made gamepad. Nobody has tried it in Safari or Firefox yet, nor with a real gamepad, nor listened to it there.

## The files

| File | |
|---|---|
| [index.html](index.html) | What shows before a game starts |
| [bqweb.js](bqweb.js) | The page: its files, keys, mouse, speakers and storage. Its class `Game` talks to the module, and Node can use that too |
| [web.blood](web.blood) | What the module exports. It asks the page for nothing, and keeps all files in memory |
| [game.blood](game.blood) | The game between two calls |
| [canvas.blood](canvas.blood) | What shows, as sheets that the page lays over each other |
| [sharpness.blood](sharpness.blood) | How many pixels the view gets |
| [keys.blood](keys.blood), [pad.blood](pad.blood) | What a browser says about keys and gamepads, for the game |
| [parcel.blood](parcel.blood) | Where dropped files go |
| [page.sh](page.sh) | Puts the page together |
| [test.mjs](test.mjs) | Plays a level in the module with Node, without Quake's files |
