# loader

Finds functions of the system's libraries while a program runs. So nobody needs those libraries to build it, and it still starts where they're missing.

```text
let server = loader.open("libX11.so.6")?      // fails with loader.Missing if it isn't there
let close = server.find("XCloseDisplay")?     // where the function lies
```

It only says where. To call the function, a package declares it with `@indirect` and holds `std.Unsafe`, as [keyboard](../keyboard/x11.blood), [mouse](../mouse/x11.blood), [speaker](../speaker/alsa.blood) and [gles](../gles/library.blood) do. A library stays open until the program ends.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
