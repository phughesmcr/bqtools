# olden

Takes the options of older tools for those of ours. Mappers have scripts and editor profiles that they've used for years, and those pass `-leaktest` to a `qbsp`, not `--leaktest`. So [bqbsp](../../apps/bqbsp/README.md), [bqvis](../../apps/bqvis/README.md) and [bqlight](../../apps/bqlight/README.md) go through their command line with this first.

```text
priv const OLD: [(str, olden.Now); 5] = [
    ("-leaktest", .Is("--leaktest")),                      // it's written like this now
    ("-convert bp", .Is("--convert primitives")),          // an option that depends on what it's given
    ("-bounce", .Key("_bounce")),                          // `--world _bounce=3` for `-bounce 3`, and 1 without a number
    ("-tjunc", .Gone(1)),                                  // nobody needs it any more, nor the word after it
    ("-noclip", .Not("things collide with those trees")),  // it can't be had, and why
]

olden.translate(args, OLD)?                                // the command line in our own words, for `cli`
```

An old option only counts as `Gone` if the result is as good without it. What would make it another one, and isn't there, is refused, so nobody waits an hour for a level that isn't what they asked for. An option with one dash that nobody knows is refused too. What all of ericw's tools have, such as `-threads` and `-nopercent`, needn't be in the table.

[translate.blood](translate.blood) is all of it.
