# qc2b

Turns a game written in QuakeC into one written in [Blood](https://github.com/anomalyco/blood). The Blood is meant to be read and worked on, and does what the QuakeC did.

```bash
blood build qc2b.main
./qc2b examples/lamps/progs.src -o examples/mylamps
```

| Command | What it does |
|---|---|
| `qc2b progs.src -o DIR` | Translates the files that it lists, to a package named after the folder |
| `qc2b a.qc b.qc -o DIR` | Translates these files, in order |
| `qc2b --std qcc progs.src -o DIR` | Reads the source as id's own compiler does |
| `qc2b -F lo -F no-ifvector -D DEBUG …` | Turns `fteqcc`'s flags on or off, and defines macros |

The default is to read QuakeC as [`fteqcc`](https://www.fteqcc.org) does. Say `--std qcc` for a game that was built with id's compiler: the two don't agree on what `a = b && c` means, or on what a function keeps from one call to the next.

The folder gets a `.blood` file for each `.qc` file, and a `package.blood`. **Files of those names that are already there are overwritten.**

To check and test the game, the folder has to be in a workspace that has [qc](../../pkg/qc/README.md), `qcvm` and `progs`. This repository takes in every folder in `examples/`. The game then runs without a VM. For other engines, [bqcc](../bqcc/README.md) compiles it to a `progs.dat`.

qc2b prints what you should look at, with its place in the QuakeC. If there's something that it can't translate, it says where and writes nothing.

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
| `self.think = f` in `f` itself | `.Some(f_again)`, a function that calls `f`: Blood 0.0.24 checks a function that stores itself, but can't build it |
| `self.think = SUB_Remove; self.touch = SUB_Remove;` | `.Some(sub_remove)` and `.Some(sub_remove_touch)`, which passes it on |
| `self.use = SUB_Null` | `.None`, or the function if something asks whether the field is set |
| `self.think = world.no_function`, which is how `b2qc` writes `.None` | `.None`, if nothing sets the field |
| `held = self.th_run`, where `held` is declared as a function | A variable: a local if every function sets it before using it |
| `if (self.th_run) self.th_run ();` | `if w.ents[me].th_run is .Some(th_run) { th_run(mut w, me) }` |
| `if (self.touch == Demon_JumpTouch)` | A field, `touch_is_demon_jump_touch`, which is set along with `touch`: Blood can't compare functions |
| `find (world, targetname, s)` | `w.find(qc.WORLD) { e => w.ents[e].targetname == s }` |
| `a && random () < 0.5` | `let by_chance = w.engine.random() < 0.5`, then `a && by_chance`: QuakeC works out both sides. With `-F lo` it doesn't, and it's Blood's own `&&` |
| `a = b && c;` | With `--std qcc`, `a = b`, which is what it means to id's compiler |
| `for (i = 0; i < 4; i++)` | `for i in 0..4`, if it counts to a known number, nothing else changes `i`, and nothing reads it afterwards. Otherwise a `while`, with the step before each `continue` too |
| `switch` on flags, text or one of the engine's enums | `match`, if each label is known and there once. A `case` that runs on has the next one's statements too |
| `switch` on any other `float` | `if` and `else if`: Blood doesn't match an `f32` |
| `a ? b : c` | `if a { b } else { c }`, which works out only the side it takes |
| `x += 2`, `x++` | `x += 2.0`, `x += 1.0`. Where a statement goes on to use what `x++` gives, a `let` before it keeps the old value |
| `bprint ("$qc_entered", self.netname)`, which is `#0:ex_bprint` | `w.engine.bprint_localized("$$qc_entered", [w.ents[me].netname.clone()])` |
| `void() f = (void())0;`, `local void() f;` | An `Option` in the world, and a `let` |
| `typedef struct { string mdl; float yaw; } pose;` | `struct Pose { mdl: str = "", yaw: f32 = 0.0 }` |
| `float counts[4];`, `string names[] = {"a", "b"};` | `[f32; 4]`, in the world, and a `const` that's a `[str; 2]` |
| `void() steps[] = {rise, fall};`, `steps[0] ();` | `fn steps() -> [Option<fn(mut World, qc.Entity)>; 2]`, and `steps()[0]`: Blood's constants can't hold functions. The same goes for a `struct` with one in it |
| `counts[i]` | `w.counts[i.to_u64()]` if `i` is known to be in it. Otherwise `w.counts[std.num.min(i.to_u64(), w.counts.len() - 1)]`: past the end QuakeC takes the last one, and Blood stops |
| `void(float how = 1) f`, `f ()` | `fn f(mut w: World, how: f32 = 1.0)`, `f(mut w)`. A function that a parameter has by default is written in the call: Blood 0.0.24 doesn't take one there |
| `void(float a, optional float b) f`, `f (1)` | `f(mut w, 1.0, 0.0)` |
| `void(.string field) clear`, `clear (target); clear (message);` | A function for each field that a call names, `clear_target` and `clear_message`. If they all name the same one, it's `clear` |
| `void(string s, ...) tell`, `tell ("a", 1)` | `fn tell(mut w: World, s: str)`, `tell(mut w, "a")`: a function of the game's own has no way to look at what's passed for `...` |
| `x & 3`, where `x` may go below zero | `x.to_i32() & 3`: QuakeC's bits are a signed number's |
| `T_Damage`, `PutClientInServer` | `t_damage`, `put_client_in_server` |
| `match`, `loop`, `use`: names that mean something to Blood | `match_it`, `loop_it`, `use_it` |

Names become snake_case, except those of spawn functions, which a level looks up. Comments keep their places, less the boxes around them. Code that's been commented out is dropped.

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

## What comes out different

These work, but not always as in QuakeC:

- **A function that a level names in a field**, as in `"think" "SUB_UseTargets"`, gets a new name, and the level doesn't find it. Rename it by hand.
- **A field that a level sets to `""`** counts as set in QuakeC, and as not set here.
- **`self.flags - FL_ONGROUND` without the flag** gives a nonsense number in QuakeC, and stops Blood: a `u32` can't go below zero. `self.flags / 4` is a whole number here.
- **`-0`** counts as true in an `if` in QuakeC, and as false here.
- **`%`** is exact here. `fteqcc` works it out from a rounded division.
- **`!(a > b)`** becomes `a <= b`, which differs if either isn't a number.
- **The clock** can be a hair later after a `touch` that does nothing. An engine sets it back before each `touch`.
- **A comparison of a field with a function** can be wrong for an entity that got its function from an entity of another kind.
- **Macros, `nosave` and a comment after the last definition** are lost. The game's own constants, such as `STATE_TOP`, stay numbers.
- **A function with 8 parameters that uses `self`** has 9 in Blood, which bqcc and b2qc don't take back.

## What it refuses

- Classes, an `accessor` with properties, a `union`, `int` and `__variant`
- Arrays in a function or on an entity
- A second name for a field, as in `.float t_length = length;`, and `$flush` after a `$frame` line
- A field worked out as the game runs, or held in a variable
- Two function fields compared, a function field set from a variable and then compared, and a function copied between `think` and `use`, `touch` or `blocked`. The field that's set from a variable is only named once nothing else is refused, as it takes longest to find
- A function variable that starts with a function in it
- `self.solid > other.solid`, and a number that one of the engine's enums has no name for
- A function of the game's own that reads what's passed for `...`
- Text that isn't UTF-8, such as gold letters as bytes from 128 up
- What later engines added, but for `checkextension` and what the re-release's games call
- A function with more than 10,000 statements once each `switch` is written out
