# midi

Plays music that is written as notes, as in the MIDI files of old games, with the synthesiser of the system. [bqwindow](../../apps/bqwindow/README.md) plays the music of Hexen II with it.

```text
provide { midi.Live } {
    let .Some(song) = midi.System.open(file) else { return }    // no synthesiser, or no MIDI file
    defer midi.System.keep([])
    loop {
        midi.System.play(song, mut piece)
        speaker.System.add(piece)
    }
}
```

A frame is a number for the left and one for the right, from -1 to 1, and `midi.RATE` of them make a second. Nothing here reaches a speaker or reads a clock: the music goes on by as many frames as somebody asks for. So a pause is not asking, the loudness is a multiplication, and the same file asked for in the same pieces is the same numbers each time. A song plays over and over. Two can be open at once, for one that fades and the one after it.

## How it reaches the system

It's all Blood, and what the system hands over stays in one file:

| File | |
|---|---|
| [midi.blood](midi.blood) | The calls, as a service |
| [file.blood](file.blood) | Whether a file holds together, from its first byte to its last note |
| [mac.blood](mac.blood) | The Mac, with Audio Toolbox |

**On a Mac** there is a synthesiser with a bank of the instruments that MIDI files expect. It usually plays on the speakers by itself. Here it's in a graph whose output is whoever asks for the next frames.

**Elsewhere** `is_there` says no. Linux has several synthesisers, but none that's always there, and each needs a bank of instruments that the player has to find.

Files come from anywhere, so the system only gets those that [file.blood](file.blood) has gone through: each track has its length, each event its bytes, and each track its end. A file of more than a megabyte or one of form 2, whose tracks don't belong together, doesn't count. The songs of Hexen II's demo have 8 to 20 kB.

With those, opening takes 2 to 15 ms on an M4 Pro, and 200 seconds of music 0.7 to 1.8 seconds, while the machine was busy with other work. A piece of 17 ms took more than 5 ms in 1 of 200 cases at most, and 65 ms once, when the first notes needed their instruments.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
