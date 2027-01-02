# sound

Reads the sounds of a game and mixes what someone in a level hears. [play](../play/README.md) uses it, and [speaker](../speaker/README.md) can play what comes out.

```text
let mixer = sound.Mixer.new()
let shot = mixer.add(sound.Clip.from_wav(file)?)
mixer.play(shot, sound.Source { place: .Some(vec.vec3(120.0, 40.0, 0.0)), owner: 7, channel: 1 })

let ear = sound.Ear { place: eye, right, owner: 1 }
let piece: Vec<f32> = Vec.filled(1024, 0.0)
mixer.mix([ear], 0.7, mut piece)      // 512 frames, each a left and a right number from -1 to 1
```

`mix` adds the sounds to what's in the piece already, which is how music gets in. A `Converter` puts it there first, from a recording with any rate from 1 to 192000 frames a second, and up to 8 channels:

```text
let converter = sound.Converter.new(44100, 2)?
let recording: Vec<f32> = Vec.filled(converter.missing(512) * 2, 0.0)
track.repeat(mut recording)                         // whatever has the next frames
converter.add_to(recording, 0.3, mut piece)
```

It has `caps: []`, so it can't open a file or reach a speaker. What comes out depends only on what goes in.

- **`play`** starts a clip once and **`repeat`** over and over. A clip whose file marks a loop repeats anyway.
- **`change`** has what a thing plays go on in another way, louder, faster or from another moment on, and **`silence`** stops it.
- **Loudness takes 256 frames to change**, some 5 ms, whatever the size of the pieces. That goes for a sound that stops too, which is gone once it's silent.
- **`Source.skips` counts seconds as they pass while the sound plays**, for `play` and for `change`: at a speed of 2, it's twice as much of the clip. Below 0 the sound goes back by as much, and waits for what would be before its start.
- **If several people listen**, a sound is as loud as for the one who hears it loudest, both sides together. That's found out before either side is cut off at 1, so a sound beside one of them counts for more than the same one further off and in the middle.
- **`play_ambient`** is for what's all around, such as wind. Each call says how loud it is from now on.
- **A thing plays one sound at a time on a channel**, except on channel 0. That's how a monster's scream ends its growl.
- **A `Source` says how it plays** too: how fast, whether it's as loud on both sides, and whether it leaves a busy channel alone. One that `follows` goes where `Mixer.follow` says that its owner is. Any other stays where it began.
- **Between two samples** there's a straight line. `mix(.., .Last)` has the last one again instead, which is rougher, as in Quake.
- **Water muffles**, as much as `Ear.muffled` says, and takes a quarter of a second to get there. Music and what's `is_dry` stay as they are.
- **A clip can play before all of it is there.** `Clip.to_come` makes one without samples, unless its rate or its number of channels is 0, `Mixer.lacks` says how many it needs for the next piece, and `Mixer.append` adds them.
- **Music has no place.** A recording with one channel is on both sides. With more than two, those in the middle and at the back go to the sides that they are nearest to.

A WAV file can have 8 or 16 bits, any rate and any number of channels. Two are the left and the right, for a sound that has no place or comes from the listener. It's read here because Blood's `audio` refuses the files of some old mods, and doesn't tell where a loop starts.

## How fast it is

All sounds are mixed on one thread. A 60th of a second takes 3 to 7 µs on an M4 Pro in Quake's levels and Horde's, and 27 in Arcane Dimensions' `ad_sepulcher`. Water takes some 2 µs more, and music 11.

## Differences

The loudness, the sides and the loops are those of FTEQW and Quake, but:

- **Nothing clicks.** Loudness glides, and a sound that gives way to another fades out. In the engines both jump.
- **Music keeps its high notes.** The `Converter` weighs 64 frames for each new one. FTEQW repeats a frame here and there, unless a setting has it draw straight lines.
- **A sound with two channels has both on each side** if it comes from a place in the level. FTEQW gives each side its own channel there too, so what's to the left loses the right one.
- **A sound with a pitch keeps it** as it moves. FTEQW's `s_doppler`, which is off by default, changes it.
- **A sound that starts late** is silent until then. FTEQW has the same numbers for it, but its own mixer compares them without their sign, and takes what's below 0 for the end of the sound.
- **Several people at one screen** hear a sound as the one who hears it loudest. FTEQW takes the one who is nearest.
- **Many loud sounds at once get squeezed** and not cut off at the top, which would crackle.
- **The same clip twice at one moment** is the second time up to a tenth of a second behind, as in the engines. Here the delay comes from a fixed seed, so a test always hears the same.
