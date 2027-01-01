[All pages](../README.md) / Developing

# How the renderer uses SIMD

This page goes through the code in [render](../../pkg/render/README.md) that colours a wall, and the x86-64 instructions that Blood compiles it to. It assumes that you can read a little assembly. You don't need to know Quake.

A picture of 1280 by 720 has 921,600 pixels. Drawing [a hall with 768 lit squares](../../bench/benches_tests.blood) takes one core of a Ryzen 9900X 3.6 ms, or 22 cycles a pixel. That includes the depth test, the division for the perspective, the texel and a blend of four light samples, for every pixel. None of the code needs `std.Unsafe`.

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
vcvtsd2ss    %xmm0,%xmm0,%xmm1        # the first, as an f32
vbroadcastss %xmm1,%ymm1              # eight times
vaddps       0x5c0(%rsp),%ymm1,%ymm1  # and the way to each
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
let at = std.simd.u32x8.to_array(places)
std.simd.u32x8.from_array([
    texels[at[0].to_u64()], texels[at[1].to_u64()], texels[at[2].to_u64()], texels[at[3].to_u64()]
    texels[at[4].to_u64()], texels[at[5].to_u64()], texels[at[6].to_u64()], texels[at[7].to_u64()]
])
```

Each texel is somewhere else in memory, and `std.simd` of Blood 0.0.30 has no gather, so this part isn't SIMD. Each place is taken out of its register and compared. This is the second one:

```asm
vpextrd $0x1,%xmm10,%r15d     # the second place
cmp     %r15,%rdx             # is it in the texture?
jbe     7ed7e7                # if not, stop the program
```

That's the bounds check. `texels` is a slice of this one texture, so its length stays in a register. Then the texels go straight into two registers of four, which become one of eight:

```asm
vmovd       (%rdx,%r15,4),%xmm1            # the first texel
vpinsrd     $0x1,(%rdx,%rcx,4),%xmm1,%xmm1 # the second, beside it
vpinsrd     $0x2,(%rdx,%r8,4),%xmm1,%xmm1
vpinsrd     $0x3,(%rdx,%rax,4),%xmm1,%xmm1
vinserti128 $0x1,%xmm0,%ymm1,%ymm10        # and the other four
```

We had a loop here that filled an array. The compiler wrote each texel to memory and loaded all eight from there, and such a load has to wait until the last one is written. So it's worth naming all eight.

## Light

A level has a sample of the light every 16 texels, and a pixel gets a blend of the four around it. Close to a wall, all eight are between the same four, and further away they're spread over a few times four. So [the loop](../../pkg/render/light/light.blood) takes the first pixel that has no light yet, and does all that are between the same samples with it:

```rust
let rest = std.simd.boolx8.bitmask(patch.shows)
while rest != 0 {
    let place = std.simd.u32x8.lane(places, rest.trailing_zeros().to_u64())
    let here = places == wholes(place)
    ...
    rest &= ~std.simd.boolx8.bitmask(here)
}
```

`rest` is a number with a bit for each pixel. To go on to the next samples takes three instructions: `vmovmskps` makes bits of `here`, `andn` takes them out of `rest`, and `jne` goes back if any are left.

## Multiplying the colour by the light

Red, green and blue are bytes, and the light is a fraction. To multiply them, a byte has to become an `f32`, and the product a byte again:

```rust
priv const WHOLE: f32 = 8388608.0

priv fn from_whole(whole: simd<u32, 8>) -> simd<f32, 8> {
    std.simd.f32x8.from_bits(whole | wholes(0x4b00_0000)) - eights(WHOLE)
}
```

From 2²³ on, an `f32` has no digits behind the point, and its lowest bits count in ones. So a whole number that's put into the lowest bits of 2²³ makes that much more than 2²³, and taking 2²³ away leaves the number. Adding 2²³ does the reverse, and rounds to the nearest. These are the reds of eight pixels, from the texels in `%ymm10` to what goes into the picture, without a line that only loads a constant:

```asm
vpand  %ymm10,%ymm15,%ymm0    # the lowest byte of each
vpor   %ymm5,%ymm0,%ymm0      # in the lowest bits of 2^23
vaddps %ymm6,%ymm0,%ymm0      # - 2^23: now it's a number
vaddps %ymm7,%ymm11,%ymm1     # the light, and what the texel shines by itself
vmulps %ymm1,%ymm0,%ymm0      # one times the other
vminps %ymm14,%ymm0,%ymm0     # no more than 255
vaddps %ymm0,%ymm13,%ymm0     # + 2^23: now it's in the lowest bits again
vandps %ymm4,%ymm0,%ymm0      # without the rest of 2^23
```

That's eight instructions for the reds of eight pixels.

## The closure for each kind of surface

What a wall shows is a closure that the loop gets:

```rust
let light = r.light.laid(grid)
r.plan.fill(n, band, mut to) { patch =>
    let (s, t) = laid.surface.texels(patch)
    light.eight_at(patch, s, t).on(laid.eight_at(patch, s, t), alone)
}
```

It costs no call. `colour: Patch -> simd<u32, 8> from { colour }` says that the closure may use what's around it, `@inline` has the loop copied to each kind of surface, and the closure ends up in the middle of it. The function for walls is 5.8 KB, and its loop calls one other: the one for glass, which is apart so that walls keep the registers.

`laid` and `light` hold what's the same for the whole wall, such as 1 divided by the width of its texture, and the slice with its samples of the light. The compiler hadn't moved all of that out of the loop by itself.

## Speed

Written for one pixel at a time, with the same plan and the same picture, give or take the rounding, the hall takes 11.2 ms. So the version with eights is 3.1 times as fast. It can't be eight times as fast, as the texels are still fetched one by one, and much of the time goes into finding out which wall is where.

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

The listings here are from Blood 0.0.30 on Linux. They leave out instructions in between that belong to other lines of the source. On a Mac the same source becomes instructions for four numbers, two for each eight.
