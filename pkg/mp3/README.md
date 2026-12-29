# mp3

Reads the music of a game that comes as MP3 files. It gives the next frames when asked, a few at a time.

```text
let track = mp3.Track.from_bytes(file)?
let piece: Vec<f32> = Vec.filled(track.rate() / 60 * track.channels(), 0.0)

track.repeat(mut piece)          // the next 60th of a second, and from the start again after the end
```

It has `caps: []`, so it can't open a file or reach a speaker. It works as [vorbis](../vorbis/README.md) does for Ogg files.

- **`repeat`** fills all that it gets, and never ends. **`read`** stops at the end of the track, and says how many frames there were.
- **`frames`** is the exact length, without the silence that an encoder adds at both ends, so a track that repeats has no gap. Encoders such as LAME write into the file how much that is. Without such a note, the silence stays.

The decoder is a copy of [korotkoff](../../vendor/korotkoff/NOTICE.md)'s. This package has the rest: where the sound is in the file, how long it is, and what repeats.

On an M4 Pro, opening a track takes at most 2 ms, and a 60th of a second 8 µs, so one core is enough. A track takes as much memory as its file, and a little more.

## Damaged files

A file that can't play gives an `Error` with the reason. A damaged one plays as far as it makes sense:

- What isn't a block of sound is left out, such as the tags with the title. After it, two blocks have to follow each other before the sound goes on.
- The first block has to be among the first 64 KB after the tag, and all others need the same rate and as many channels.
- A damaged block is silent, but takes its time.

## Differences

FTEQW leaves MP3s to Windows or to a plugin with `ffmpeg`, and Ironwail to `libmad` or `mpg123`. Here:

- **Sound that is more than 4 times too loud is cut off** there. `ffmpeg` gives larger numbers too.
- **A file in MP3's free format**, whose blocks don't say how long they are, doesn't play.
- **It can't start in the middle.** No game asks for that.
