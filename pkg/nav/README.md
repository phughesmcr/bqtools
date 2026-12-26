# nav

Reads the ways through a level, and finds the shortest. The rerelease has them for its bots, in files such as `bots/navigation/dm3.nav`: places to be at, and links between them, to walk, jump, drop, ride or be teleported.

```text
let network = nav.Network.from_bytes(bytes)?
let near = network.near(feet, { node => network.nodes[node.to_u64()].traits & nav.NO_MONSTERS == 0 })
let guide = network.guide_to(goal, { link => link.kind == .Walk })
while guide.next(node) is .Some(link) { node = network.links[link.to_u64()].to }
```

- **A guide is for all who go to one place.** It says at every node which link to take, so twenty monsters who hunt the same player need one. The longest file of the rerelease has 777 nodes.
- **`may_take` and `may_use` say who is going.** A monster doesn't jump, and a bot could. The package knows neither.
- **It touches no file and no level.** Whether a wall is in between, or a lift is down, is for the caller to find out.

[engine](../engine/README.md) finds the file for a level, and [qcserver](../qcserver/README.md#monsters-that-know-the-way) has monsters walk by it. A bot could stand on the same: links for jumps say where to run up from, leave the ground and land, and those with a door or a lift which one it is.

## The format

id hasn't described it. [FTEQW](https://github.com/fte-team/fteqw) and [q2repro](https://github.com/Paril/q2repro) found out how to read it, and where they don't agree, the rerelease's 76 files decided. The 68 that are for its levels load.

A damaged file is a `nav.Error`. In one that loads, every link leads from a node to a node, and every place is one that can be reckoned with.

## Differences

- **Versions 12 to 18 are read.** FTEQW refuses 13 and 18, which 14 of the rerelease's levels have.
- **The model of a door is its number in the level**, 5 for `*5`, as in the level's own entities.
- **Not read:** versions 6 to 11, which eight small levels for trying things out have, a byte that says for which team a link is, as all are for both, and a number that says how hard to look for a way.

## The files

| File | |
|---|---|
| [network.blood](network.blood) | `Network`: the places, the links and reading them |
| [guide.blood](guide.blood) | `Guide`: the shortest ways to a place, and which places are near |
