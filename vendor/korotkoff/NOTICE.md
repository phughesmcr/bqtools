# korotkoff's decoders for music, copied

These files come from [korotkoff](https://github.com/sithtoast/korotkoff) (commit f8dd39e, version 0.2.0), by William Holt, under the MIT licence in [LICENSE](LICENSE). korotkoff decodes more than a game's music, and some of that is under a licence that doesn't fit ours, so only the decoders for MP3, Vorbis, FLAC and Opus are here, from `src/`.

- `pcm.blood`, `bits.blood` and `tags.blood` are for all of them.
- `mp3_frame.blood` and `mp3_tables.blood` decode one frame of MP3. `mp3.blood`, which finds the frames in a file, is left out.
- `vorbis.blood`, `vorbis_setup.blood` and `vorbis_block.blood` are for Vorbis, and `flac.blood` is for FLAC. `ogg.blood` is only here because `vorbis.blood` names it.
- `opus.blood` and the files whose names start with `opus_` are for Opus. `opus_file.blood`, which reads Ogg files, is left out.
- Everything for AAC, AC-3, E-AC-3, MP2 and WAV is left out, and so are the programs in `examples/`.

Parts of it come from others:

- `opus_tables.blood` has tables from the reference decoder in [RFC 6716](https://www.rfc-editor.org/rfc/rfc6716), and `opus_voice.blood`, `opus_fill.blood`, `opus_share.blood`, `opus_bands.blood`, `opus_music.blood` and `opus_guess.blood` are written after its code. They come under its licence too, which is in [LICENSE-OPUS](LICENSE-OPUS).
- `mp3_frame.blood` follows [minimp3](https://github.com/lieff/minimp3), and `mp3_tables.blood` has its tables. It's in the public domain under CC0 1.0, and asks for no notice.

The decoders are as they were, to the last byte. These files aren't:

- `mp3_place.blood` is new, and not by korotkoff's author. It reads the header of a frame, which is private there.
- `flac_place.blood` is new, and not by korotkoff's author. It says where a frame belongs, by its header, which is private there too.
- `vorbis_size.blood` is new, and not by korotkoff's author. It says how long the block in a packet is without decoding it, which takes a look at private parts of the decoder.
- `korotkoff_tests.blood` has only the tests of what's here. The one for MP3 decodes the frames by itself, because it used `mp3.blood`.
- `opus_tests.blood` is without its last test, which needs `opus_file.blood`.

To move to a newer korotkoff, copy its files over these and leave out the same tests. Then run `blood test korotkoff` and `blood test music`.
