[All pages](../README.md) / Modding

# A mod in Blood

How to write a game in [Blood](https://github.com/anomalyco/blood) for Quake's engines. [What a game can use](../reference/blood-to-quakec.md) lists the parts of the language that work, and the limits.

bqcc compiles the Blood to a `progs.dat`, by way of QuakeC. `bqcc --emit=qc` writes that QuakeC, to read it or to give it to another compiler. The same files also build and run as ordinary Blood, so you can test a game without an engine.

## Try it

From the root of [the repository](../building.md):

```bash
./bqcc --emit=qc examples/hello/*.blood -o hello.qc  # QuakeC
./bqcc examples/hello/*.blood -o hello.dat           # a program for the VM
./bqcvm run hello.dat play
blood run hello.main                        # the same game, with no VM
```

[horde](../../examples/horde/README.md) is a complete mod in Blood, and [plays without any game files](live.md#the-code).

## A game

[hello.blood](../../examples/hello/hello.blood):

```rust
namespace hello

priv fn fact(n: f32) -> f32 {
    if n <= 1.0 { 1.0 } else { n * fact(n - 1.0) }
}

pub fn play(mut engine: qc.Engine) {
    engine.dprint("6 * 7 = ${qc.ftos(6.0 * 7.0)}\n")
    engine.dprint("10! = ${qc.ftos(fact(10.0))}\n")
    let v = qc.vec3(3.0, 4.0, 0.0).scale(2.0)
    engine.dprint("vlen(${qc.vtos(v)}) = ${qc.ftos(qc.vlen(v))}\n")
}
```

And what `--emit=qc` writes for it:

```c
// Written by bqcc. Change the Blood, not this.

float(vector v) vlen = #12;
void(...) dprint = #25;
string(float f) ftos = #26;
string(vector v) vtos = #27;

float(float n) fact =
{
	local float saved;
	if (n <= 1)
		return 1;
	else
		return n * fact(n - 1);
};

void() play =
{
	local string t1, t2, t3, t4;
	local vector v;
	t1 = ftos(6 * 7);
	dprint("6 * 7 = ", t1, "\n");
	t2 = ftos(fact(10));
	dprint("10! = ", t2, "\n");
	v = '3 4 0' * 2;
	t3 = vtos(v);
	t4 = ftos(vlen(v));
	dprint("vlen(", t3, ") = ", t4, "\n");
};
```

The `local float saved` is there because a function in id's QuakeC keeps its parameters through recursion only if it has a `local`.

A game takes the engine as a parameter, where QuakeC has it everywhere. In QuakeC, `engine.dprint` and functions such as `qc.ftos` are the engine's builtins. Under `blood run` and `blood test`, [`qc`](../../pkg/qc/engine.blood) does the engine's part in Blood.

[tour.blood](../../examples/tour/tour.blood) goes through the language, and [the slice of Quake](../../examples/slice/README.md) is a game with entities.

## A game with entities

A game declares what it keeps, in two structs of its own:

```rust
pub struct Edict {
    classname: str
    think: Option<fn(mut World, qc.Entity)>
    nextthink: f32
    frame: f32
    speed: f32
}

pub struct World {
    engine: qc.Engine
    ents: std.arena.Arena<qc.Entity, Edict>
    kills: f32
}
```

The world is the struct with a `qc.Engine` in it, and its entities are what its `ents` is an `Arena` of. The names of both are the game's to choose.

To run as Blood too, each field needs a default, and the world needs `@derive(qc.Game)`, as [the slice's](../../examples/slice/defs.blood) has. That gives `qc` the fields that the engine works on, names any that are missing, and writes `World.new` and `World.animate`. bqcc leaves it out.

- **A field with an engine field's name is the engine's.** `classname` is, and `speed` becomes `.float speed;`. QuakeC's `use` is `use_it`, as `use` is a word of Blood's. A field of the engine's with another type is refused.
- **A game's globals are fields of the world**, `w.kills`. The engine's are its own, `w.engine.time`, and a world that has a `time` as well is refused.
- **What's on an entity starts at zero**, as in QuakeC, so a default there can only be that. A field of the world can start as any constant.

A function takes the world, then QuakeC's `self`, then its `other`:

```rust
fn stand1(mut w: World, me: qc.Entity) {
    w.animate(me, 0.0, stand2)
    if w.engine.random() < 0.2 { w.engine.sound(me, "dog/idle.wav", attenuation: .Idle) }
}
```

```c
void() stand1 = [0, stand2]
{
	if (random() < 0.2)
		sound(self, CHAN_VOICE, "dog/idle.wav", 1, ATTN_IDLE);
};
```

- **Its entity comes in `self`** if one of the game's function types is right for it, so it can be a `think`, and be called by name too. A second one comes in `other`, as for a `touch`, if it takes nothing else and returns nothing. Any other function has them as parameters.
- **A function on an enum** is called with a dot, as `gun.name()` is for `fn Gun.name(gun: Gun) -> str`. In QuakeC it's a plain `gun_name`. [Horde's weapons](../../examples/horde/weapons.blood) have several.
- **`w.animate(me, frame, next)`** is QuakeC's `[frame, next]`, and is written that way when it comes first. `w.hold(me, frame)` leaves `think` as it is, for a frame that leads back to itself.

## In Quake

A game with a `worldspawn` is one for a Quake engine. Its program declares all of the engine's globals and fields, as id does, and has the functions that an engine asks for, empty where the game has none.

- **A spawn function** is named for the `classname` in the map, and takes the world and the entity.
- **The engine calls** `start_frame`, `player_pre_think`, `player_post_think`, `client_kill`, `client_connect`, `put_client_in_server`, `client_disconnect`, `set_new_parms` and `set_change_parms`.
- **Any field** can be set by the map, the engine's and the game's own.
- **Precache** every model and sound as the level starts, including those that the engine plays itself.

[The slice of Quake](../../examples/slice/README.md#in-quake) runs this way in QuakeSpasm.

## From QuakeC

`bqcc --emit=blood` [turns a game](../reference/translating.md) in QuakeC into one in Blood, to go on from there.
