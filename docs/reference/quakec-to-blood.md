[All pages](../README.md) / Reference

# How QuakeC maps to Blood

What [`bqcc --emit=blood`](translating.md) writes for each thing in QuakeC. It helps to read a translation, or to write a game in Blood if you know QuakeC.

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

## Thing by thing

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
| id's `SOLID_*`, `MOVETYPE_*`, `DAMAGE_*`, `CHAN_*`, `ATTN_*`, `MSG_*` and `MOVE_*` | `.Trigger`, a variant of the enum in `qc`. A game's own, such as `DAMAGE_AXE`, stays a number |
| `self.state = self.solid; self.solid = self.state;` | `w.ents[me].state = w.ents[me].solid.number()`, and `qc.Solid.from_number(w.ents[me].state)` back |
| `sound (self, 6, "fan.wav", 1, 0.5)` | `w.engine.sound(me, "fan.wav", channel: .Custom(6.0), attenuation: .Custom(0.5))` |
| `self.solid > SOLID_TRIGGER` | `w.ents[me].solid is .Bbox \| .Slidebox \| .Bsp` |
| `void() run1 = [$run1, run2] { .. };` | `w.animate(me, RUN, run2)`, with a constant for the first frame of each animation |
| `void() wait = [$stand1, wait] { .. };` | `w.hold(me, STAND)`, if `wait` only ever runs as a `think`, so that it's still there. Otherwise as the next line has it |
| `self.think = SUB_Remove; self.touch = SUB_Remove;` | `.Some(sub_remove)` and `.Some(sub_remove_touch)`, which passes it on |
| `self.use = SUB_Null` | `.None`, or the function if something asks whether the field is set |
| `self.think = world.no_function`, which is how `--emit=qc` writes `.None` | `.None`, if nothing sets the field |
| `held = self.th_run`, where `held` is declared as a function | A variable: a local if every function sets it before using it |
| `if (self.th_run) self.th_run ();` | `if w.ents[me].th_run is .Some(th_run) { th_run(mut w, me) }` |
| `if (self.touch == Demon_JumpTouch)` | A field, `touch_is_demon_jump_touch`, which is set along with `touch`: Blood can't compare functions |
| `find (world, targetname, s)` | `w.find(qc.WORLD) { e => w.ents[e].targetname == s }` |
| `a && random () < 0.5` | `let by_chance = w.engine.random() < 0.5`, then `a && by_chance`: QuakeC works out both sides. With `-F lo` it doesn't, and it's Blood's own `&&` |
| `a = b && c;` | `a = b`, which is what it means to `fteqcc` and to id's compiler |
| `for (i = 0; i < 4; i++)` | `for i in 0..4`, if it counts to a known number, nothing else changes `i`, and nothing reads it afterwards. Otherwise a `while`, with the step before each `continue` too |
| `switch` on flags, text or one of the engine's enums | `match`, if each label is known and there once. A `case` that runs on has the next one's statements too |
| `switch` on any other `float`, or with a `case 1 .. 3` | `if` and `else if`: Blood doesn't match an `f32` |
| `a ? b : c` | `if a { b } else { c }`, which works out only the side it takes |
| `x += 2`, `x++` | `x += 2.0`, `x += 1.0`. Where a statement goes on to use what `x++` gives, a `let` before it keeps the old value |
| `bprint ("$qc_entered", self.netname)`, which is `#0:ex_bprint` | `w.engine.bprint_localized("$$qc_entered", [w.ents[me].netname.clone()])` |
| `void() f = (void())0;`, `local void() f;` | An `Option` in the world, and a `let` |
| `typedef struct { string mdl; float yaw; } pose;` | `struct Pose { mdl: str = "", yaw: f32 = 0.0 }` |
| `.pose stance;`, `self.stance.yaw` | `pub stance: Pose = Pose {}` in `Edict`, `w.ents[me].stance.yaw` |
| `void(__out pose result, float yaw) facing`, `facing (p, 90);` | `fn facing(yaw: f32) -> Pose`, `p = facing(90.0)`: a `struct` that goes `__out` first is the result, if the function has no other |
| `void(__inout pose p) turn`, `turn (p);` | `fn turn(mut p: Pose)`, `turn(mut p)`. Any other `__out` is `mut` too, and starts at nothing |
| `turn (self.stance);` | `let stance = w.ents[me].stance.clone()`, `turn(mut stance)`, `w.ents[me].stance = stance`: Blood doesn't lend a part of the world. QuakeC puts it back after the call too |
| `float counts[4];`, `string names[] = {"a", "b"};` | `[f32; 4]`, in the world, and a `const` that's a `[str; 2]` |
| `void() steps[] = {rise, fall};`, `steps[0] ();` | `fn steps() -> [Option<fn(mut World, qc.Entity)>; 2]`, and `steps()[0]`: Blood's constants can't hold functions. The same goes for a `struct` with one in it |
| `counts[i]` | `w.counts[i.to_u64()]` if `i` is known to be in it. Otherwise `w.counts[std.num.min(i.to_u64(), w.counts.len() - 1)]`: past the end QuakeC takes the last one, and Blood stops |
| `void(float how = 1) f`, `f ()` | `fn f(mut w: World, how: f32 = 1.0)`, `f(mut w)`. A function that a parameter has by default is written in the call: Blood 0.0.30 doesn't take one there |
| `void(float a, optional float b) f`, `f (1)` | `f(mut w, 1.0, 0.0)` |
| `void(.string field) clear`, `clear (target); clear (message);` | A function for each field that a call names, `clear_target` and `clear_message`. If they all name the same one, it's `clear` |
| `void(string s, ...) tell`, `tell ("a", 1)` | `fn tell(mut w: World, s: str)`, `tell(mut w, "a")`: a function of the game's own has no way to look at what's passed for `...` |
| `x & 3`, where `x` may go below zero | `x.to_i32() & 3`: QuakeC's bits are a signed number's |
| A byte from 128 up in a text that isn't UTF-8 there, such as a gold letter | `"\u{e091}"`: a character for private use, U+E000 and the byte, as FTEQW has it |
| `T_Damage`, `PutClientInServer` | `t_damage`, `put_client_in_server` |
| `match`, `loop`, `use`: names that mean something to Blood | `match_it`, `loop_it`, `use_it` |

Names become snake_case, except those of spawn functions, which a level looks up. Comments keep their places, less the boxes around them. Code that's been commented out is dropped.

A program that has no entities, such as [hello](../../examples/hello/hello.blood), only takes `mut engine: qc.Engine`.
