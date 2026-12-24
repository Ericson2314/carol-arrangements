{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  miniz,
}:

stdenvNoCC.mkDerivation {
  pname = "miniz-cpp";
  version = "0-unstable-2017-04-18";

  src = fetchFromGitHub {
    owner = "tfussell";
    repo = "miniz-cpp";
    rev = "052335e4f7773368df07b26d2baedb0e6d4dbd38";
    hash = "sha256-aR3e1Lw8hyAnnt7nNzjpYvXczQw/UaGrAyEJ7On9HPk=";
  };

  propagatedBuildInputs = [ miniz ];
  # Keep the C++ wrapper and replace its embedded miniz.c with the installed API.
  postPatch = ''
    grep -q '^/\* miniz.c v1.15 ' zip_file.hpp
    grep -qx 'namespace miniz_cpp {' zip_file.hpp
    sed -i '/^\/\* miniz.c v1.15 /,/^namespace miniz_cpp {$/c\#include <cstring>\n#include <miniz.h>\nnamespace miniz_cpp {' zip_file.hpp
  '';

  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/include/miniz-cpp" zip_file.hpp
    mkdir -p "$out/lib/pkgconfig"
    cat > "$out/lib/pkgconfig/miniz-cpp.pc" <<PC
    Name: miniz-cpp
    Description: C++ ZIP archive wrapper
    Version: $version
    Requires: miniz
    Cflags: -I$out/include/miniz-cpp
    PC
    runHook postInstall
  '';

  meta = {
    description = "Header-only C++ wrapper for ZIP archives";
    homepage = "https://github.com/tfussell/miniz-cpp";
    license = lib.licenses.mit;
    pkgConfigModules = [ "miniz-cpp" ];
    platforms = miniz.meta.platforms;
  };
}
