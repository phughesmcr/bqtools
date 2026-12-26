# keyboard

Says where each letter is on the player's keyboard. A window tells what a key types, but a hand on `w`, `a`, `s` and `d` goes by the place: a French keyboard types `z`, `q`, `s` and `d` there, and a Russian one no Latin letters at all. With this, [bqwindow](../../apps/bqwindow/README.md) plays the same on each.

```rust
provide { keyboard.Live } {
    let layout = keyboard.System.layout()
    // On a French keyboard, this is 'w'.
    let place = keyboard.us_character(layout, 'z', false) ?? 'z'
}
```

`layout` has a `Key` for each of the 47 that type letters, digits and signs: what a US keyboard has in that place, and what it types here without Shift and with it. A key that waits for the next one, such as `^` in French, types nothing by itself, and has 0. Players can change their keyboard at any time, so ask again when the window gets back in front.

It's all Blood. [mac.blood](mac.blood) asks Carbon on a Mac. [x11.blood](x11.blood) asks the X server on Linux, or the one that Wayland desktops run for older programs, and needs libX11 and libxkbcommon. If the system doesn't tell, `layout` is empty, and a program goes on by what the keys type.

It was right for a British keyboard on a Mac, and for US, British, French and Russian ones on Xvfb. The first call on a Mac took 40 ms, and one on Xvfb less than 1 ms.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
