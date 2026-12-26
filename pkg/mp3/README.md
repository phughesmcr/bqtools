# mp3

Reads the music of a game that comes as MP3 files. It gives the next frames when asked, a few at a time.

```text
let track = mp3.Track.from_bytes(file)?
let piece: Vec<f32> = Vec.filled(track.rate() / 60 * track.channels(), 0.0)

track.repeat(mut piece)          // the next 60th of a second, and from the start again after the end
```

It has `caps: []`, so it can't open a file or reach a speaker. It works as [vorbis](../vorbis/README.md) does for Ogg files, and [play](../play/README.md) takes both for the music of a level.

- **`repeat`** fills all that it gets, and never ends. **`read`** stops at the end of the track, and says how many frames there were.
- **`frames`** is the exact length, without the silence that an encoder adds at both ends. So a track that repeats has no gap. Encoders such as LAME write into the file how much that is. Without such a note, the silence stays.

The decoder is that of [bloodmpeg](../../vendor/mp3dec/NOTICE.md), copied. This package has the rest: where the sound is in the file, how long it is, and what repeats.

## How fast it is

On an M4 Pro, with the 38 tracks of Quake, its two mission packs and `mg3`, made into MP3s of 192 kbit/s or LAME's quality 2:

| | |
|---|---|
| Opening a track | 0.2 to 1.8 ms |
| A 60th of a second | 8 µs |
| Going back to the start | 0.2 ms |

A 60th of a second is 16,667 µs, so all of it runs on one core. A track takes as much memory as its file, and 16 bytes more for each block, of which there are about 40 a second.

## Files that can't be trusted

A file that can't play gives an `Error` with the reason. A damaged one plays as far as it makes sense:

- What isn't a block of sound is left out, such as the tags with the title. After it, two blocks have to follow each other before the sound goes on.
- The first block has to be among the first 64 KB after the tag. A longer search could find a few bytes in any large file that look like one.
- All blocks have to be like the first, with the same rate and as many channels. Others are left out.
- A damaged block is silent, but takes its time.
- A file of 16 MB with nothing but the shortest blocks opened in 7 ms.

## Differences

Against `ffmpeg`, all 38 tracks have the same length, and so have files from LAME with 11025 to 48000 frames a second, one channel or two, and with or without a note. No sample is off by more than 0.6 of a step of 16-bit sound, as the decoder rounds to whole steps. FTEQW leaves MP3s to Windows or to a plugin with `ffmpeg`, and Ironwail to `libmad` or `mpg123`. But:

- **Sound that is too loud is cut off** at the loudest number. `ffmpeg` gives numbers past it. In those tracks that was one sample.
- **A file of blocks that don't say how long they are** doesn't play. MP3 calls that the free format. `ffmpeg` doesn't play it either.
- **It can't start in the middle.** No game asks for that.

| File | |
|---|---|
| [track.blood](track.blood) | A track that plays: its length, and the next frames |
| [blocks.blood](blocks.blood) | Where the sound is in a file |
| [note.blood](note.blood) | What the first block says about the others |
| [error.blood](error.blood) | Why a file can't play |
| [testing/](testing) | Makes small files for the tests |
