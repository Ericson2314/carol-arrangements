{
  stdenv,
  cmake,
  fetchPypi,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "verovio";
  version = "6.5.0";

  # The source distribution contains both the C++ engine and the SWIG interface.
  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-F7LPUa94L38D6ybDzjZ9CfEhnAItCXrlleor2O7TbEM=";
  };

  nativeBuildInputs = [
    cmake
    ninja
  ];

  postPatch = ''
    patchShebangs tools/get_git_commit.sh
    # Public headers use these flags, including for the layout of vrv::Toolkit.
    substituteInPlace cmake/verovio.pc.in \
      --replace-fail 'Cflags: ' 'Cflags: -DNO_RUNTIME -DNO_DARMS_SUPPORT -DNO_HUMDRUM_SUPPORT '
  '';

  cmakeDir = "../cmake";
  cmakeFlags = [
    "-DBUILD_AS_LIBRARY=ON"
    "-DNO_HUMDRUM_SUPPORT=ON"
  ];
})
