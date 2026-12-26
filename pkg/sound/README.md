# sound

Reads the sounds of a game and mixes what someone in a level hears. [play](../play/README.md) uses it, and [speaker](../speaker/README.md) can play what comes out.

```text
let mixer = sound.Mixer.new()
let shot = mixer.add(sound.Clip.from_wav(file)?)
mixer.play(shot, sound.Source { place: .Some(bsp.vec3(120.0, 40.0, 0.0)), owner: 7, channel: 1 })

let ear = sound.Ear { place: eye, right, owner: 1 }
let piece: Vec<f32> = Vec.filled(1024, 0.0)
mixer.mix([ear], 0.7, mut piece)      // 512 frames, each a left and a right number from -1 to 1
```

`mix` adds the sounds to what's in the piece already, which is how music gets in. A `Converter` puts it there first, from a recording that has any rate from 1 to 192000 frames a second, and up to 8 channels:

```text
let converter = sound.Converter.new(44100, 2)?
let recording: Vec<f32> = Vec.filled(converter.missing(512) * 2, 0.0)
track.repeat(mut recording)                         // whatever has the next frames
converter.add_to(recording, 0.3, mut piece)
```

It has `caps: []`, so it can't open a file or reach a speaker. What comes out depends only on what goes in, so the tests compare numbers.

- **`play`** starts a clip once and **`repeat`** over and over. A clip whose file marks a loop repeats anyway.
- **`change`** has what a thing plays go on in another way, louder, faster or from another moment on, and **`silence`** stops it.
- **`hum`** is for what's all around, such as wind. Each call says how loud it is from now on.
- **A thing plays one sound at a time on a channel**, except on channel 0. That's how a monster's scream ends its growl.
- **A source says how it plays** too: how fast, whether it starts late or leaves out its start, whether it's as loud on both sides, and whether it leaves a busy channel alone. One that `follows` goes where `Mixer.follow` says that its owner is.
- **Water muffles**, as much as `Ear.muffled` says. At 1 a note of 600 Hz loses 3 decibels, and one of 6000 Hz 20. It takes a quarter of a second to get there. Music and what's `is_dry` stay as they are.
- **Music has no place**, so it doesn't go by the ear. A recording with one channel is on both sides, and of one with more than two, those in the middle and at the back go to the sides that they are nearest to.
- **Any other sound stays where it began**, and gets louder and moves from side to side as the listener walks and turns.

A WAV file can have 8 or 16 bits, any rate and any number of channels. Blood's own `audio` package reads WAV files too, but it wants every chunk to line up, which they don't in some old mods, and it doesn't tell where a loop starts.

## Music at another rate

Most music has 44100 frames a second, and what comes out has 48000. A sound of the game goes from one to the other in straight lines, as in the engines. For music that isn't good enough: at 15 kHz a note loses 3.4 decibels, and brings others along that are only 14.5 below it. So a `Converter` makes each frame from 64 others, weighted by a sinc under a Kaiser window:

| A note from 44100 frames a second | How loud it stays | Whatever else comes along |
|---|---|---|
| 1 kHz | 0.000 dB | 117 dB below |
| 15 kHz | 0.000 dB | 104 dB below |
| 20 kHz | 0.000 dB | 92 dB below |
| 21 kHz | 0.45 dB less | |

Against `ffmpeg`, the first half minute of `e1m1`'s track comes out at the same time and as loud, and the difference is 110 dB below the music.

Blood's own `audio` package has such a converter for one channel. But it needs the right to open files, which this package doesn't have.

## How fast it is

All sounds are mixed on one thread. A piece of a 60th of a second takes some 5 µs on an M4 Pro, and 20 at most in the levels tried. Water takes some 2 µs more. Music takes 11 µs more to convert, and 36 from 192000 frames a second. So there's nothing to gain from more. A new `Converter` takes a millisecond for its table, and 4 at most.

## Differences

The loudness, the sides and the loops are those of FTEQW and Quake, but:

- **Nothing clicks.** Loudness glides from one piece to the next, and a sound that gives way to another fades out over a piece. In the engines both jump.
- **Music keeps its high notes.** FTEQW repeats a frame here and there to get to another rate, unless a setting has it draw straight lines.
- **A sound with a pitch keeps it.** In FTEQW, `s_doppler` puts its own in place of the one that a program asked for. It's off at first there, and other engines don't have it, so here nothing changes its pitch as it moves.
- **Many loud sounds at once get squeezed** and not cut off at the top, which would crackle.
- **The same clip twice at one moment** starts the second time up to a tenth of a second later, as in the engines. But the delay comes from a fixed seed, so a test always hears the same.

| File | |
|---|---|
| [clip.blood](clip.blood) | WAV files |
| [ear.blood](ear.blood) | How loud something is on either side |
| [voice.blood](voice.blood) | One sound that plays |
| [water.blood](water.blood) | What water takes away |
| [mixer.blood](mixer.blood) | All of them together |
| [converter.blood](converter.blood) | Music at any rate, for the speakers |
| [kernel.blood](kernel.blood) | How much each frame of the recording counts for one that comes out |
