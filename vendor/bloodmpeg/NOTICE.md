# bloodmpeg's Vorbis decoder, copied

These files come from [bloodmpeg](https://github.com/HarjjotSinghh/bloodmpeg) (commit 38cc661), by Harjot Singh Rana, under the MIT licence in [LICENSE](LICENSE). bloodmpeg is a whole program for sound and video, and can't be had as a package, so what [vorbis](../../pkg/vorbis/README.md) needs of it is copied here.

- `vorbis/` is the decoder from `vorbis/src/`, whole files with their tests. `ogg.blood` is left out, because our own package reads the pages.
- `aacfilter/` has the transform that the decoder shares with bloodmpeg's AAC decoder, from `aacfilter/src/`: `cosine.blood` and `transform.blood`, whole files, and the test of the first. Of `aacfilter.blood` only the function `zeros` is here. The rest of that folder is left out.

Changes:

- `namespace vorbis` and `namespace aacfilter` are both `namespace bloodmpeg`, so `aacfilter.Cosine` is `Cosine`.
- `vorbis/frames.blood` is new, and not by bloodmpeg's author. It says how long the block in a packet is without decoding it, which takes a look at private parts of the decoder.

To move to a newer bloodmpeg, copy the files again and make the first change once more. Then run `blood test bloodmpeg` and `blood test vorbis`.
