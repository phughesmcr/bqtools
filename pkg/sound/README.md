# sound

Reads the sounds of a game and mixes what someone in a level hears. [play](../play/README.md) uses it, and [speaker](../speaker/README.md) can play what comes out.

```text
let mixer = sound.Mixer.new()
let shot = mixer.add(sound.Clip.from_wav(file)?)
mixer.play(shot, sound.Source { place: .Some(bsp.vec3(120.0, 40.0, 0.0)), owner: 7, channel: 1 })

let ear = sound.Ear { place: eye, right, owner: 1 }
let piece: Vec<f32> = Vec.filled(1024, 0.0)
mixer.mix(ear, 0.7, mut piece)      // 512 frames, each a left and a right number from -1 to 1
```

It has `caps: []`, so it can't open a file or reach a speaker. What comes out depends only on what goes in, so the tests compare numbers.

- **`play`** starts a clip once and **`repeat`** over and over. A clip whose file marks a loop repeats anyway.
- **`hum`** is for what's all around, such as wind. Each call says how loud it is from now on.
- **A thing plays one sound at a time on a channel**, except on channel 0. That's how a monster's scream ends its growl.
- **A sound stays where it began**, and gets louder and moves from side to side as the listener walks and turns.

A WAV file can have 8 or 16 bits, any rate and any number of channels. Blood's own `audio` package reads WAV files too, but it wants every chunk to line up, which they don't in some old mods, and it doesn't tell where a loop starts.

All sounds are mixed on one thread. A piece of a 60th of a second takes some 5 µs on an M4 Pro, and 20 at most in the levels tried. So there's nothing to gain from more.

## Differences

The loudness, the sides and the loops are those of FTEQW and Quake, but:

- **Nothing clicks.** Loudness glides from one piece to the next, and a sound that gives way to another fades out over a piece. In the engines both jump.
- **Many loud sounds at once get squeezed** and not cut off at the top, which would crackle.
- **The same clip twice at one moment** starts the second time up to a tenth of a second later, as in the engines. But the delay comes from a fixed seed, so a test always hears the same.

| File | |
|---|---|
| [clip.blood](clip.blood) | WAV files |
| [ear.blood](ear.blood) | How loud something is on either side |
| [voice.blood](voice.blood) | One sound that plays |
| [mixer.blood](mixer.blood) | All of them together |
