{ verovioSrc }:
final: prev:
let
  # Share one XML parser between Humlib and Verovio without changing
  # pugixml for unrelated packages using this overlay.
  pugixml = (final.pugixml.override { shared = true; }).overrideAttrs (old: {
    cmakeFlags =
      old.cmakeFlags
      ++ final.lib.optional (
        !final.stdenv.hostPlatform.isDarwin
      ) "-DCMAKE_CXX_FLAGS=-DPUGIXML_CHARCONV_FLOAT";
  });
in
{
  humlib = final.callPackage ./humlib/package.nix { inherit pugixml; };
  midifile = final.callPackage ./midifile/package.nix { };
  miniz-cpp = final.callPackage ./miniz-cpp/package.nix { };
  tuning-library = final.callPackage ./tuning-library/package.nix { };
  verovio = final.callPackage ./verovio/package.nix {
    src = verovioSrc;
    inherit pugixml;
  };

  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (pythonFinal: _: {
      verovio = pythonFinal.callPackage ./python-verovio/package.nix {
        inherit (final) verovio;
      };
    })
  ];

  render-hymn = final.callPackage ./render-hymn/package.nix { };
}
