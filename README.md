# It Came upon the Midnight Clear

Words by Edmund H. Sears, music by Richard Storrs Willis, arranged by John Ericson.

The engraving is all vibe-coded.
The arranging is all me.

Edit [the MusicXML score](It-Came-upon-the-Midnight-Clear.musicxml) to change the notes, lyrics, or credits.
The PDF is generated from that file.

## Build the score

With Nix flakes enabled, run

```sh
nix build
```

Open `result/It-Came-upon-the-Midnight-Clear.pdf`.
The first build compiles Verovio from source.
The lock file pins Nixpkgs, including Python and Liberation Serif.

To render a working copy directly, run

```sh
nix run .#renderer -- It-Came-upon-the-Midnight-Clear.musicxml proof.pdf
```

Run `nix flake check` to render a second copy and compare it byte for byte with the default build.

## Verovio packages

- `nix build .#verovio` builds the [C++ shared library](verovio.nix), headers, pkg-config file, and music fonts.
- `nix build .#python-verovio` builds the [Python bindings](python-verovio.nix) against that library.

Both packages use the source pinned in [verovio.nix](verovio.nix).
The Python extension links to `libverovio` dynamically and shares its fonts, so rebuilding the bindings alone does not recompile the engraving engine.

## Engraving

[The renderer](render.py) is tailored to this arrangement’s four systems and four verses on one US Letter page.
It moves each pickup to the start of the next system in memory, leaving the bar structure in the source intact.
Verovio engraves the notes in Bravura and reserves space for the lyrics.
The renderer sets the verses as searchable text, shifting syllables just enough to leave room between words and for hyphens.
Keep the unique note IDs when editing the score so the renderer can match lyrics to noteheads.
