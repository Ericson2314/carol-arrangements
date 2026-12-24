{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
}:

stdenv.mkDerivation {
  pname = "midifile";
  version = "0-unstable-2025-02-16";

  src = fetchFromGitHub {
    owner = "craigsapp";
    repo = "midifile";
    rev = "51eec11fe4f8e05bf4ce36ccc7d7e179f174291a";
    hash = "sha256-0EF4fgZ/wS/us6+UXiBO5mVxAQXaLxHW/x2cfMgCRJI=";
  };

  # Avoid writing the SysEx length twice.
  patches = [ ./sysex-length.patch ];
  strictDeps = true;
  nativeBuildInputs = [
    cmake
    ninja
  ];
  postPatch = ''
    substituteInPlace CMakeLists.txt --replace-fail 'add_library(midifile STATIC' 'add_library(midifile SHARED'
  '';
  cmakeFlags = [ "-DCMAKE_POLICY_VERSION_MINIMUM=3.5" ];
  ninjaFlags = [ "midifile" ];
  installPhase = ''
    runHook preInstall
    cmake --install .
    mkdir -p "$out/lib/pkgconfig"
    cat > "$out/lib/pkgconfig/midifile.pc" <<PC
    Name: midifile
    Description: MIDI file library
    Version: $version
    Cflags: -I$out/include/midifile
    Libs: -L$out/lib -lmidifile
    PC
    runHook postInstall
  '';

  meta = {
    description = "C++ library for reading and writing MIDI files";
    homepage = "https://github.com/craigsapp/midifile";
    license = lib.licenses.bsd2;
    pkgConfigModules = [ "midifile" ];
    platforms = lib.platforms.unix;
  };
}
