{
  buildPythonPackage,
  cmake,
  fetchPypi,
  ninja,
  python,
  swig,
}:

buildPythonPackage (finalAttrs: {
  pname = "verovio";
  version = "6.5.0";
  format = "other";

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-F7LPUa94L38D6ybDzjZ9CfEhnAItCXrlleor2O7TbEM=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    swig
  ];

  # The upstream CMake install target includes the bindings and music fonts.
  cmakeDir = "../cmake";
  cmakeFlags = [
    "-DBUILD_AS_PYTHON=ON"
    "-DNO_HUMDRUM_SUPPORT=ON"
    "-DCMAKE_INSTALL_PREFIX=${placeholder "out"}/${python.sitePackages}"
  ];
  postPatch = ''
    patchShebangs tools/get_git_commit.sh
  '';

  pythonImportsCheck = [ "verovio" ];
})
