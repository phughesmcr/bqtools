[All pages](../README.md) / Reference

# Classes and properties in QuakeC

How bqcc takes `class` and `accessor`, which `fteqcc` added to [QuakeC](quakec.md). Any engine runs both.

## Classes

```c
class Mover {
    float speed;
    void() Mover = { speed = 100; };
    virtual void(vector to) go = { … };
};
class Door : Mover {
    virtual void(vector to) go;
};
void(vector to) Door::go = { this.speed *= 2; super::go(to); };

void() func_door = { Door d = spawn(self, Door, speed: 50); d.go('0 0 64'); };
```

Something of a class is an entity, which `class Mover : entity` can say too, with fields that only its class and those after it know. Its functions find it as `this`, and as `self`, which is what it was again when they return. `spawn(Door)` makes a new one and `spawn(e, Door)` makes `e` one. Then it sets the fields that have a name and a `:`, sets `classname`, and runs what's named like each class, from `Door` up to `Mover`. A level's entity with the `classname` `Door` is one as well: `bqcc` adds a `spawnfunc_Door` if there's none.

A `virtual` function is that of the entity's own class, and any other that of the variable's. `static` is for a variable or a function that belongs to the class and to no entity, as in `Door::count`.

`fteqcc` differs here:

- A local comes before a field of its name, as in C++. In `fteqcc` the field does.
- Fields of classes that have nothing to do with each other have places of their own in an entity. In `fteqcc` they share theirs, so an entity that's made another class finds the old one's values, and a wrong cast spoils others.
- A class can't be defined twice.
- A type that a function gives back needs no brackets: `Door next();`. But `Door();` in the class `Door` is what a new one runs.

## Properties

```c
accessor buffer : float {
    get float length = buf_getsize;
    get string[float i] = bufstr_get;
    set string[float i] = { bufstr_set(this, i, value); };
    inline get string last = { return this[this.length - 1]; };
};
void(buffer b) show = { if (b.length) print(b[0], b.last); };
```

`b.length` calls `buf_getsize(b)`, and `b[0]` calls `bufstr_get(b, 0)`. A body has the names `this`, and `value` for what's set. With `set&` it can change `this`, as in `inline set& float low = { this = this - this % 256 + value; };`. In `bqcc` a property can have properties of its own, such as `b[0].length`, 32 deep. `b.length += 1` is refused: write both halves.
