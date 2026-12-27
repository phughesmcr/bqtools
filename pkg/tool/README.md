# tool

What our tools for the command line share: how one says that it can't go on, and how it reads and saves its files. All of bqtools has one version, which is here too.

```text
tool.VERSION                                      // what `--version` prints after a program's name
fail tool.about(path, "it has no light")          // a CliError: `main` prints its `why` and ends with 1
let bytes = tool.read(path)?                      // a file, or one in a PAK; if it can't be read, a CliError says why
let (level, format) = tool.read_level(path)?
tool.save(path, bytes, sources)?                  // refuses to replace what the file is made from
tool.read_wishes(path, count)?                    // the .texinfo.json file beside a level, or nothing if there's none
```
