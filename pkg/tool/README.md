# tool

What our tools for the command line share: how one says that it can't go on, and how it reads and saves its files. All of bqtools has one version, which is here too.

```text
tool.VERSION                                      // what `--version` prints after a program's name
fail tool.about(path, "it has no light")          // a CliError, which ends a program
let status = try { run()? } catch { e => cli.report((move e).into_usage("bqvis")) }  // prints why. The status is 1
let bytes = tool.read(path)?                      // a file, or one in a PAK; if it can't be read, a CliError says why
let opened = tool.open_world(path)?               // a level, and its format
opened.write(opened.format, output, [])?          // over the old one, if `output` says nothing else
tool.save(path, bytes, sources)?                  // refuses to replace what the file is made from
tool.read_wishes(path, count) { why => say(why) } // the .texinfo.json file beside a level, or nothing if there's none
```

## Options of older tools

`tool.translate_options` translates the options of older level tools into those of [bqbsp](../../apps/bqbsp/README.md), [bqvis](../../apps/bqvis/README.md) and [bqlight](../../apps/bqlight/README.md), so that mappers' scripts and editor profiles go on working: they pass `-leaktest`, and not `--leaktest`.

```text
priv const OLD: [(str, tool.OldOption); 7] = [
    ("-add", .Is("--add")),                                // it's written like this now
    ("-leaktest", .Switch("--leaktest", "")),              // the same with `1` behind it, and nothing with `0` or `-1`
    ("-convert bp", .Is("--convert primitives")),          // an option that depends on what it's given
    ("-bounce", .Key("_bounce")),                          // `--world _bounce=3` for `-bounce 3`, and 1 without a number
    ("-tjunc", .Gone(1)),                                  // nobody needs it any more, nor the word after it
    ("-noclip", .Not("things collide with those trees")),  // it can't be had, and why
    ("-onlyents", .Done("nothing is left to do")),         // the tool says so and ends, with exit status 0
]

tool.translate_options(args, OLD)?                                // the command line in our own words, for `cli`
```

- **An old option only counts as `Gone` if the result is as good without it.** If the result would differ, it's refused, so nobody waits an hour for a level that isn't what they asked for.
- **An unknown option with one dash is refused too**, such as `-objexport`. It isn't taken for `-o` with a file called `bjexport`, since such a name has to have a dot or a slash in it.
- **A `Switch` can be turned off** as in ericw's tools, with `-transwater 0`, `-transwater -1` or `-notranswater`.
- **What all of ericw's tools have**, such as `-threads` and `-nopercent`, needn't be in the table.
