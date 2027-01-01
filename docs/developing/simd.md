[All pages](../README.md) / Developing

# How the renderer uses SIMD

This page goes through the code in [render](../../pkg/render/README.md) that colours a wall, and the x86-64 instructions that Blood compiles it to. It assumes that you can read a little assembly. You don't need to know Quake.

A picture of 1280 by 720 has 921,600 pixels. Drawing [a hall with 768 lit squares](../../bench/benches_tests.blood) takes one core of a Ryzen 9900X 4.4 ms, or 27 cycles a pixel. That includes the depth test, the division for the perspective, the texel and a blend of four light samples, for every pixel. None of the code needs `std.Unsafe`.

## The type `Eight`

Since 2013, most processors for PCs have registers with room for eight numbers of 32 bits, and multiply eight pairs in the time of one. In Blood such a register is a type, `simd<f32, 8>`, and `a * b` is the instruction. So a picture isn't made of pixels here, but of [eights](../../pkg/render/pixels/eights.blood):

```rust
@derive(Copy)
pub struct Eight {
    /// Red in the lowest byte, then green, blue and 255.
    pub colours: simd<u32, 8>
    /// 1 divided by how far ahead of the eye its surface is, or 0 where there's nothing.
    pub nearness: simd<f32, 8>
}
```

One is 64 bytes, as much as a processor fetches from memory at once.

## Finding the visible pixels

[fill.blood](../../pkg/render/pixels/fill.blood) has one loop for walls, skins, liquids and the sky. For each eight it starts like this:

```rust
let near = nearness.eight(x, y)
let shows = covered.lanes(i * EIGHT) & (if is_in { near >= before.nearness } else { near > before.nearness })
if !std.simd.boolx8.any(shows) { continue }
```

`shows` has a yes or a no for each pixel: it's between the wall's edges, and nothing nearer is there yet. There's no branch for each pixel. The others are worked out too, and a mask drops them at the end.

The nearness, 1 divided by the distance, grows evenly over the picture. So `Slope.eight` works out the first of the eight with all digits of an `f64`, and adds the way from there to each:

```rust
eights(s.at(x, y).to_f32()) + eights(s.across.to_f32()) * columns()
```

```asm
vcvtsd2ss    %xmm0,%xmm0,%xmm0        # the first, as an f32
vbroadcastss %xmm0,%ymm0              # eight times
vaddps       0x4e0(%rsp),%ymm0,%ymm1  # and the way to each
```

The multiplication has the same result for every eight of a wall, so the compiler moved it out of the loop.

## Texture coordinates

```rust
pub fn Surface.texels(s: Surface, p: Patch) -> (simd<f32, 8>, simd<f32, 8>) {
    let ahead = eights(1.0) / p.nearness
    (s.s.eight(p.x, p.y) * ahead, s.t.eight(p.x, p.y) * ahead)
}
```

This is the division that makes a wall look as if it went away from you. In 1996 it was too slow for each pixel, so Quake did it for one in eight and guessed those between. Here one `vdivps` does it for all eight.

## Loading the texels

```rust
let places = std.simd.u32x8.to_array(scaled(down, mip.height) * wholes(mip.width) + columns)
let own = textures.texels.view_of()[mip.start..mip.start + mip.count()]
let texels = [HOLE; 8]
for i in 0..EIGHT { texels[i] = own[places[i].to_u64()] }
```

Each texel is somewhere else in memory, and `std.simd` of Blood 0.0.30 has no gather, so this part isn't SIMD. The compiler writes the loop out, so this is there eight times:

```asm
vpextrd $0x1,%xmm8,%esi       # the second place
cmp     %rsi,%rdx             # is it in the texture?
jbe     6d464b                # if not, stop the program
mov     (%rax,%rsi,4),%ecx    # the texel
mov     %ecx,0x24(%rsp)
```

The second and the third line are the bounds check. `own` is a slice of this one texture, so its length stays in a register.

## Light

A level has a sample of the light every 16 texels, and a pixel gets a blend of the four around it. Close to a wall, all eight are between the same four, and further away they're spread over a few times four. So [the loop](../../pkg/render/light/light.blood) takes the first pixel that has no light yet, and does all that are between the same samples with it:

```rust
while std.simd.boolx8.any(rest) {
    let place = std.simd.u32x8.lane(places, std.simd.boolx8.bitmask(rest).trailing_zeros().to_u64())
    let here = places == wholes(place)
    ...
    rest &= places != wholes(place)
}
```

## Multiplying the colour by the light

Red, green and blue are bytes, and the light is a fraction. To multiply them, a byte has to become an `f32`, and the product a byte again:

```rust
priv const WHOLE: f32 = 8388608.0

priv fn from_whole(whole: simd<u32, 8>) -> simd<f32, 8> {
    std.simd.f32x8.from_bits(whole | wholes(0x4b00_0000)) - eights(WHOLE)
}
```

From 2²³ on, an `f32` has no digits behind the point, and its lowest bits count in ones. So a whole number that's put into the lowest bits of 2²³ makes that much more than 2²³, and taking 2²³ away leaves the number. Adding 2²³ does the reverse, and rounds to the nearest. These are the reds of eight pixels, from the texels in `%ymm8` to what goes into the picture, without two lines that only load a constant:

```asm
vpand  %ymm4,%ymm8,%ymm0      # the lowest byte of each
vpor   %ymm0,%ymm12,%ymm0     # in the lowest bits of 2^23
vaddps %ymm0,%ymm11,%ymm0     # - 2^23: now it's a number
vaddps %ymm7,%ymm9,%ymm1      # the light, and what the texel shines by itself
vmulps %ymm1,%ymm0,%ymm0      # one times the other
vminps %ymm5,%ymm0,%ymm0      # no more than 255
vaddps %ymm0,%ymm10,%ymm0     # + 2^23: now it's in the lowest bits again
vandps %ymm0,%ymm13,%ymm0     # without the rest of 2^23
```

That's eight instructions for the reds of eight pixels.

## The closure for each kind of surface

What a wall shows is a closure that the loop gets:

```rust
r.plan.fill(n, band, mut to) { patch =>
    let (s, t) = laid.surface.texels(patch)
    r.light.eight_at(grid, patch, s, t).on(laid.eight_at(patch, s, t), alone)
}
```

It costs no call. `colour: Patch -> simd<u32, 8> from { colour }` says that the closure may use what's around it, `@inline` has the loop copied to each kind of surface, and the closure ends up in the middle of it. The function for walls is 5.3 KB, and its loop calls one other: the one for glass, which is apart so that walls keep the registers.

## Speed

Written for one pixel at a time, with the same plan and the same picture, the hall takes 11.2 ms, so the version with eights is 2.6 times as fast. It can't be eight times as fast, as the texels are still fetched one by one, and much of the time goes into finding out which wall is where.

## Tests

The tests have [a second renderer](../../pkg/render/testing/rays_tests.blood) that is slow and simple. It follows a ray from the eye through a pixel, one at a time and in `f64`, and sees what it hits. It makes up levels, lights and views, and [every pixel](../../pkg/render/renderer_tests.blood) has to show what its ray found, give or take the rounding.

## See the assembly

These two commands build a program and print the function for walls:

```bash
blood build bqagent.main --symbols -o bqagent
```

```bash
objdump -d --no-show-raw-insn bqagent | awk '/^[0-9a-f]+ <.*render\.fill_wall\$/ {on = 1} /^$/ {on = 0} on'
```

The listings here are from Blood 0.0.29 on Linux. On a Mac the same source becomes instructions for four numbers, two for each eight.
