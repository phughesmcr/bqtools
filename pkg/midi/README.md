# midi

Plays music that is written as notes, as in the MIDI files of old games, with the system's synthesiser. [bqwindow](../../apps/bqwindow/README.md) plays the music of Hexen II with it. It only works on a Mac.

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

A frame is a number for the left and one for the right, from -1 to 1, and `midi.RATE` of them make a second. Nothing here reaches a speaker or reads a clock: the music goes on by as many frames as the caller asks for. So to pause is not to ask, and the same file asked for in the same pieces gives the same numbers each time. A song plays over and over. Two can be open at once, for one that fades and the one after it.

## How it reaches the system

There's no C, and what the system hands over stays in one file.

**On a Mac** there is a synthesiser with a bank of the instruments that MIDI files expect. It usually plays on the speakers by itself. Here its output goes to the caller.

**Elsewhere** `is_there` says no. Linux has several synthesisers, but none that's always there, and each needs a bank of instruments that the player has to find.

The system only gets files that [file.blood](file.blood) has checked. A file of more than a megabyte is refused, and so is one of form 2, whose tracks don't belong together.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
