# lobby

What a player has to do with other machines, but for the game that they join there: their own game as a place for guests, the search for the games of others, passwords, and commands for a server. [play](../play/README.md) has the game on the screen, and [netclient](../netclient/README.md) joins one that runs elsewhere.

```text
let l = lobby.Lobby.new(false)                       // true where there's no network, as in a browser
let network = lobby.Network.new()                    // opens once there's something to send

if l.wants_guests() && has_room {
    l.open(network.let_guests_in(l)?, game, "Ann", words)?       // "Others can join now"
}
network.receive() { from, packet => l.receive(from, packet, now) }
l.receive_guests(mut game, now)                      // what the guests do
l.tell_guests(mut game.server, events, now)          // what happened in a frame
for datagram in l.take_datagrams() { network.send(datagram) }
```

- **A `Lobby`** knows no screen and no session. It gets the game as an argument, and most of its functions return `Notice`s, which is what the player should read.
- **A `Network`** is the only part that opens a socket. Without one, a test can hand over packets itself.
- **The search** asks at home with `look_out("", now)`, or a master whose address the player gives. `search` goes on with it, and `servers` has what it found. What a server says of itself is still a stranger's text there.
- **The programs of a mod** get a search of their own with `look_out_for_programs`, and `take_findings` has what's new. It waits for the player's, and for 30 seconds after the last one. It asks a master only if the player has asked that one before, since a program can change the setting with its address.
- **Passwords** are no settings, as the game's programs could read those, and the config would keep them. Each goes to the first server after it and to no other.
- **Another game** goes on with `take_over`: the door, the passwords and the last server stay as they are.

## Differences

- A game with room for more than one opens by itself. `listen 0` keeps others out.
- `port ADDRESS:NUMBER` opens it at one address of the machine only, such as 127.0.0.1. Otherwise it's open to IPv4 and IPv6, but the console names only addresses of IPv4, as the library of Blood 0.0.30 lists no others.
- If the port is taken, the game takes one of the next nine. Id's Quake ends with an error.
- `rcon` only sends a sum over the password. `password` is for the next server alone. In FTEQW it's a setting that goes to every server.
- Guests have the protocol RMQ, as QuakeSpasm's and FTEQW's servers can speak it.
