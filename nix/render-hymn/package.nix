{
  writeShellScriptBin,
  python3,
  liberation_ttf,
}:
let
  python = python3.withPackages (ps: [
    ps.cairosvg
    ps.lxml
    ps.pymupdf
    ps.reportlab
    ps.verovio
  ]);
  fonts = "${liberation_ttf}/share/fonts/truetype";
in
writeShellScriptBin "render-hymn" ''
  # Use ReportLab's invariant timestamp in both nix build and nix run.
  unset SOURCE_DATE_EPOCH
  exec ${python}/bin/python3 -I ${./render.py} \
    --font ${fonts}/LiberationSerif-Regular.ttf \
    --italic ${fonts}/LiberationSerif-Italic.ttf "$@"
''
