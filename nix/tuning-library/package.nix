{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "tuning-library";
  version = "1.0-unstable-2026-01-22";

  src = fetchFromGitHub {
    owner = "surge-synthesizer";
    repo = "tuning-library";
    rev = "6fa04a024dc9174eebba3b5703f2bbc5fa23fb9e";
    hash = "sha256-mABJDB0wJcy9sbTTBRdP8nHAMxq0zdnS+Op9aamxMrc=";
  };

  # Keep the initializers and explicit conversions from Verovio.
  patches = [ ./verovio-fixes.patch ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/include/tuning-library" include/*.h
    mkdir -p "$out/lib/pkgconfig"
    cat > "$out/lib/pkgconfig/tuning-library.pc" <<PC
    Name: tuning-library
    Description: Surge Synth Team tuning library
    Version: $version
    Cflags: -I$out/include/tuning-library
    PC
    runHook postInstall
  '';

  meta = {
    description = "Header-only library for musical tunings";
    homepage = "https://github.com/surge-synthesizer/tuning-library";
    license = lib.licenses.mit;
    pkgConfigModules = [ "tuning-library" ];
    platforms = lib.platforms.all;
  };
}
