{
  buildPythonPackage,
  cmake,
  ninja,
  pkg-config,
  python,
  swig,
  verovio,
}:

buildPythonPackage {
  pname = "verovio";
  inherit (verovio) version src;
  format = "other";

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    swig
  ];
  buildInputs = [ verovio ];

  postPatch = ''
    patchShebangs tools/get_git_commit.sh

    # Keep upstream's SWIG and Python stable ABI setup, but import libverovio.
    substituteInPlace cmake/CMakeLists.txt \
      --replace-fail 'add_library(verovio STATIC ''${all_SRC})' \
        'find_package(PkgConfig REQUIRED)
         pkg_check_modules(Verovio REQUIRED IMPORTED_TARGET verovio)
         add_library(verovio ALIAS PkgConfig::Verovio)'
    substituteInPlace bindings/python/verovio.i \
      --replace-fail '../../include/vrv/' '${verovio}/include/verovio/'
  '';

  cmakeDir = "../cmake";
  cmakeFlags = [
    "-DBUILD_AS_PYTHON=ON"
    "-DNO_HUMDRUM_SUPPORT=ON"
    "-DCMAKE_INSTALL_PREFIX=${placeholder "out"}/${python.sitePackages}"
  ];

  # Python looks up the resources relative to its module.
  postInstall = ''
    module="$out/${python.sitePackages}/verovio"
    rm -r "$module/data"
    ln -s ${verovio}/share/verovio "$module/data"
  '';

  pythonImportsCheck = [ "verovio" ];
}
