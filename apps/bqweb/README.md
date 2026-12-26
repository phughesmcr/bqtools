# bqweb

Plays Quake and Hexen II in a web page, with nothing to install. It's the same game as [bqwindow](../bqwindow/README.md), as WebAssembly. **[PLAYING.md](../../PLAYING.md)** is the manual for both.

```bash
sh apps/bqweb/page.sh ~/librequake
python3 -m http.server --bind 127.0.0.1 --directory bqweb-page
```

The script makes a folder, `bqweb-page`, with all that the page needs. It takes Blood and `wasm-ld`, which comes with LLVM's `lld`. Then open <http://127.0.0.1:8000>. Any web server that has plain files will do, but a browser doesn't start the page from a file.

## What to play

- **LibreQuake**, if you named its folder for the script, the one with `id1` in it. `lite` from [its releases](https://github.com/lavenderdotpet/LibreQuake/releases) has 50 MB of game and 29 MB of music. A link can go straight to a level: `?level=lq_e0m1`.
- **Your own files.** Drop them on the page, or choose them: the folder that has `id1` or `data1` in it, or a mod, a `.pak` or a `.bsp` alone. A mod or a level without Quake gets LibreQuake for that. The page sends your files nowhere.
- **Levels of Quake II and Half-Life**, [to look around in](../../PLAYING.md#quake-ii-and-half-life). Drop `baseq2` or `valve`, or a `.bsp` alone, Half-Life's with its `.wad` files.

Click to give the game the mouse, and press Escape for the menu. The keys are [bqwindow's](../../PLAYING.md#keys), but for F12, which is the browser's own. A gamepad works too, if the browser knows its buttons.

The game waits when you go to another tab or window. `cl_inactive 1` lets it go on while the page can still be seen.

Saves and settings stay in the browser's storage, for this page alone. They're gone if you clear the site's data.

## LibreQuake's licence

LibreQuake isn't in this repository. Its models, textures, sounds and levels are under the BSD licence with three clauses, and its game code and `pop.lmp` under the GPL, version 2. Both let you pass it on if the notices come along. So the script copies `id1/docs` as well, and doesn't work without it. If you put the folder on a public server, leave those files there, and our `LICENSE` and `COPYRIGHT` too.

## What draws the level

**The graphics card** does, with WebGL 2, in all pixels of the window. In Chrome 159 on an M4 Pro, a picture took the page 0.5 to 1 ms, not counting the card's own work.

**The processor** does with `vid_renderer sw`, without a card, or where the browser lacks `EXT_clip_control`. Blood 0.0.24 makes WebAssembly for one core, which takes about four times as long as the native program on one core. So the view gets as many pixels as the computer can draw in time, and the browser enlarges it. Text, the menu and the status bar stay sharp.

The module has 6.2 MB. With LibreQuake's 50 MB in it, it takes some 130 MB of memory, and it can have 4 GB at most.

## Limits

- **No games with others.** A page can't open the sockets that Quake's servers use. Several players can't share the screen yet either.
- **One core.** The page stands still while a large level loads.
- **English texts**, unless you set `lang`, as nothing tells the page which language the browser has.
- **No phones or tablets**, as there's nothing on the screen to touch.

We tried it in Chrome 159 on a Mac, by scripts: LibreQuake, Quake, a mission pack, the demos of Hexen II and Quake II, and a level for Half-Life. Nobody has tried it in Safari or Firefox, or with a real gamepad.
