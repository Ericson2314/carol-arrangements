{
  description = "Engrave It Came upon the Midnight Clear from MusicXML";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      score = ./It-Came-upon-the-Midnight-Clear.musicxml;
      pdf = "It-Came-upon-the-Midnight-Clear.pdf";
      forEachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          verovio = pkgs.callPackage ./verovio.nix { };
          python-verovio = pkgs.python3Packages.callPackage ./python-verovio.nix { inherit verovio; };
          python = pkgs.python3.withPackages (ps: [
            ps.cairosvg
            ps.lxml
            ps.pymupdf
            ps.reportlab
            python-verovio
          ]);
          font = "${pkgs.liberation_ttf}/share/fonts/truetype/LiberationSerif-Regular.ttf";
          renderer = pkgs.writeShellScriptBin "render-hymn" ''
            # Use ReportLab's invariant timestamp in both nix build and nix run.
            unset SOURCE_DATE_EPOCH
            exec ${python}/bin/python3 -I ${./render.py} --font ${font} "$@"
          '';
        in
        {
          inherit renderer verovio python-verovio;
          default = pkgs.runCommand "it-came-upon-the-midnight-clear" { } ''
            mkdir -p "$out"
            ${renderer}/bin/render-hymn ${score} "$out/${pdf}"
          '';
        }
      );

      checks = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (self.packages.${system}) default renderer;
        in
        {
          reproducible = pkgs.runCommand "check-hymn-pdf" { } ''
            ${renderer}/bin/render-hymn ${score} second.pdf
            cmp ${default}/${pdf} second.pdf
            touch "$out"
          '';
        }
      );
    };
}
