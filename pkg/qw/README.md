# qw

What a QuakeWorld server and its players tell each other, and a player's side of the connection. [netserver](../netserver/README.md) has the server's side.

QuakeWorld is id's Quake for deathmatch over the internet. Its server says only what changed since a packet that surely arrived. A player's machine moves its player at once, without waiting for an answer.

```rust
let guest = qw.Guest.new(server, port, info)
loop {
    while socket.receive(mut packet) is .Some(from) { guest.receive(now, from, packet.view_of()) }
    for news in move guest.take_news() {
        match news {
            .Level(level) => guest.ready(qw.level_checksum(load(level)))
            .Heard { acknowledged, heard } => game.receive(acknowledged, heard)
            .Command { line } => game.run(line)
            .Over(ending) => return ending
            _ => {}
        }
    }
    if guest.tick(now, step) is .Some(number) {
        provide { Level(level) } { guess.take(number, step, rules) }
    }
    for bytes in guest.take_packets() { socket.send(guest.server, bytes) }
}
```

It has `caps: []`: packets go in and come out as bytes, and the time is a number. The socket is that of [net](../net/README.md). The rules by which a player moves are those of [movement](../movement/README.md).

- **`Guest` gets the player in**, through all that a server wants before a level starts, and on to the next level.
- **`Heard` is what a packet said**, in the values of [protocol](../protocol/README.md) where Quake has the same. The things in sight are always whole, whatever the packet left out.
- **`Prediction` is where the player is by now.** `take` moves the body with each step. `settle` compares with what the server said about an earlier one, takes the later steps again, and returns how far off the guess was.
- **`Question` and `Answer` are for a list of servers.** Ask a master for `Servers`, and each of them for its `Status`. The package knows no master's name.
- **`Rcon` is `rcon`**, a command from somebody who knows the server's password. `rcon_packet` writes one.
- **`Listener` reads recordings too**, also old ones from protocol 24 on. `Arrival.from_recording` takes a packet of a `.qwd` apart. `Listener.for_whole_game` is for an `.mvd`, in which a server recorded all players at once. [demo](../demo/README.md) reads the files.

## Programs for players

Some games have a program for the server and another for each player's machine, `csprogs.dat`, and the two talk. That's FTEQW's idea, and this has its messages:

- `program_in` says which program a server counts on, by its size and checksum. `fetch_program` asks for the file. Check it with `is_in` before it runs, as anything can come over the wire.
- `Descriptions` are what the server's things say about themselves, `ForProgram` is a message of any kind, and `FloatStat` and `TextStat` are numbers and texts that the program chose.
- `send_event` asks the server's program for something.

[qcclient](../qcclient/README.md) runs such a program. A caller that has no use for one sets `takes_programs` to false.

## A server is a stranger

- **No bytes trap, loop or take much memory.** Things in sight are 2,048 at most and players 256. An unknown message ends the game with an `Error`.
- **A server's commands don't run here.** `Guest` knows the few that are about the connection. All others come out as `News.Command`, as text. A caller that runs them must let them do no more than a game's own program may: no binding of keys, and no changes to settings that are saved.
- **Only packets from the server's address count**, and only with a number higher than the last one.
- **Files come one at a time, and only if the player's side asks.** `may_download` says yes to levels, models, sounds and pictures in their own folders. It refuses names with `..`, a leading dot, a colon or a backslash, programs, configs, and Windows' names for devices. A file ends at 256 MiB, and a skin at 128 KiB.

It hides nothing: anyone between a player and the server can read and change everything, as in QuakeWorld.

## Effects of a mod

A server tells the number of a name with `LateEffect`. `Effect` and `Trail` then say where one shows. These are FTEQW's messages, which it only sends to those who take [programs for players](#programs-for-players). This package only passes on the names: what they look like is in files on the player's machine.

FTEQW says which things leave an effect as part of its other way to send what's in sight, which our servers [don't have](#differences). So our programs have a message of their own for that.

## What it was tried with

- **FTEQW's and mvdsv's servers**, on the same machine, while a player ran and jumped. On FTEQW's, none of 2,207 answers was 0.3 units or more from the guess. On mvdsv's, 4 of 2,600 differed from it. With 100 ms there and back, 10 ms of jitter and 5% lost, 1 of 956 answers from FTEQW's was a unit or more off, and none of 963 from mvdsv's. FTEQW's needs `sv_nqplayerphysics 0` for that, since it moves players by Quake's rules if the game is id's own.
- **Effects of a mod**, from FTEQW's server to our client and from ours to FTEQW's: those that a program lets go off showed in the same places, and what things leave didn't.
- **Recordings**: 13 whole games of up to 20 minutes from real servers read to their ends.
- **Damaged messages**: a fuzzer sends them, and the tests lose, repeat and mix up packets on the way.

## What only our own programs say

`Extensions` are additions that a client asks our server for. Others never hear of them.

- **Hexen II's events**, for its effects.
- **How a player moves** where QuakeWorld's rules don't hold, such as in Hexen II or while flying.
- **Which things leave an effect of a mod**, by the numbers that the server gave their names.
- **What a player's machine foresees of the game's program.** Before its steps, a packet has the player's own clock and a checksum of two bytes over the program's state, in a `Forecast`. If the server's state is another one, its answer has a `Correction` with the words that differ. [netserver](../netserver/README.md#weapons-that-fire-at-once) compares them, and [play](../play/README.md#weapons-that-fire-at-once) runs the program.
- **The level's time**, with each answer. By that, others move evenly on the screen even if packets come unevenly.

## Differences

These are from QuakeWorld and FTEQW:

- **A player's place isn't rounded before a step**, as with id's server. FTEQW rounds it to an eighth of a unit.
- **Files come in chunks, with up to 256 under way**, as from FTEQW and mvdsv. QuakeWorld gives one piece for each round trip. At 50 ms, a level of 1.3 MB from FTEQW's server takes 3 seconds and not 97.
- **A download doesn't hold up the next level.** QuakeWorld waits until the old level's file is there.
- **`skins` starts the game only once the level is loaded.** A server that says it earlier could put a player into a level that they don't see yet.
- **It asks for few additions.** `WANTED` has the ones for more models, sounds and things, places as floats, things of any size, files in chunks, FTEQW's [other way to say what's in sight](../protocol/README.md), [programs for players](#programs-for-players), and Hexen II with `has_hexen`. `SERVED` is what our own servers have of these, which is all but that other way. Voices and tints are dropped.
- **A sound that a game names late can be heard, but a model stays unseen.** FTEQW shows both.
- **What a thing says about itself needs its length with it.** FTEQW's servers leave that out unless `sv_csqcdebug` is 1, and don't say which it is. So a game's program and a player's here can't talk on them.
- **Nothing is sent to a server but moves and commands.** QuakeWorld could also upload a picture of the player's screen.
