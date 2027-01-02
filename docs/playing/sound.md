[All pages](../README.md) / Playing

# Sound and music

How loud everything is, where the music comes from, and what to type to play some.

## Settings

| Setting | Default | |
|---|---|---|
| `volume`, `bgmvolume` | 0.7, 0.3 | How loud the sounds and the music are, from 0 to 1 |
| `bgmtype` | cd | Whether Hexen II plays recordings of its CD, `cd`, or its MIDI music, `midi` |
| `ambient_level`, `ambient_fade` | 0.3, 100 | How loud water and wind are, and how fast that changes as you walk |
| `snd_waterfx` | 1 | How much water muffles the sounds, from 0 to 2 |
| `s_linearresample` | 1 | 0 makes the sounds rougher, [as in Quake](like-quake.md) |
| `s_mixahead` | 0.05 | How many seconds of sound are ready ahead of time, from 0.02 to 0.3. More helps if it stutters |
| `s_inactive` | 0 | 1 plays on while another window is in front |
| `cl_captions` | 0 | 1 says in words what sounds near you, and from where |

## Captions

With `cl_captions 1`, or **Captions** under **Options**, **Sound**, you can read what there is to hear: "Ogre sees you  behind, left". The direction goes by where you look. Up to four sounds show, for two and a half seconds each. Your own sounds aren't among them, nor is what goes on all the time, such as wind and water. It also works if the computer has no speakers.

The words are in English. We know the sounds of Quake and of its two mission packs. Of another mod's sounds we only tell those whose names say what they are, such as `gaunt/sight1.wav`. A mod can [bring words of its own](../modding/captions.md), and so can you.

## Where the music comes from

It's in `id1/music`, as `track02.ogg` and so on, which is how the re-release has it. The files can also be MP3, Opus, FLAC or WAV, such as `track02.mp3`. Without those files there's no music. A mod's own files come first.

Hexen II has its music on the CD and as MIDI files. The tracks of the CD go into `data1/music`, and play if they're there. The MIDI files only play on a Mac. If you have both there, **Options**, **Sound**, **Music from** chooses.

## Sounds of a mod

They can be WAV, Ogg Vorbis, Opus, MP3 or FLAC files, of up to 5 minutes if they're compressed. If a mod asks for `talk.wav` and only has `talk.ogg`, that plays.

## Commands

| Command | |
|---|---|
| `music 4`, `music 4 6` | Play a track over and over, or one and then the other. A name such as `boss` works too |
| `stopmusic`, `music_pause`, `music_resume` | Stop it, hold it, and go on. `cd play 4`, `cd stop` and the like work as well |
| `play misc/talk`, `stopsound`, `soundlist` | Play a sound, end all of them, and list those that the game has read |
