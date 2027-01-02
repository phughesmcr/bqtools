[All pages](../README.md) / Playing

# Play in a web page

bqweb is the same game as bqplay, as WebAssembly, and it plays in a browser at <https://phughesmcr.github.io/bqtools/>. There's nothing to install. This page says how to use it, and how to put it on a website of your own.

## Make the page

```bash
sh apps/bqweb/page.sh
python3 -m http.server --bind 127.0.0.1 --directory bqweb-page
```

The script makes a folder, `bqweb-page`, with all that the page needs. It takes Blood and `wasm-ld`, which comes with LLVM's `lld`. Then open <http://127.0.0.1:8000>. To have LibreQuake on the page too, name its folder: `sh apps/bqweb/page.sh ~/librequake`.

A browser doesn't start the page from a file, but any web server that has plain files will do, in any folder of a site. The page needs no headers of its own, such as COOP and COEP. A film for behind the page's first words goes beside `index.html`, as `film.mp4`. If your page isn't at <https://phughesmcr.github.io/bqtools/>, change the address of the picture near the top of `index.html`, which links to the page show.

## What to play

- **Horde**, a small game of ours: ten waves of machines in an old foundry. It's always there, as [make.sh](../../examples/horde/make.sh) makes it, and begins at once.
- **LibreQuake**, if you named its folder for the script, the one with `id1` in it. `lite` from [its releases](https://github.com/lavenderdotpet/LibreQuake/releases) has 50 MB of game and 29 MB of music. A link can go straight to a level: `?level=lq_e0m1`.
- **Your own files.** Drop them on the page, or choose them: the folder that has `id1` or `data1` in it, or a mod, a `.pak`, a `.bsp` or a [level in its ZIP](start.md#levels-that-you-download) alone. A mod or a level without Quake gets LibreQuake for that, if it's there. The page sends your files nowhere.
- **[Levels of Quake II and Half-Life](other-games.md#quake-ii-and-half-life)**, which you can explore. Drop `baseq2` or `valve`, or a `.bsp` alone, Half-Life's with its `.wad` files.

Click to give the game the mouse, and press Escape for the menu. A mod [can have another use for that key](controls.md#the-menu). The keys are [bqplay's](controls.md#keys), but for F12, which is the browser's own. A gamepad works too, if the browser knows its buttons.

The game waits when you go to another tab or window. `cl_inactive 1` lets it go on while the page can still be seen.

## On a phone

Hold it sideways. The left thumb is a stick, with its middle where the thumb lands, and the right thumb looks around. There are buttons to fire, to jump, for the next weapon and for the menu. The thumb that fires can aim too: slide it. In a menu, a finger shows a line, and takes it when it goes up.

The right thumb is a mouse to the game, and the view goes exactly as far as it does. **Mouse speed** in the menu, or [`sensitivity`](controls.md#the-mouse), says how far that is. It begins at 1 on a phone or a tablet, where a swipe over the whole width turns you half round. The left thumb and the buttons are [a gamepad](gamepads.md#settings). Typing takes a keyboard.

There, the finer pictures of a game and those of its sky also have half their width and height, as [`gl_picmip`](picture.md#the-window-and-the-view) begins at 1. A phone closes a page that takes too much memory.

The picture has at most two pixels for each of the page's, and gets fewer if the phone can't keep up. In a simulated phone in Chrome, with the processor slowed down six times, Horde had 60 pictures a second. The graphics card was still the Mac's.

## What's kept

Saves and settings stay in the browser's storage, for this page alone. They're gone if you clear the site's data.

## The licences

The engine and Horde are under the GPL, version 2 or later. If you put the folder on a public server, leave our `LICENSE`, `COPYRIGHT`, `NOTICES.txt` and `sounds.txt` there. The last says who recorded what the sounds of Horde are mixed from.

LibreQuake isn't in this repository. Its models, textures, sounds and levels are under the BSD licence with three clauses, and its game code and `pop.lmp` under the GPL, version 2. Both let you pass it on if the notices come along. So the script copies `id1/docs` as well, and doesn't work without it. Leave those files on the server as well.

## What draws the level

**The graphics card** does, with WebGL 2, in all pixels of the window. In Chrome 159 on an M4 Pro, a picture took the page about 1 ms, not counting the card's own work.

**The processor** does with `vid_renderer sw`, without a card, or where the browser lacks `EXT_clip_control`. It has one core for that, and at 1280 by 800 half of Horde's pictures took it more than 5.5 ms on the same Mac. So the view gets as many pixels as the computer can draw in time, and the browser enlarges it. Fire and smoke close by take several times as long as the rest, and [`cl_particles_quake 1`](picture.md#what-it-shows) does without them. Text, the menu and the status bar stay sharp.

## How long it takes to start

On an M4 Pro, Horde begins less than a second after it's loaded in Chrome, and within two in WebKit, which Safari is made with. Safari can also open a site without its compiler for JavaScript and WebAssembly, for safety. Everything takes many times as long then, and Horde begins after some 11 seconds.

## What it weighs

The module has 5.6 MB, which a server that compresses it sends as 2.2 MB. Horde has 13.4 MB, most of it pictures. So there are 15.6 MB to load before the game begins, which takes 12.5 seconds at 10 Mbit/s. The film behind the first words has 1.6 MB more. The page says how far it is. On the page, the reliefs of the guns are half as fine as in the game to download, and the other skins of a model have the relief and the gloss of its first.

With Horde in it, the page takes some 210 MB of memory, and its models and pictures as much again on the graphics card. Only the card keeps the pictures. Up to four threads unpack them while a game starts, or two on a phone, and each takes some 30 MB until it's done. On a phone it's 170 MB, and 75 for the card, which is the same memory there. Without a card the page needs 340 MB. With LibreQuake's 50 MB it's some 130 MB. It can have 4 GB at most.

## Limits

- **No games with others.** A page can't open the sockets that Quake's servers use. Several players can't share the screen yet either.
- **One core** for all but the pictures. The page stands still while a large level loads.
- **Lockdown Mode.** Safari has no WebAssembly then, so the page says so and nothing starts. The settings for the website can leave it out of that mode.
- **Shadows of two lights** at once, and not of four, as each takes a while. `r_dynamic_shadows 4` has as many as in bqplay.
- **No glow around fire and lamps on a phone.** `r_bloom 1` has it there too. We haven't measured how long a phone takes for it.
- **English texts**, unless you set `lang`, as nothing tells the page which language the browser has.

We tried it in Chrome 159 on a Mac, by scripts: Horde, LibreQuake, Quake, a mission pack, the demos of Hexen II and Quake II, and a level for Half-Life. In WebKit 27.2, which Safari is made with, Horde began and showed its level, and in Safari of a simulated iPhone 17 it played by made-up fingers. A person played it with the mouse and with a PlayStation 5 controller, on Windows 11 and on a Mac, there in an app that shows pages with Chromium. Nobody has tried it in Firefox or on a real phone.
