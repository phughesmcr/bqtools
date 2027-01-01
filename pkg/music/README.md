# music

Reads the music of a game from Ogg Vorbis, MP3, Opus, FLAC and WAV files. It gives the next frames when asked, a few at a time.

```text
let track = music.Track.from_bytes(move file)?
let piece: Vec<f32> = Vec.filled(track.rate() / 60 * track.channels(), 0.0)

track.repeat(mut piece)          // the next 60th of a second, and from the start again after the end
```

It has `caps: []`, so it can't open a file or reach a speaker. It finds out by itself which format a file has. WAV files can have whole numbers of 8, 16, 24 or 32 bits, or 32-bit floats. The frames have the rate of the file, and [sound](../sound/README.md) can turn them into another.

- **`repeat`** fills all that it gets, and never ends. **`read`** stops at the end of the track, and says how many frames there were.
- **The length is exact**, without the silence that an encoder adds at both ends, so a track that repeats has no gap. For an MP3, encoders such as LAME write into the file how much that is. Without such a note, the silence stays.
- **A track can repeat from its middle.** The comments `LOOPSTART` and `LOOPLENGTH` or `LOOPEND` say where, counted in frames, and so do `LOOP_START`, `LOOP_LENGTH` and `LOOP_END`, as in DarkPlaces. A part of less than 4096 frames doesn't count. An MP3 and a WAV file have no such comments.

Blood's own `flac` decodes FLAC. The other decoders are copies of [korotkoff](../../vendor/korotkoff/NOTICE.md)'s. This package has the rest: where the sound is in a file, how long it is, and what repeats.

Only a block is decoded at a time. On a Ryzen 9 9900X, opening a track of two and a half minutes takes at most 7 ms, and a 60th of a second 7 µs from FLAC, 9 µs from an MP3, 13 µs from Vorbis and 38 µs from Opus. A track takes as much memory as its file, and a little more.

## Damaged files

A file that can't play gives an `Error` with the reason. A damaged one plays as far as it makes sense:

- A damaged block is silent, but takes its time. In Opus, the last sound goes on for a moment instead. What isn't a number becomes silence, and what's more than 4 times as loud as the loudest sound is cut off there.
- In an Ogg file, a page with a wrong checksum is left out. After 100 of those the file counts as over.
- In an MP3, what isn't a block of sound is left out, such as the tags with the title. After it, two blocks have to follow each other before the sound goes on. The first block has to be among the first 64 KB after the tag, and all others need the same rate and as many channels.
- In a FLAC file, a damaged block whose start is damaged too is left out, as nobody knows how long it was. The one after it has to be whole.
- A WAV file that's cut off plays as far as it goes.

Six FLAC files that `ffmpeg` made, with 16, 24 and 32 bits and up to six channels, come out as it decodes them, to the last bit. So do six WAV files from `ffmpeg` and `afconvert`, with 16, 24 and 32 bits, floats and up to six channels.

## Differences

FTEQW and Ironwail decode Vorbis with `libvorbis`, and Opus with `libopus` if they were built with it. For MP3s, FTEQW has Windows or a plugin with `ffmpeg`, and Ironwail `libmad` or `mpg123`. FLAC takes that plugin in FTEQW, and `libFLAC` in Ironwail, which not every build of it has. Here:

- **What repeats is up to the comments.** FTEQW and Ironwail always repeat the whole track.
- **The marks for a loop in a WAV file** don't count for music, as in Ironwail. In FTEQW they do.
- **WAV files have more kinds of numbers** than in Ironwail, which takes 8 and 16 bits.
- **A piece cut from a longer Ogg file** starts with the first frame that its first page counts. `ffmpeg` also plays some frames before it.
- **Only the first Vorbis or Opus stream in a file plays.**
- **It takes up to 8 channels.** FTEQW takes no more than two.
- **An MP3 in the free format**, whose blocks don't say how long they are, doesn't play.
- **FLAC inside an Ogg file** doesn't play.
- **A part of an Opus file that repeats** isn't the same to the last bit each time, as all that came before has a little to do with how it sounds. To come near, half a second is decoded before the place that it goes back to.
- **Opus always has 48,000 frames a second**, whatever the recording had. Its comments count in those frames.
- **It can't start in the middle.** No game asks for that.
