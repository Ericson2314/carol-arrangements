# Carol arrangements

## It Came upon the Midnight Clear

Words by Edmund H. Sears, music by Richard Storrs Willis, arranged by John Ericson.

[Download the score (PDF)](https://raw.githubusercontent.com/Ericson2314/carol-arrangements/output/It-Came-upon-the-Midnight-Clear.pdf)

The engraving is all vibe-coded.
The arranging is all me.

Edit [the MusicXML score](It-Came-upon-the-Midnight-Clear.musicxml) to change the notes, lyrics, or credits.
The PDF is generated from that file.

## Gabriel’s Message

The [MusicXML transcription](unmodified/Gabriels-Message.musicxml) follows hymn 265 in *The Hymnal 1982*.
It uses the traditional Basque tune, Sabine Baring-Gould’s English paraphrase and Edgar Pettman’s harmony.

The bilingual proof pairs four English verses (EN) with the eight Basque stanzas (EU) of *Birjina gaztetto bat zegoen* from [the lyric sheet](https://widarkoor.nl/wp-content/uploads/2023/09/Gabriels-message-tekstblad.pdf#page=2).
The Basque syllable placement is provisional, especially over the English *Gloria*.

Build it with `nix build .#gabriels-message` and open `result/Gabriels-Message.pdf`.

## Build the default score

With Nix flakes enabled, run

```sh
nix build
```

Open `result/It-Came-upon-the-Midnight-Clear.pdf`.
The first build compiles Verovio from source.
The lock file pins Nixpkgs and the Verovio source from the `distribution-support` branch.

To render a working copy directly, run

```sh
nix run .#renderer -- It-Came-upon-the-Midnight-Clear.musicxml proof.pdf
```

For a new score, use Verovio’s automatic layout before tailoring the engraving.
This keeps the score’s lyrics and allows multiple pages.

```sh
nix run .#renderer -- --proof score.musicxml proof.pdf
```

Run `nix flake check` to compare two PDF builds byte for byte, test the installed library and CLI,
compare plain and compressed MusicXML engraving, and check Humdrum export.
Run `nix fmt` to format the Nix files with nixfmt.

## Verovio packages

- `nix build '.#verovio^*'` builds the [C++ shared library](nix/verovio/package.nix), CLI, headers, pkg-config file, and music fonts.
- `nix build .#python-verovio` builds the [Python bindings](nix/python-verovio/package.nix) against that library.
- `nix build .#humlib .#midifile .#tuning-library .#miniz-cpp` builds the [local dependency packages](nix/).

Both Verovio packages use the same source input. Run `nix flake update verovio` to advance its pin,
or `nix build --override-input verovio ../verovio` to test a sibling checkout.
The Python extension links to `libverovio` dynamically and shares its fonts, so rebuilding the bindings alone does not recompile the engraving engine.

The native build removes the embedded libraries before configuring CMake.
Humlib, Midifile and Tuning Library use upstream snapshots with Verovio's fixes.
The original miniz-cpp wrapper uses Nixpkgs' miniz in place of its embedded C implementation.
Verovio uses zlib's CRC-32 for deterministic XML IDs.

To reuse the packages, add this flake's `overlays.default` to your Nixpkgs import.
It provides `pkgs.verovio`, `pkgs.python3Packages.verovio`, `pkgs.render-hymn`
and the four local dependencies. The score PDF is the flake's default output
and stays outside the overlay.

## Engraving

[The renderer](nix/render-hymn/render.py) sets four systems on one US Letter page for *It Came upon the Midnight Clear* and two pages for the bilingual *Gabriel’s Message*.
It moves each pickup to the start of the next system in memory, leaving the bar structure in the source intact.
Verovio engraves the notes in Bravura and reserves space for the lyrics.
The renderer sets the verses as searchable text, shifting syllables just enough to leave room between words and for hyphens.
Keep the unique note IDs when editing the score so the renderer can match lyrics to noteheads.
