# olden

Takes the options of older tools for those of ours. Mappers have scripts and editor profiles that they've used for years, and those pass `-leaktest` to a `qbsp`, not `--leaktest`. So [bqbsp](../../apps/bqbsp/README.md), [bqvis](../../apps/bqvis/README.md) and [bqlight](../../apps/bqlight/README.md) go through their command line with this first.

```text
priv const OLD: [(str, olden.Now); 7] = [
    ("-add", .Is("--add")),                                // it's written like this now
    ("-leaktest", .Switch("--leaktest", "")),              // the same with `1` behind it, and nothing with `0` or `-1`
    ("-convert bp", .Is("--convert primitives")),          // an option that depends on what it's given
    ("-bounce", .Key("_bounce")),                          // `--world _bounce=3` for `-bounce 3`, and 1 without a number
    ("-tjunc", .Gone(1)),                                  // nobody needs it any more, nor the word after it
    ("-noclip", .Not("things collide with those trees")),  // it can't be had, and why
    ("-onlyents", .Done("nothing is left to do")),         // the tool says so and ends, with exit status 0
]

olden.translate(args, OLD)?                                // the command line in our own words, for `cli`
```

An old option only counts as `Gone` if the result is as good without it. What would make it another one, and isn't there, is refused, so nobody waits an hour for a level that isn't what they asked for. An option with one dash that nobody knows is refused too, such as `-objexport`: that isn't `-o` with a file called `bjexport`, since such a name has a dot or a slash in it.

ericw's tools have switches that can be on without being named, so those can be turned off as well, with `-transwater 0`, `-transwater -1` or `-notranswater`. A `Switch` says what's written for either. What all of ericw's tools have, such as `-threads` and `-nopercent`, needn't be in the table.

[translate.blood](translate.blood) is all of it.
