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
The lock file pins Nixpkgs, including Python and Liberation Serif, and [verovio.nix](verovio.nix) pins the Verovio source and its bundled music fonts.

To render a working copy directly, run

```sh
nix run .#renderer -- It-Came-upon-the-Midnight-Clear.musicxml proof.pdf
```

Run `nix flake check` to render a second copy and compare it byte for byte with the default build.

## Engraving

[The renderer](render.py) is tailored to this arrangement’s four systems and four verses on one US Letter page.
It moves each pickup to the start of the next system in memory, leaving the bar structure in the source intact.
Verovio engraves the notes in Bravura and reserves space for the lyrics.
The renderer sets the verses as searchable text, shifting syllables just enough to leave room between words and for hyphens.
Keep the unique note IDs when editing the score so the renderer can match lyrics to noteheads.
