# olden

Translates the options of older level tools into those of [bqbsp](../../apps/bqbsp/README.md), [bqvis](../../apps/bqvis/README.md) and [bqlight](../../apps/bqlight/README.md), so that mappers' scripts and editor profiles go on working: they pass `-leaktest`, and not `--leaktest`.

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

- **An old option only counts as `Gone` if the result is as good without it.** If the result would differ, it's refused, so nobody waits an hour for a level that isn't what they asked for.
- **An unknown option with one dash is refused too**, such as `-objexport`. It isn't taken for `-o` with a file called `bjexport`, since such a name has to have a dot or a slash in it.
- **A `Switch` can be turned off** as in ericw's tools, with `-transwater 0`, `-transwater -1` or `-notranswater`.
- **What all of ericw's tools have**, such as `-threads` and `-nopercent`, needn't be in the table.
