{
  lib,
  stdenv,
  humlib,
  midifile,
  miniz-cpp,
  pugixml,
  tuning-library,
  zlib,
  src,
  cmake,
  ninja,
  pkg-config,
  freetype,
  glib,
  libsysprof-capture,
  pcre2,
  harfbuzz,
  woff2,
  nlohmann_json,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "verovio";
  version = "7.0.0-dev.20261224";

  inherit src;
  outputs = [
    "out"
    "dev"
    "bin"
  ];
  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    patchShebangs tools/get_git_commit.sh
    # Catch accidental use or installation of any bundled dependency.
    rm -r external include/hum src/hum
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];
  # CMake also queries static pkg-config metadata for HarfBuzz and GLib.
  buildInputs = [
    zlib
    miniz-cpp
    harfbuzz
    woff2
    freetype
    glib
    libsysprof-capture
    pcre2
  ];
  propagatedBuildInputs = [
    pugixml
    humlib
    midifile
    tuning-library
    nlohmann_json
  ];

  cmakeDir = "../cmake";
  cmakeFlags = [
    (lib.cmakeBool "BUILD_AS_LIBRARY" true)
    (lib.cmakeBool "BUILD_SHARED_LIBS" true)
    (lib.cmakeBool "BUILD_CLI" true)
    (lib.cmakeBool "USE_SYSTEM_HARFBUZZ" true)
    (lib.cmakeBool "USE_SYSTEM_WOFF2" true)
    (lib.cmakeBool "USE_SYSTEM_PUGIXML" true)
    (lib.cmakeBool "USE_SYSTEM_JSON" true)
    (lib.cmakeBool "USE_SYSTEM_HUMLIB" true)
    (lib.cmakeBool "USE_SYSTEM_MIDIFILE" true)
    (lib.cmakeBool "USE_SYSTEM_MINIZ_CPP" true)
    (lib.cmakeBool "USE_SYSTEM_TUNING_LIBRARY" true)
    (lib.cmakeBool "USE_SYSTEM_ZLIB" true)
  ];

  passthru.tests = {
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    installed = stdenv.mkDerivation {
      name = "verovio-installed-test";
      inherit (finalAttrs) src;
      nativeBuildInputs = [
        pkg-config
        finalAttrs.finalPackage.bin
      ];
      buildInputs = [ finalAttrs.finalPackage ];
      strictDeps = true;
      dontConfigure = true;
      dontBuild = true;
      installPhase = ''
        sh doc/installed-library-test.sh
        touch "$out"
      '';
    };
  };

  meta = {
    description = "Music engraving library and command-line tool for MEI and MusicXML";
    homepage = "https://www.verovio.org/";
    license = lib.licenses.lgpl3Only;
    maintainers = [ lib.maintainers.ericson2314 ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "verovio";
    pkgConfigModules = [ "verovio" ];
  };
})
