# qw

What a QuakeWorld server and its players tell each other, and a player's side of the connection.

QuakeWorld is id's Quake for deathmatch over the internet. It has a protocol of its own: a server says only what changed since a packet that surely arrived, and a player's machine moves its player at once, without waiting for an answer.

```rust
let guest = qw.Guest.new(server, port, info)
loop {
    while socket.receive(mut packet) is .Some(from) { guest.receive(now, from, packet.view_of()) }
    for news in move guest.take_news() {
        match news {
            .Level(level) => guest.ready(qw.level_checksum(load(level)))
            .Heard { acknowledged, heard } => game.hear(acknowledged, heard)
            .Command { line } => game.hear_command(line)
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

It has `caps: []`: packets go in and come out as bytes, and the time is a number. The socket is that of [net](../net/README.md), and the rules by which a player moves are those of [movement](../movement/README.md).

- **`Guest` gets the player in**, through all that a server wants before a level starts, and on to the next level.
- **`Heard` is what a packet said.** The values are those of [protocol](../protocol/README.md) where Quake has the same, so a game can show both alike. The things in sight are always whole, whatever the packet left out.
- **`Prediction` is where the player is by now.** `take` moves the body with each step. `settle` compares with what the server said about an earlier one, takes the later steps again, and returns how far off the guess was.
- **`Question` and `Answer` are for a list of servers.** Ask a master for `Servers`, and each of them for its `Status`. The package knows no master's name. Whoever has a list asks each server slowly, and only when the player wants to see it.
- **`Listener.for_whole_game` reads recordings of all players at once**, as servers make them.

## A server is a stranger

Anybody can run a server, and what it says can be made to do harm:

- **No bytes trap, loop or take much memory.** A length never comes from the bytes, things in sight are 512 at most and players 256, and an unknown message ends the game with an `Error`. A line of commands has at most 2,048 letters.
- **A server's commands don't run here.** `Guest` knows the few that are about the connection. All others come out as `News.Command`, and are text. Whoever runs them must let them do no more than a game's own program may: no binding of keys, no changes to settings that are saved.
- **Only packets from the server's address count**, and only with a number higher than the last one.
- **A file is asked for only if the player's side wants it, and only one at a time.** `may_download` says yes to levels, models, sounds and pictures in their own folders. Names with `..`, a leading dot, a colon or a backslash are refused, and so are programs, configs and the names that Windows has for devices. A file ends at 256 MiB. Put it where nothing is overwritten.

It hides nothing: whoever is between a player and the server can read and change everything, as in QuakeWorld.

## How it was checked

We joined FTEQW's dedicated server, on the same machine and with id's own `qwprogs.dat`. Players got in, talked, picked things up, died, followed to other levels, were kicked and left, alone and in twos. A level of 907,384 bytes came over whole, with the right checksum.

How well do we guess where the player is? One ran and jumped about for 40 seconds on dm4. Of 2,207 answers, 1,547 agreed with the guess, and none was off by 0.3 units or more. The rest comes from FTEQW, which rounds the player's place to an eighth of a unit before each step. Without that (`pm_noround 1`), 1 of 1,653 answers on dm3 was off. FTEQW's server has `sv_nqplayerphysics` set to `auto`, which moves players by Quake's rules if the game is id's own. It must be 0 for guesses to be right, and the server says so.

The tests have a server of their own, and lose, repeat and mix up packets on the way. A fuzzer has tried 134,000 damaged messages, 559,000 answers and 1,490 whole games with a hostile server.

## Differences

- **A player's place isn't rounded before a step**, as with id's server. FTEQW rounds it, which nobody sees: see above.
- **A download doesn't hold up the next level.** QuakeWorld waits until the old level's file is there, and only then goes on.
- **`skins` starts the game only once the level is loaded.** A server that says it earlier could put a player into a level that they don't see yet.
- **It's protocol 28 without extensions.** FTEQW and mvdsv have many, and speak plain QuakeWorld with whoever asks for none. What's missed is levels larger than 4,096 units from the middle, more than 512 things, and faster downloads.
- **Nothing is sent to a server but moves and commands.** QuakeWorld could also upload a picture of the player's screen.
- **There's no server.** Quake's own protocol has one here, in [serve](../serve/README.md).

| File | |
|---|---|
| [guest.blood](guest.blood), [news.blood](news.blood) | A player's side, from the first question to the last packet, and what it has to say |
| [prediction.blood](prediction.blood) | Where the player is before the server says so |
| [channel.blood](channel.blood) | Packets with numbers, and what must arrive |
| [listener.blood](listener.blood) | Makes whole values of what a server says |
| [sights.blood](sights.blood) | The things in sight, from what changed |
| [message.blood](message.blood) | What a server says |
| [request.blood](request.blood) | What a player's machine says |
| [question.blood](question.blood) | What's said outside of a connection |
| [info.blood](info.blood) | What a player or a server says about itself |
| [download.blood](download.blood) | Files from a server, and which ones to ask for |
| [reader.blood](reader.blood), [writer.blood](writer.blood) | From bytes, and to bytes |
| [codes.blood](codes.blood) | The byte that each message starts with |
| [checksum.blood](checksum.blood), [md4.blood](md4.blood) | The sums that a server checks |
