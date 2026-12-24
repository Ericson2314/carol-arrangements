{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  pugixml,
}:

stdenv.mkDerivation {
  pname = "humlib";
  version = "0-unstable-2026-12-09";

  src = fetchFromGitHub {
    owner = "craigsapp";
    repo = "humlib";
    rev = "913e5f97fc5b78e60274a9710f35eb928844048c";
    hash = "sha256-Tp0kWZ+7HZ7oFA+DbrWuOPfYpHfxzrlw7AMMCJH/WME=";
  };

  # Restore Verovio's rest-position and verse/refrain fixes.
  patches = [ ./verovio-fixes.patch ];
  strictDeps = true;
  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];
  propagatedBuildInputs = [ pugixml ];

  # The upstream min/ target generates the amalgamation but has no
  # installation rules. Build the published amalgamation with system XML.
  postPatch = ''
    rm min/pugixml.cpp min/pugixml.hpp min/pugiconfig.hpp
    cat > CMakeLists.txt <<'CMAKE'
    cmake_minimum_required(VERSION 3.15)
    project(humlib LANGUAGES CXX)
    include(GNUInstallDirs)
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(PugiXML REQUIRED IMPORTED_TARGET pugixml)
    add_library(humlib SHARED min/humlib.cpp)
    target_compile_features(humlib PRIVATE cxx_std_20)
    target_link_libraries(humlib PRIVATE PkgConfig::PugiXML)
    install(TARGETS humlib)
    install(FILES min/humlib.h DESTINATION include/humlib)
    CMAKE
  '';

  postInstall = ''
    mkdir -p "$out/lib/pkgconfig"
    cat > "$out/lib/pkgconfig/humlib.pc" <<PC
    Name: humlib
    Description: Humdrum toolkit
    Version: $version
    Requires: pugixml
    Cflags: -I$out/include/humlib
    Libs: -L$out/lib -lhumlib
    PC
  '';

  meta = {
    description = "C++ library for Humdrum music data";
    homepage = "https://github.com/craigsapp/humlib";
    license = lib.licenses.bsd2;
    pkgConfigModules = [ "humlib" ];
    platforms = lib.platforms.unix;
  };
}
