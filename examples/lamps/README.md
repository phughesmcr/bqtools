# Lamps

A light switch, in QuakeC and in the Blood that [bqcc](../../docs/reference/translating.md) makes of it. The commands here are for the repository's root.

## The switch

Everything in a Quake level is an *entity*: players, monsters, doors, lamps. They all have the same fields. To do something later, an entity puts a function in its `think` field and a time in `nextthink`, and the engine calls it then.

`self` is a global variable, which the engine sets to the entity whose turn it is. `find` returns the next entity with a given name, or `world`, which counts as false, when there are no more. From [lamps.qc](lamps.qc):

```c
// Lights every lamp that this switch is wired to.
void() switch_use =
{
	local entity lamp;

	lamp = find (world, targetname, self.target);
	while (lamp)
	{
		if (!lamp.state)
		{
			lamp.state = TRUE;
			lamp.think = lamp_flicker;
			lamp.nextthink = time + 1 + random ();
		}
		lamp = find (lamp, targetname, self.target);
	}
	sound (self, CHAN_VOICE, "switches/on.wav", 1, ATTN_NORM);
};
```

`bqcc --emit=blood` writes [this](lamps.blood), comment included:

```rust
/// Lights every lamp that this switch is wired to.
priv fn switch_use(mut w: World, me: qc.Entity, _other: qc.Entity) {
    let lamp = w.find(qc.WORLD) { e => w.ents[e].targetname == w.ents[me].target }
    while lamp != qc.WORLD {
        if !w.ents[lamp].state {
            w.ents[lamp].state = true
            w.ents[lamp].think = .Some(lamp_flicker)
            w.ents[lamp].nextthink = w.engine.time + 1.0 + w.engine.random()
        }
        lamp = w.find(lamp) { e => w.ents[e].targetname == w.ents[me].target }
    }
    w.engine.sound(me, "switches/on.wav")
}
```

- `self` isn't a global any more. The entity and the world are parameters, and `mut` says that the function changes the world.
- QuakeC has no booleans, so `state` was a `float`. The translator saw that the program only uses it as true or false, and made it a `bool`.
- `think` is an `Option` of a function, where QuakeC has a function that may be missing.
- `find` took the name of a field. Now it takes a closure.

## Test it

What comes out is an ordinary Blood package, which runs without Quake. [Its test](lamps_tests.blood) wires a switch to two lamps out of three, and lets 1.6 seconds go by:

```bash
blood test examples/lamps
```

## There and back

```bash
blood run bqcc.main -- --emit=qc examples/lamps/*.blood -o /tmp/lamps.qc
blood run bqcc.main -- --emit=blood /tmp/lamps.qc -o /tmp/lamps-again
```

In the QuakeC, the world and the entity are globals again, and `state` is a `float`. Comments don't come along.

The second command makes the same functions as in [lamps.blood](lamps.blood), less the comments, which [a test](../../pkg/qc2b/round_trip_tests.blood) checks. `state` is even a `bool` again. `Edict` and `World` are in one file with the functions, and `Edict` has its fields in another order.
