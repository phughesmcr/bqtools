[All pages](../README.md) / Modding

# Say in words what a mod sounds like

Some players can't hear your mod, or play without sound. With [captions](../playing/sound.md#captions) they read what sounds near them, and from where. bqplay and the page in a browser know the sounds of Quake and its mission packs. A text file has the words for yours.

Put a file `captions.txt` into your mod's folder, beside its `progs.dat` or in its `pak0.pak`:

```text
// The gaunt, our flying monster.
gaunt/sight*.wav     Gaunt sees you
gaunt/flap.wav       Wings
gaunt/*              Gaunt

// Nobody needs to read of these.
steps/*

// Quake's own sound, which means something else here.
misc/secret.wav      A vault opens
```

- **Each line has a sound and its words.** The sound is the name that your code gives to `sound`, so a file in the folder `sound`. Spaces or tabs come after it.
- **`*` stands for anything** within one folder: `steps/*` has all sounds in `steps`, and none in `steps/metal`.
- **The first line that fits counts**, so put `gaunt/*` below the other lines of the gaunt.
- **No words, no caption.** Use that for sounds that come all the time, or tell nobody anything.
- **In the words, `*` is the sound's folder** with a capital. `*/hurt.wav  * in pain` says "Gaunt in pain" for `gaunt/hurt.wav`.
- Lines that begin with `//` are for you.

Your lines come before ours, and ours count for the sounds that you don't name. Keep the words short: a line of 30 letters fits on a small window too. Letters that Quake's font lacks, such as é, show as well.

The file is read at the first sound of a level. To see a change, save it and start the level again with `restart`. `cl_captions 1` in the console turns the captions on.

Captions leave out what the player's own body and weapons do, sounds that loop, and what's too far away to notice.
