[All pages](../README.md) / Modding

# A mod in Blood

How to write a game in [Blood](https://github.com/anomalyco/blood) for Quake's engines. [What a game can use](../reference/blood-to-quakec.md) lists the parts of the language that work, and the limits.

bqcc compiles the Blood to a `progs.dat`, by way of QuakeC, and to a `csprogs.dat` if the game has [something to draw at the player](#what-a-players-machine-shows). `bqcc --emit=qc` writes that QuakeC, to read it or to give it to another compiler. The same files also build and run as ordinary Blood, so you can test a game without an engine.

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
- **What's on an entity starts at zero**, as in QuakeC, so a default there can only be that. Anything else is for the game to set, as in `put_client_in_server`. A field of the world can start as any constant.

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
- **A function on an enum or a struct** is called with a dot, as `gun.name()` is for `fn Gun.name(gun: Gun) -> str`. In QuakeC it's a plain `gun_name`. [Horde's weapons](../../examples/horde/weapons.blood) have several.
- **`w.animate(me, frame, next)`** is QuakeC's `[frame, next]`, and is written that way when it comes first. `w.hold(me, frame)` leaves `think` as it is, for a frame that leads back to itself.

## A struct on an entity

What belongs together can be a struct of its own. Here that's all that a player shoots with, and a function that works out one frame of it:

```rust
@derive(Copy)
pub struct Loadout {
    pub shells: f32 = 0.0
    pub ready_at: f32 = 0.0
}

/// One frame of them. Returns whether a shot went off.
pub fn Loadout.step(mut loadout: Loadout, time: f32, is_shooting: bool) -> bool {
    if !is_shooting || time < loadout.ready_at || loadout.shells < 1.0 { return false }
    loadout.shells -= 1.0
    loadout.ready_at = time + 0.5
    true
}
```

With a `loadout: Loadout = Loadout {}` on each entity, a player gets 25 shells as they come in, and shoots with them:

```rust
pub fn put_client_in_server(mut w: World, me: qc.Entity) {
    w.ents[me].loadout = Loadout { shells: 25.0, ready_at: 0.0 }
}

pub fn use_gun(mut w: World, me: qc.Entity) {
    let loadout = w.ents[me].loadout
    if loadout.step(w.engine.time, w.ents[me].button0) { w.engine.sound(me, "weapons/guncock.wav") }
    w.ents[me].loadout = loadout
}
```

In QuakeC the field is `.Loadout loadout;`, and the function changes what it's given with fteqcc's `__inout`:

```c
float(__inout Loadout loadout_2, float time_2, float is_shooting) loadout_step =
{
	if (!is_shooting || time_2 < loadout_2.ready_at || loadout_2.shells < 1)
		return 0;
	loadout_2.shells = loadout_2.shells - 1;
	loadout_2.ready_at = time_2 + 0.5;
	return 1;
};

void() use_gun =
{
	local entity me;
	local Loadout loadout_2;
	me = self;
	loadout_2 = me.loadout;
	if (loadout_step(loadout_2, time, me.button0))
		sound(me, CHAN_VOICE, "weapons/guncock.wav", 1, ATTN_NORM);
	me.loadout = loadout_2;
};
```

- **Take a copy, change it, and put it back.** Blood lends nothing that's in an arena as `mut`, so `w.ents[me].loadout.step(…)` is refused. A single part can be set in place, as in `w.ents[me].loadout.shells = 5.0`.
- **`Loadout.step` doesn't take the world**, so a test needs no game for it: make a `Loadout`, call `step`, and look at what's left.

[Horde](../../examples/horde/weapons.blood) has all eight guns this way.

## What a player's machine shows

The rules of a game run on the server. What a player reads over the picture is drawn by their own machine, which may be far away and knows only what it's told. So mark each field that it needs:

```rust
@derive(qc.Shared)
pub struct Edict {
    // The engine's fields, and then:
    @qc.Shared(to: .Owner)
    pub loadout: Loadout = Loadout {}
    @qc.Shared(to: .Everyone)
    pub has_quad: bool = false
}
```

What's shared with the `.Owner` goes only to the player whose entity it's on. `.Everyone` is every player, near or far, whether they see the entity or not, so don't share what would give something away. The world's fields can be shared too, with `.Everyone` and a `@derive(qc.Game, qc.Shared)`, such as the number of a wave.

`Edict.Shared` and `World.Shared` are structs of just these fields. They make up what the other machine has of the game, and a function that takes that runs there:

```rust
@derive(qc.Stage)
pub struct Stage {
    pub engine: qc.Client = qc.Client {}
    pub ents: std.arena.Arena<qc.Entity, Edict.Shared> = std.arena.Arena.new()
}

/// The engine calls this for each picture. `page` is how wide and high it is.
pub fn draw_hud(mut stage: Stage, page: qc.Vec3) {
    let shells = stage.ents[stage.engine.player].loadout.shells
    let color = if shells < 5.0 { qc.vec3(1.0, 0.3, 0.2) } else { qc.vec3(1.0, 1.0, 1.0) }
    stage.engine.drawstring(qc.vec3(8.0, page.y - 72.0, 0.0), qc.ftos(shells), qc.vec3(16.0, 16.0, 0.0), color)
}
```

If the world shares something, `Stage` has a `pub world: World.Shared` as well, and `stage.world.wave` reads it.

That's all of it. bqcc writes two programs now, and puts `csprogs.dat` beside the `progs.dat`:

```bash
./bqcc mygame/*.blood -o mymod/progs.dat
```

The sending and the reading are in them, and each field goes only when it has changed. What gets lost is sent again. `--emit=qc` writes both as QuakeC, if you want to see how.

- **A function that takes the world runs on the server**, one that takes the `Stage` on the player's machine, and one that takes neither runs on both, such as `Loadout.step`. What reads something that its side doesn't have isn't compiled, and the message points at it.
- **The player's machine only reads.** It can't change a shared field, and nothing it does reaches the server.
- **It's as late as the line is.** A gun [fires with the key](../playing/with-others.md#weapons-that-fire-at-once) in our engine, and the engine's own bar counts the round at once. A number that you draw from a shared field changes when the server has said so.
- **The game goes on without it.** An engine that runs no `csprogs.dat` plays as before, and shows nothing of this.
- **Give out both files together.** They know if they aren't from the same build, and the player's then stops with an error.

We tried it in our own engine and in FTEQW.

### Test it

`qc.Wire` is the line between the two, so a test has both sides and needs no engine:

```rust
test "the player reads how many shells are left" {
    let (w, stage) = (World.new(), Stage.new())
    let wire = qc.Wire.new(delay: 0.075, loss: 0.2)
    let me = w.spawn()
    put_client_in_server(mut w, me)
    for _ in 0..40 {
        w.frame(0.05)
        wire.carry(w, mut stage, me)
    }
    assert stage.ents[me].loadout.shells == 25.0
}
```

`delay` is in seconds, and a `loss` of 0.2 loses every fifth message, more or less. The world needs the `qc.Shared` derive for this, even if none of its own fields are shared.

[Horde](../../examples/horde/hud.blood) shows its waves and what a player has picked up this way.

## In Quake

A game with a `worldspawn` is one for a Quake engine. Its program declares all of the engine's globals and fields, as id does, and has the functions that an engine asks for, empty where the game has none.

- **A spawn function** is named for the `classname` in the map, and takes the world and the entity.
- **The engine calls** `start_frame`, `player_pre_think`, `player_post_think`, `client_kill`, `client_connect`, `put_client_in_server`, `client_disconnect`, `set_new_parms` and `set_change_parms`.
- **Any field** can be set by the map, the engine's and the game's own.
- **Precache** every model and sound as the level starts, including those that the engine plays itself.

[The slice of Quake](../../examples/slice/README.md#in-quake) runs this way in QuakeSpasm.

## From QuakeC

`bqcc --emit=blood` [turns a game](../reference/translating.md) in QuakeC into one in Blood, to go on from there.
