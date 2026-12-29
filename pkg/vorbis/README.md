# vorbis

Reads the music of a game that comes as Ogg Vorbis files. It gives the next frames when asked, a few at a time.

```text
let track = vorbis.Track.from_bytes(file)?
let piece: Vec<f32> = Vec.filled(track.rate() / 60 * track.channels(), 0.0)

track.repeat(mut piece)          // the next 60th of a second, and from the start again after the end
track.seek(track.rate() * 90)    // a minute and a half in
```

It has `caps: []`, so it can't open a file or reach a speaker. The frames have the rate of the file, and [sound](../sound/README.md) can turn them into another.

- **`repeat`** fills all that it gets, and never ends. **`read`** stops at the end of the track, and says how many frames there were.
- **`seek`** goes to any frame. What comes then is the same, to the last bit, as if everything before it had played.
- **`frames`** is the exact length, without the silence that an encoder adds to fill its last block.
- **`comment`** finds what the file says about itself, such as its `TITLE`.

The decoder is a copy of [korotkoff](../../vendor/korotkoff/NOTICE.md)'s. This package has the rest: the pages of the file, the time, and what repeats.

On an M4 Pro, opening a track of 7 MB takes 3.4 ms, and a 60th of a second 21 µs, so one core is enough. A track takes as much memory as its file, and a little more.

## Damaged files

A file that can't play gives an `Error` with the reason. A damaged one plays as far as it makes sense: a page with a wrong checksum is left out, and after 100 of those the file counts as over. What isn't a number becomes silence, and what's more than 4 times as loud as the loudest sound is cut off there.

## Differences

From FTEQW and Ironwail, which decode with `libvorbis`:

- **A track can repeat from its middle.** The comments `LOOPSTART` and `LOOPLENGTH` or `LOOPEND` say where, counted in frames, and so do `LOOP_START`, `LOOP_LENGTH` and `LOOP_END`, as in DarkPlaces. FTEQW and Ironwail always repeat all of it. A part of less than 4096 frames doesn't count.
- **A piece cut from a longer file** starts with the first frame that its first page counts. `ffmpeg` also plays some frames before it.
- **Only the first Vorbis stream in a file plays.**
- **It takes up to 8 channels.** FTEQW takes no more than two.
