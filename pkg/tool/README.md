# tool

What our tools for the command line share: how one says that it can't go on, and how it reads and saves its files. All of bqtools has one version, which is here too.

```text
tool.VERSION                                      // what `--version` prints after a program's name
fail tool.about(path, "it has no light")          // a CliError, which ends a program
let status = try { run()? } catch { e => cli.report((move e).into_usage("bqvis")) }  // prints why. The status is 1
let bytes = tool.read(path)?                      // a file, or one in a PAK; if it can't be read, a CliError says why
tool.save(path, bytes, sources)?                  // refuses to replace what the file is made from
fail tool.Unfit { why: "it has no light" }        // for code that doesn't know which file it has. `e.about(path)` adds it
tool.line("bqvis", text)                          // a line for the terminal, without any codes that would steer it
```

[mapping](../mapping/README.md) has what only the tools for levels share.
