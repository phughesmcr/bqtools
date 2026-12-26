# qc2b

Turns a game written in QuakeC into one written in [Blood](https://github.com/anomalyco/blood). The aim is Blood that a person would be glad to have written, and that does what the QuakeC did.

```bash
blood build qc2b.main
```

| Command | What it does |
|---|---|
| `qc2b progs.src -o DIR` | Translates what it lists, to a package named after the folder |
| `qc2b a.qc b.qc -o DIR` | Translates these files, in order |
| `qc2b --std qcc progs.src -o DIR` | Reads it as id's own compiler does, for the QuakeC of 1996 |
| `qc2b -F lo -F no-ifvector -D DEBUG …` | Turns `fteqcc`'s flags on or off, and defines macros |

It reads QuakeC as [`fteqcc`](https://www.fteqcc.org) does, unless told otherwise. The two compilers don't agree on what `a = b && c` means, or on what's kept from one call to the next, so say `--std qcc` for a game that was built with id's.

The folder gets a `.blood` file for each `.qc` file, and a `package.blood`. `@derive(qc.Game)` joins the game to [qc](../../pkg/qc/game.blood), so that it runs without a VM. A file whose name means something else to Blood, such as `package.qc` or `my_tests.qc`, gets another. Files of those names that are already there are overwritten.

To check the game, make the folder a member of a workspace that has `qc` and what that uses: `qcvm` and `progs`. This repository is one, and takes in whatever is in `examples/`, so `-o examples/mygame` is enough.

What a person should look at is printed with its place in the QuakeC. If there's something that `qc2b` can't translate, it says where and writes nothing.

## An example

```c
// Starts every pump in a chain of them.
void() pump_use =
{
	local entity oself;

	if (self.state)
		return;
	self.state = TRUE;
	oself = self;
	self = self.enemy;
	while (self)
	{
		self.think = pump_think;
		self.nextthink = time + 0.1 + random ();
		self = self.enemy;
	}
	self = oself;
	sound (self, CHAN_VOICE, "pump/start.wav", 1, ATTN_NORM);
};

/*QUAKED func_pump (0 .5 .8) ? START_LOW
Moves when it's used, along with the pumps after it.
*/
void() func_pump =
{
	if (!self.dmg)
		self.dmg = 2;
	if (self.spawnflags & START_LOW)
		self.origin_z = self.origin_z - 16;
	self.use = pump_use;
	self.blocked = pump_blocked;
};
```

```rust
/// Starts every pump in a chain of them.
priv fn pump_use(mut w: World, me: qc.Entity, _other: qc.Entity) {
    if w.ents[me].state { return }
    w.ents[me].state = true
    let current = w.ents[me].enemy
    while current != qc.WORLD {
        w.ents[current].think = .Some(pump_think)
        w.ents[current].nextthink = w.engine.time + 0.1 + w.engine.random()
        current = w.ents[current].enemy
    }
    w.engine.sound(me, "pump/start.wav")
}

/// QUAKED func_pump (0 .5 .8) ? START_LOW
/// Moves when it's used, along with the pumps after it.
pub fn func_pump(mut w: World, me: qc.Entity) {
    if w.ents[me].dmg == 0.0 { w.ents[me].dmg = 2.0 }
    if w.ents[me].spawnflags & START_LOW != 0 { w.ents[me].origin.z -= 16.0 }
    w.ents[me].use_it = .Some(pump_use)
    w.ents[me].blocked = .Some(pump_blocked)
}
```

`self` is a parameter, so there's nothing to save and put back. `state` is only ever true or false, so it's a `bool`, and `spawnflags` are flags, so they're a `u32`. The sound's channel, volume and range are what `qc` uses if they're left out.

## How QuakeC maps to Blood

| QuakeC | Blood |
|---|---|
| `self`, `other` | `me` and `other`, parameters of the functions that need them, themselves or for what they call |
| `oself = self; self = e; f(); self = oself;` | `f(mut w, e)` |
| `self = self.enemy;` in a loop | A local, `current` |
| `e.health`, `self.enemy.health` | `w.ents[e].health`, with the enemy in a `let` first |
| `time`, `v_forward`; the game's own globals | `w.engine.time`, `w.engine.v_forward`; `w.activator` |
| A global that's only ever a scratch variable | A local in each function that uses it |
| A global that nothing assigns to | A `const` |
| `float` | `f32`; `bool` or `u32` if every use in the whole program agrees; `qc.Solid` and the like for the engine's own |
| `FL_*`, `EF_*`, `CONTENT_*` | `qc.FL_ONGROUND` |
| id's `SOLID_*`, `MOVETYPE_*`, `DAMAGE_*`, `CHAN_*`, `ATTN_*` and `MSG_*` | `.Trigger`, a variant of the enum in `qc`. A game's own, such as `DAMAGE_AXE`, stays a number |
| `sound (self, 6, "fan.wav", 1, 0.5)` | `w.engine.sound(me, "fan.wav", channel: .Custom(6.0), attenuation: .Custom(0.5))` |
| `self.solid > SOLID_TRIGGER` | `w.ents[me].solid is .Bbox \| .Slidebox \| .Bsp` |
| `void() run1 = [$run1, run2] { .. };` | `w.animate(me, RUN, run2)`, with a constant for the first frame of each animation |
| `void() wait = [$stand1, wait] { .. };` | `w.hold(me, STAND)`, if `wait` only ever runs as a `think`, so that it's still there. Otherwise as the next line has it |
| `self.think = f` in `f` itself | `.Some(f_again)`, a function that calls `f`: Blood 0.0.23 checks a function that stores itself, but can't build it |
| `self.think = SUB_Remove; self.touch = SUB_Remove;` | `.Some(sub_remove)` and `.Some(sub_remove_touch)`, which passes it on |
| `self.use = SUB_Null` | `.None`, or the function if something asks whether the field is set |
| `self.think = world.no_function`, which is how `b2qc` writes `.None` | `.None`, if nothing sets the field |
| `held = self.th_run`, where `held` is declared as a function | A variable: a local if every function sets it before using it |
| `if (self.th_run) self.th_run ();` | `if w.ents[me].th_run is .Some(th_run) { th_run(mut w, me) }` |
| `if (self.touch == Demon_JumpTouch)` | A field, `touch_is_demon_jump_touch`, which is set along with `touch` wherever that may have held or may get this function: Blood can't compare functions |
| `find (world, targetname, s)` | `w.find(qc.WORLD) { e => w.ents[e].targetname == s }` |
| `a && random () < 0.5` | `let by_chance = w.engine.random() < 0.5`, then `a && by_chance`: QuakeC works out both sides. With `-F lo` it doesn't, and it's Blood's own `&&` |
| `a = b && c;` | With `--std qcc`, `a = b`, which is what it means to id's compiler |
| `for (i = 0; i < 4; i++)` | `for i in 0..4`, if it counts to a known number, nothing else changes `i`, and nothing reads it afterwards. Otherwise a `while`, with the step before each `continue` too |
| `switch` on flags, text or one of the engine's enums | `match`, if each label is known and there once. A `case` that runs on has the next one's statements too |
| `switch` on any other `float` | `if` and `else if`: Blood doesn't match an `f32` |
| `a ? b : c` | `if a { b } else { c }`, which works out only the side it takes |
| `x += 2`, `x++` | `x += 2.0`, `x += 1.0`. Where a statement goes on to use what `x++` gives, a `let` before it keeps the old value |
| `x & ~2`, `x &~= 2`, `x ^ 2`, `x % 2` | `x & ~2`, `x &= ~2`, `x ^ 2`, `x % 2.0` |
| `v * w`, `v * 2`, `v / 2`, `v_x`, `v[0]` | `v.dot(w)`, `v.scale(2.0)`, `v.scale(1.0 / 2.0)`, `v.x`, `v.x` |
| `dprint ("a", s, "\n")` | `w.engine.dprint("a${s}\n")` |
| A control character in a text | Its number, as in `"\x02"` |
| `bprint ("$qc_entered", self.netname)`, which is `#0:ex_bprint` | `w.engine.bprint_localized("$$qc_entered", [w.ents[me].netname.clone()])` |
| `enum { RED, GREEN };`, `enum class Door { SHUT };` | `const`s: `RED`, `GREEN`, `DOOR_SHUT`. QuakeC lets any number go where one of these does |
| `float KEYS = GOLD \| SILVER;` | `const KEYS: u32 = GOLD \| SILVER`, or what it comes to if those aren't all for the same thing |
| `vector v = {1, f (), 0};`, `vector v = [1, f ()];` | `let v = qc.vec3(1.0, f(), 0.0)` |
| `void() f = (void())0;`, `local void() f;` | An `Option` in the world, and a `let` |
| `(entity)0`, `(float)x` | `qc.WORLD`, `x` |
| `typedef vector place;`, `place p;` | The type itself: `qc.Vec3` |
| `typedef struct { string mdl; float yaw; } pose;` | `struct Pose { mdl: str = "", yaw: f32 = 0.0 }` |
| `float counts[4];`, `string names[] = {"a", "b"};` | `[f32; 4]`, in the world, and a `const` that's a `[str; 2]` |
| `void() steps[] = {rise, fall};`, `steps[0] ();` | `fn steps() -> [Option<fn(mut World, qc.Entity)>; 2]`, and `steps()[0]`: Blood's constants can't hold functions. The same goes for a `struct` with one in it |
| `counts[i]` | `w.counts[i.to_u64()]` if `i` is known to be in it. Otherwise `w.counts[std.num.min(i.to_u64(), w.counts.len() - 1)]`: past the end QuakeC takes the last one, and Blood stops |
| `void(float how = 1) f`, `f ()` | `fn f(mut w: World, how: f32 = 1.0)`, `f(mut w)`. A function that a parameter has by default is written in the call: Blood 0.0.23 doesn't take one there |
| `void(float a, optional float b) f`, `f (1)` | `f(mut w, 1.0, 0.0)` |
| `void(.string field) clear`, `clear (target); clear (message);` | A function for each field that a call names, `clear_target` and `clear_message`. If they all name the same one, it's `clear` |
| `void(string s, ...) tell`, `tell ("a", 1)` | `fn tell(mut w: World, s: str)`, `tell(mut w, "a")`: a function of the game's own has no way to look at what's passed for `...` |
| `#include "b.qc"` | A file of its own, `b.blood` |
| `local float i;` | `let` where `i` gets its value, and another for each separate use |
| `a = b = random ();` | `b = w.engine.random()`, then `a = b` |
| `x & 3`, where `x` may go below zero | `x.to_i32() & 3`: QuakeC's bits are a signed number's |
| `0 - x` | `-x` |
| `T_Damage`, `PutClientInServer` | `t_damage`, `put_client_in_server` |
| `match`, `loop`, `use`: names that mean something to Blood | `match_it`, `loop_it`, `use_it` |
| `monster_dog`, `item_armorInv` | The same: a level finds its spawn functions by name |

A function is `pub` if another file uses it, or if a level or the engine may. Comments keep their places, less the boxes around them, and the first one of a file stays at its top if it's a licence. Code that's been commented out is dropped.

A program that has no entities, such as [hello](../../examples/hello/hello.blood), only takes `mut engine: qc.Engine`.

## What it tells you

- **`self` or `other` left changed.** Where a function doesn't put `self` back and its caller goes on to use it, the translation goes on with the one from before. If only the engine calls it nobody can tell, and nothing is said.
- **`other` that nobody set**, as in `PlayerPostThink`, or in a function in a field such as `th_die` whose callers have no `other` of their own. The translation has the world.
- **A `case` that runs on into the next one**, which may have been meant to have a `break`.
- **A local that may be read before it's set.** QuakeC has there what was left by whatever ran before. The translation starts it at nothing.
- **An argument that's left out**, which gets nothing. In QuakeC it's whatever the last call had there.
- **Text that may be set to `""`**, where an `if` asks for it. That counts as set in QuakeC. The translation asks whether there's any text.
- **A name that a level may ask for, and that had to change.** That's a function that starts with a capital and that nothing calls, or a field with capitals in it.
- **A function that takes a field, and that nothing calls.** There's no telling which field, so it's left out.

With `--std qcc` it also tells you what id's compiler loses:

- **An earlier result.** It keeps one at a time, so `random () + random ()` is twice the second, and `f (a, g (b))` passes `b` for `a`. The translation does what was meant.
- **Parameters that recursion changes.** Id's compiler saves a function's parameters only if it has a `local`. In any other, a call that leads back to the same function changes them. The translation keeps them.
- **What's half worked out when a function ends up calling itself.** Id's compiler never saves that, `local` or not: in `self.health = f ()`, if `f` leads back to the same line, both results go to the entity that the last one was for. The translation gives each its own.
- **A global that its literals change with.** Id's compiler has one place for `float count = 3;` and each `3` below it, so `count = 10` makes those 10 as well. In the translation a 3 is a 3.

## What it doesn't cover

- **Going back to QuakeC**, for some of what comes out. [b2qc](../b2qc/README.md) and `bqcc` don't take a function with 8 parameters that uses `self`, which makes 9. Quake has none.
- **A function that a level names in a field**, as in `"think" "SUB_UseTargets"`, which `horde1` of the re-release's `mg1` has. The game calls it as well, so it looks like any other and becomes `sub_use_targets`, and the level doesn't find it. Rename it by hand: Blood and `b2qc` take `SUB_UseTargets`.
- **A field that a level sets to `""`**, as in `"targetname" ""`. That counts as set in QuakeC, and as nothing here. `secret1` and `secret6` of the re-release's `mg3` have some: a door gets no trigger of its own in QuakeC, and gets one here.
- **A flag that's taken away when it isn't there.** `self.flags = self.flags - FL_ONGROUND` without the flag gives QuakeC a nonsense number, and stops Blood, where a `u32` can't go below zero.
- **A flag that's half there.** `self.flags / 4` on 1026 is 256.5 in QuakeC and 256 here, as flags are a `u32`, which also stays exact past 2^24, where a `float` rounds.
- **The clock in a `touch` that does nothing.** An engine sets `time` back to the frame's before it calls any `touch`, `SUB_Null` too, and has nothing to call for `.None`. What's running then goes on with a `time` that's a hair later.
- **Zero below zero.** `0 * -1` is `-0`, which an `if` in QuakeC takes for true and Blood takes for false. `0 - x` is plain 0 in QuakeC if `x` is 0, and `-x` is `-0`, which `vtos` shows.
- **What's left over from a division, to the last bit.** Blood's `%` is exact. `fteqcc` works it out from a rounded division, which can be off by a hair when the numbers aren't whole.
- **Comparisons with what isn't a number.** `!(a > b)` becomes `a <= b`, and those differ if a sum such as `0 / 0` went into either.
- **Functions held in variables, compared.** A field and a function's name can be compared, and what's copied from one field to another takes the answer along. Two fields can't be compared, nor can a field that's set from a variable that could hold the function. That's refused.
- **A variable for functions that has one in it from the start**, as in `void() held = { dprint ("on"); };` with `held = self.think` below it, if something may call the first one, or in a list of them that's written to. Blood can't have a field of `World` start with a function that takes a `World`. Refused, as are a variable that's a `struct` with a function in it, if the game writes to it, setting one of the engine's functions to another, and an animation whose next function is assigned to.
- **A monster's function that's called for a door.** Where a field is compared with a function, the answer is only noted for entities that may have held that function, going by what each starts out as. If some entities run a function of their own accord, and something also calls it for one that it found, that one is taken to be of the same kind.
- **A function that's copied between `think` and `use`, `touch` or `blocked`.** The engine calls the first without an `other`, so they have different types. Refused.
- **Arrays in a function**, as in `local float order[8];`, arrays as fields, and a `union`. Refused.
- **Another name for a field**, as in `.float t_length = length;`, an `int`, a `__variant`, and a `$flush` after a `$frame` line. Refused.
- **The engine's enums as plain numbers**, where two of them are compared for which is more, as in `self.solid > other.solid`, a channel or a range is compared so with anything, or one is given a number that it has no name for, as in `self.solid = 2.5`. Only channels and ranges can be any number. Refused.
- **Classes, and an `accessor` with properties.** Refused.
- **Text that isn't UTF-8**, as in a game from the days of code pages, or with Quake's gold letters as bytes from 128 up. A `str` can't hold it. Refused.
- **Fields held in variables.** A function can take a field, if every call names it, as in `seek (target)`. One that's worked out, or that comes from a variable, is refused, and so is such a function as a value.
- **A `switch` that doubles again and again.** Each `case` that runs on, and each `if` with a `break`, has what comes after it written twice. More than 10,000 statements in one function are refused.
- **What later engines added**, but for the re-release's functions that its games call, and `checkextension`. Refused where a game calls one.
- **A call that does something for a `...`** of a function of the game's own, a default for a parameter that's a variable, and a list for a vector that looks at that vector. Refused.
- **`nosave`.** A saved game would have the variable.
- **Macros** themselves. The Blood has what comes out of them.
- **A comment after a file's last definition** is dropped.
- **Enums for the game's own constants**, such as `STATE_TOP`. They stay numbers, since QuakeC doesn't say which belong together.

## The files

| File | |
|---|---|
| [tree.blood](tree.blood) | The program as one tree: slots for variables and fields, and functions that refer to them |
| [resolve.blood](resolve.blood) | Builds that from [quakec](../../pkg/quakec/README.md)'s syntax trees |
| [resolve/template.blood](resolve/template.blood) | Makes a function that takes a field into one for each field |
| [resolve/statement.blood](resolve/statement.blood), [resolve/switch.blood](resolve/switch.blood), [resolve/value.blood](resolve/value.blood) | Statements, `switch` and expressions, as fewer kinds of each |
| [engine.blood](engine.blood) | The functions, globals, fields and constants that `qc` has |
| [analysis/flow.blood](analysis/flow.blood) | What each `float` is for, and which functions each field can hold |
| [analysis/effect.blood](analysis/effect.blood) | What each piece of the program reads and changes |
| [rewrite/selves.blood](rewrite/selves.blood) | Makes parameters of `self` and `other` |
| [rewrite/nested.blood](rewrite/nested.blood) | Gives assignments inside a statement one of their own before it |
| [rewrite/temps.blood](rewrite/temps.blood), [rewrite/split.blood](rewrite/split.blood) | Make locals of scratch globals, and a local for each use |
| [track.blood](track.blood) | What each variable stands for along the way, through both branches of an `if` |
| [analysis/scope.blood](analysis/scope.blood) | Finds where each variable is declared, and which can share a name |
| [analysis/share.blood](analysis/share.blood) | Finds entities that need a variable, as in `self.enemy.health` |
| [analysis/breed.blood](analysis/breed.blood) | Which functions the fields of each kind of entity can hold |
| [analysis/recursion.blood](analysis/recursion.blood) | Finds what a function loses by calling itself |
| [analysis/literal.blood](analysis/literal.blood) | Finds globals that share a place with a literal |
| [rewrite/mark.blood](rewrite/mark.blood) | Gives each comparison with a function a field for its answer |
| [rewrite/tidy.blood](rewrite/tidy.blood) | Drops what's left over |
| [write/name.blood](write/name.blood) | Picks names |
| [write/value.blood](write/value.blood), [write/call.blood](write/call.blood), [write/body.blood](write/body.blood) | Write expressions, calls and statements |
| [write/list.blood](write/list.blood) | Writes structs and arrays, and what they start with |
| [write/loop.blood](write/loop.blood), [write/switch.blood](write/switch.blood) | Find what can be a `for` over a range, or a `match` |
| [write/layout.blood](write/layout.blood), [write/remark.blood](write/remark.blood) | Lines and comments |
| [write/emit.blood](write/emit.blood) | Writes the files |
| [translate.blood](translate.blood), [note.blood](note.blood), [main.blood](main.blood) | All the steps, what's said about them, and the command |

## How it's checked

```bash
blood test qc2b
```

The tests compare small programs with the whole of what they become. [Two more](engine_tests.blood) check that `qc2b` and [b2qc](../b2qc/README.md) agree on what the engine has. [bqcc's](../bqcc/translated_tests.blood) compile five programs, full of statements and operators, declarations, structs and arrays, functions in fields, and fields and functions as arguments, and then their translations, and each pair has to print the same.

Id's QuakeC isn't in this repository, but all of versions 1.01 and 1.06 has been translated, with `--std qcc`. That takes about a third of a second, and the biggest game of the re-release takes three. `blood check` accepts both games, and `blood lint` has nothing to say about them. The tests of [the slice](../../examples/slice/README.md), which was translated by hand, pass on both, once they use the translation's names and show its monsters the player, as `qc` doesn't. Every monster, item, door and trigger was also spawned, used, touched and shot beside a player.

Both were compiled back to a program, too, and [`bqserver compare`](../bqserver/README.md#do-two-programs-play-the-same) played each beside the original, on all 38 levels, for five minutes without a player and five with one. They were the same after every frame.

The game of the 2021 re-release has been through all of that as well, but for the slice's tests: translated as `fteqcc` reads it, checked, compiled back, and compared on all 42 levels, for a minute without a player and one with, with `bqserver`'s own tour and with a script. So have its Threewave CTF, on 10 levels, Hipnotic's Scourge of Armagon, on 18, Rogue's Dissolution of Eternity, on 17, and the two newer episodes, `mg1`, on 25, and `mg3`, on 20. Hipnotic's code of 1997 has too, with `--std qcc`, on the re-release's levels. Three levels differ, for what's above: `horde1`, `secret1` and `secret6`. They're the same once `SUB_UseTargets` has its name back, and once the empty values are taken out of a copy of the levels.

That takes an original without what a compiler loses, as the translation keeps it. These were changed in a copy first:

- Seven lines of id's that add two or three `random ()`s keep each in a variable.
- `ai_charge ()` in `ogre.qc`, which leaves out its argument, passes 0, and so does `SelectSpawnPoint ()` in Rogue's.
- `ai_run` in 1.06 has a `local`, so that its `dist` is safe when it ends up calling itself.
