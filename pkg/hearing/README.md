# hearing

What a player hears in a game. It takes in what happens there, reads the files of its sounds and its music, and makes a piece at a time of what plays now. [sound](../sound/README.md) mixes that, and an app sends it to the speakers.

```text
let ears = hearing.Ears.new()
ears.enter(game)                    // the level that an `engine.Game` is on, and its music
ears.hear(events, player)           // what happened in a frame around that player

ears.begin_noises(game)             // reads what isn't here yet
ears.follow { owner => place_of(owner) }
ears.fill(game, hearing.Volumes.read(mut game.server), listeners, mut to)
for why in ears.take_failures() { .. }  // such as "There's no sound/misc/none.wav to play"
```

- **Nothing here can stop a game.** A file that's missing or damaged is silent, and `take_failures` says why, once.
- **Water, wind and the other sounds of a place** get louder and quieter bit by bit, as in Quake.
- **Music** is a file with the number of the CD's track, such as `music/track02.ogg`, or with a name. One fades out before the next one starts.
- **Hexen II** has its music in notes. An app that can play those provides a `Synthesiser`, and any other one `NoSynthesiser`. A recording comes first, unless `bgmtype` is `midi`, and `music.has_choice()` says whether there are both.
- **Several players at one screen** are several listeners. What they all hear sounds once.
- **A player's own jump** on another machine's server sounds at once, and not again when the server says so.

`DEFAULTS` has the settings: `volume`, `bgmvolume`, `bgmtype`, `ambient_level`, `ambient_fade`, `snd_waterfx`, `nosound` and `nomusic`.
