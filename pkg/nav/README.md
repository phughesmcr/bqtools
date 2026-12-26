# nav

Reads the ways through a level that the re-release has for its bots, in files such as `bots/navigation/dm3.nav`, and finds the shortest. They are places to be at, and links between them, to walk, jump, drop, ride or be teleported.

```text
let network = nav.Network.from_bytes(bytes)?
let near = network.near(feet, { node => network.nodes[node.to_u64()].traits & nav.NO_MONSTERS == 0 })
let guide = network.guide_to(goal, { link => link.kind == .Walk })
while guide.next(node) is .Some(link) { node = network.links[link.to_u64()].to }
```

- **A guide is for all who go to one place.** It says at every node which link to take, so twenty monsters who hunt the same player need one.
- **The caller says which nodes and links count**, since a monster doesn't jump and a bot could.
- **It touches no file and no level.** The caller has to find out whether a wall is in between or a lift is down.

[engine](../engine/README.md) finds the file for a level, and [qcserver](../qcserver/README.md#monsters-that-know-the-way) has monsters walk by it. Links for jumps say where to run up, leave the ground and land, and those with a door or a lift which one it is.

## The format

id hasn't described it. [FTEQW](https://github.com/fte-team/fteqw) and [q2repro](https://github.com/Paril/q2repro) found out how to read it, and where they differ, the re-release's own files decided. All 68 for its levels load. A damaged file is a `nav.Error`.

## Differences

- **Versions 12 to 18 are read.** FTEQW refuses 13 and 18, which 14 of the re-release's levels have.
- **The model of a door is its number in the level**, 5 for `*5`, as in the level's entities.
- **Not read:** versions 6 to 11, which only eight small test levels have, which team a link is for, as all are for both, and a number that says how hard to look for a way.
