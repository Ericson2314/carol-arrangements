{
  description = "Engrave Christmas carols from MusicXML";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.verovio = {
    url = "github:Ericson2314/verovio/distribution-support";
    flake = false;
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      score = ./It-Came-upon-the-Midnight-Clear.musicxml;
      pdf = "It-Came-upon-the-Midnight-Clear.pdf";
      gabriel = ./unmodified/Gabriels-Message.musicxml;
      forEachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    in
    {
      formatter = forEachSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      overlays.default = import ./nix/overlay.nix {
        verovioSrc = inputs.verovio.outPath;
      };

      packages = forEachSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ self.overlays.default ];
          };
        in
        {
          inherit (pkgs)
            humlib
            midifile
            miniz-cpp
            tuning-library
            verovio
            ;
          python-verovio = pkgs.python3Packages.verovio;
          renderer = pkgs.render-hymn;
          gabriels-message = pkgs.runCommand "gabriels-message" { } ''
            mkdir -p "$out"
            ${pkgs.render-hymn}/bin/render-hymn ${gabriel} "$out/Gabriels-Message.pdf"
          '';
          default = pkgs.runCommand "it-came-upon-the-midnight-clear" { } ''
            mkdir -p "$out"
            ${pkgs.render-hymn}/bin/render-hymn ${score} "$out/${pdf}"
          '';
        }
      );

      checks = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (self.packages.${system})
            default
            gabriels-message
            renderer
            verovio
            ;
        in
        {
          inherit (verovio.tests) installed pkg-config;
          gabriels-message = pkgs.runCommand "check-gabriels-message" { } ''
            ${renderer}/bin/render-hymn ${gabriel} second.pdf
            cmp ${gabriels-message}/Gabriels-Message.pdf second.pdf
            touch "$out"
          '';
          formats =
            pkgs.runCommand "check-verovio-formats"
              {
                nativeBuildInputs = [
                  verovio.bin
                  pkgs.zip
                ];
              }
              ''
                cp ${score} score.musicxml
                mkdir META-INF
                cat > META-INF/container.xml <<'XML'
                <container><rootfiles>
                  <rootfile full-path="score.musicxml" media-type="application/vnd.recordare.musicxml+xml"/>
                </rootfiles></container>
                XML
                zip -q score.mxl META-INF/container.xml score.musicxml
                verovio --xml-id-seed 1 -o plain.svg score.musicxml
                verovio --xml-id-seed 1 -o compressed.svg score.mxl
                cmp plain.svg compressed.svg

                # Humlib prints detailed conversion diagnostics for this score.
                verovio -t humdrum -o score.krn score.musicxml 2>conversion.log
                grep -Fq '**kern' score.krn
                touch "$out"
              '';
          reproducible = pkgs.runCommand "check-hymn-pdf" { } ''
            ${renderer}/bin/render-hymn ${score} second.pdf
            cmp ${default}/${pdf} second.pdf
            touch "$out"
          '';
        }
      );
    };
}
