# Echo

A small game that isn't Quake, and needs none of Quake's files. Four bells play a tune, and you play it after them with the keys 1 to 4. Each time it gets one note longer.

It shows what a game of its own can have in our engine: [a font](../../pkg/qcclient/README.md#what-works), [MP3 files as sounds](../../docs/playing/sound.md#sounds-of-a-mod), and [a menu on Escape](../../docs/playing/controls.md#the-menu). To make it and play it, from the repository's root:

```bash
sh examples/echo/make.sh
```

```bash
blood run bqplay.main -- echo/maps/start.bsp
```

| File | What's in it |
|---|---|
| [client.qc](client.qc) | The whole game, on the player's side. Start here |
| [server.qc](server.qc) | The program for the server. Engines look for id's own variables in it, so it lists those, and does next to nothing |
| [room.map](room.map) | An empty room, as an engine wants a level too |
| [font.blood](font.blood) | Makes the font, a TrueType file, from a list of strokes |
| [bells.blood](bells.blood) | Makes the bells. An MP3 file says how loud each pitch is, so it takes no encoder to write a few that fade |
| [make.sh](make.sh) | Makes a folder with all of it |

`client.qc` asks for [`cpriority`](../../docs/reference/bqcc.md), so that `a && b ? x : y` means what it does in C.

[A test](../../pkg/play/session/echo_tests.blood) plays it by ear: it hears which bells ring, presses their keys, and opens both menus. We've tried it only in our own engine.
