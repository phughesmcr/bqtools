# bloodmpeg's MP3 decoder, copied

These files come from [bloodmpeg](https://github.com/HarjjotSinghh/bloodmpeg) (commit 38cc661), by Harjot Singh Rana, under the MIT licence in [LICENSE](LICENSE). bloodmpeg is a whole program for sound and video, and can't be had as a package, so what [mp3](../../pkg/mp3/README.md) needs of it is copied here. Its Vorbis decoder is in [bloodmpeg](../bloodmpeg/NOTICE.md).

They are the whole of `mp3dec/src/`, with its tests. `window.blood` is a part of `mp2dec/src/bank.blood`: the table `WINDOW` and the function `window_new`, which the decoder shares with the one for Layer I and II. The rest of `mp2dec` is left out.

Changes:

- `window.blood` says `namespace mp3dec` in place of `mp2dec`, and nothing in it is `pub`. `synth.blood` calls `window_new` without the name of the other package.

To move to a newer bloodmpeg, copy the files again and make this change once more. Then run `blood test mp3dec` and `blood test mp3`.
