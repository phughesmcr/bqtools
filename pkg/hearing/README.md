# hearing

What a player hears in a game. It takes in what happens there, reads the files of its sounds and its music, and makes a piece at a time of what plays now. [sound](../sound/README.md) mixes that, and an app sends it to the speakers.

```text
let ears = hearing.Ears.new()
ears.enter(game)                    // the level that an `engine.Game` is on, and its music
ears.hear(events, player)           // what happened in a frame around that player

ears.begin_noises(game)             // reads what isn't here yet
ears.follow { owner => place_of(owner) }
ears.fill(game, hearing.Volumes.read(mut game.server, .Line), listeners, mut to)
for why in ears.take_failures() { .. }  // such as "There's no sound/misc/none.wav to play"
```

- **Nothing here can stop a game.** A file that's missing or damaged is silent, and `take_failures` says why, once.
- **A sound can be an MP3, Ogg Vorbis, Opus or FLAC file**, and what's in it counts, not how its name ends. If `talk.wav` is missing, `talk.opus`, `talk.ogg`, `talk.mp3` or `talk.flac` plays. FTEQW looks for the first two of those, and DarkPlaces for the second.
- **A compressed sound is decoded while it plays**, a little ahead of what's heard, so no frame waits for it. It may take 300 seconds. The decoded ones can have 128 MiB together, and those that don't play make room for others. On an M4 Pro, 60 that begin at once take 0.3 to 3.3 ms of a 60th of a second while they're decoded, and 6 ms in the worst one, all with Opus. If each is 3 seconds long, they then have 6 MB at the low rates of our tests, or 35 MB in stereo at 48,000 frames a second.
- **Water, wind and the other sounds of a place** get louder and quieter bit by bit, as in Quake.
- **Music** is a file with the number of the CD's track, such as `music/track02.ogg`, or with a name. One fades out before the next one starts.
- **Hexen II** has its music in notes. An app that can play those provides a `Synthesiser`, and any other one `NoSynthesiser`. A recording comes first, unless `bgmtype` is `midi`, and `music.has_choice()` says whether there are both.
- **Several players at one screen** are several listeners. What they all hear sounds once.
- **A player's own jump** on another machine's server sounds at once, and not again when the server says so.
- **Captions** say in words what sounds near a player, and from where. They need no speakers: `Captions.hear` takes the same events as `Ears.hear`, and `told` has the lines to show. A game's [`captions.txt`](../../docs/modding/captions.md) comes before the words that we have for Quake's sounds.

`DEFAULTS` has the settings: `volume`, `bgmvolume`, `bgmtype`, `ambient_level`, `ambient_fade`, `snd_waterfx`, `s_linearresample`, `nosound` and `nomusic`.
