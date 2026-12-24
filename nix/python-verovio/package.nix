{
  lib,
  buildPythonPackage,
  python,
  scikit-build-core,
  cmake,
  ninja,
  pkg-config,
  swig,
  verovio,
}:

buildPythonPackage (finalAttrs: {
  pname = "verovio";
  inherit (verovio) src;
  version = lib.replaceStrings [ "-dev." ] [ ".dev" ] verovio.version;
  pyproject = true;

  build-system = [ scikit-build-core ];
  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    swig
  ];
  buildInputs = [ verovio ];

  # SWIG is provided as a native executable instead of a PyPI wheel.
  postPatch = ''
    rm -r external include/hum src/hum
    substituteInPlace pyproject.toml --replace-fail ', "swig"' ""
  '';

  dontUseCmakeConfigure = true;
  env.CMAKE_ARGS = "-DUSE_SYSTEM_VEROVIO=ON";
  env.VEROVIO_BUILD_VERSION = finalAttrs.version;

  pythonImportsCheck = [ "verovio" ];
  checkPhase = ''
    runHook preCheck
    ${python.interpreter} doc/python-smoke-test.py
    ${python.interpreter} - <<'PY'
    import pathlib
    import verovio

    resources = pathlib.Path(verovio.toolkit().getResourcePath())
    assert resources == pathlib.Path("${verovio}/share/verovio"), resources
    PY
    runHook postCheck
  '';

  meta = {
    inherit (verovio.meta)
      homepage
      license
      maintainers
      platforms
      ;
    description = "Python bindings for the Verovio music engraving library";
  };
})
