# vorbis

Reads the music of a game, which comes as Ogg Vorbis files. It gives the next frames when asked, a few at a time.

```text
let track = vorbis.Track.from_bytes(file)?
let piece: Vec<f32> = Vec.filled(track.rate() / 60 * track.channels(), 0.0)

track.repeat(mut piece)          // the next 60th of a second, and from the start again after the end
track.seek(track.rate() * 90)    // a minute and a half in
```

It has `caps: []`, so it can't open a file or reach a speaker. The frames have the rate of the file, and [sound](../sound/README.md) can turn them into another. [play](../play/README.md) does that for the music of a level.

- **`repeat`** fills all that it gets, and never ends. **`read`** stops at the end of the track, and says how many frames there were.
- **`seek`** goes to any frame. What comes then is the same, to the last bit, as if everything before it had played.
- **`frames`** is the exact length, without the silence that an encoder adds to fill its last block.
- **`comment`** finds what the file says about itself, such as its `TITLE`.

The decoder is that of [bloodmpeg](../../vendor/bloodmpeg/NOTICE.md), copied. This package has the rest: the pages of the file, the time, and what repeats.

## How fast it is

On an M4 Pro, with the 38 tracks of Quake, its two mission packs and `mg3`:

| | |
|---|---|
| Opening a track | 4 ms, and up to 9 for the largest files |
| A 60th of a second | 21 µs, and 78 for the slowest, if no other program gets in the way |
| The first piece after `seek` | up to 125 µs |

A 60th of a second is 16,667 µs, so there's nothing to gain from more cores, and all of it runs on one. A track takes as much memory as its file, and some 16 bytes more for each packet, of which there are about 80 a second. The decoder asks for some 90 KB of memory for each packet and gives it back, which is about 2 of the 17 µs that a packet takes. That's too little to change the copy for.

## Files that can't be trusted

A file that can't play gives an `Error` with the reason. A damaged one plays as far as it makes sense:

- Each page has a checksum. If it's wrong, the page is left out, and the rest comes sooner. After 100 such pages the file counts as over.
- What isn't a number, or is more than 16 times as loud as the loudest sound, becomes silence.
- A file made to use up memory gets little. One of 700 bytes, whose header says that it has millions of codes, took 41 MB and 32 ms, and one of 16 MB with nothing but the shortest packets 157 MB. The slowest packet that we could make takes 6 ms. It has 8 channels, and 85 ms of sound.

## Differences

FTEQW and Ironwail decode with `libvorbis`. Against `ffmpeg`, all 38 tracks have the same length, and no sample is off by more than a hundredth of a step of 16-bit sound. But:

- **A track can repeat from its middle.** The comments `LOOPSTART` and `LOOPLENGTH` or `LOOPEND` say where, counted in frames, and so do `LOOP_START`, `LOOP_LENGTH` and `LOOP_END`. DarkPlaces reads them too. FTEQW and Ironwail always repeat all of it. A part of less than 4096 frames doesn't count.
- **A piece cut from a longer file** starts with the first frame that its first page counts. Some frames before it can be decoded too, but the file says that they aren't part of it. `ffmpeg` plays them.
- **Only the first Vorbis stream in a file plays.** Other streams beside it or after it are left out.
- **It takes up to 8 channels.** FTEQW takes no more than two.

| File | |
|---|---|
| [track.blood](track.blood) | A track that plays: its length, any place in it, and the next frames |
| [repeats.blood](repeats.blood) | Which part repeats |
| [comments.blood](comments.blood) | What a file says about itself |
| [error.blood](error.blood) | Why a file can't play |
| [ogg/stream.blood](ogg/stream.blood) | The packets of a file, put together from its pages |
| [ogg/page.blood](ogg/page.blood) | One page after the other |
| [ogg/checksum.blood](ogg/checksum.blood) | The sum that shows damage |
| [testing/](testing) | Makes small streams for the tests |
