{
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeBinaryWrapper,
  openssl,
  zlib,
  lib,
  bubblewrap,
}:

stdenv.mkDerivation rec {
  pname = "ai-jail";
  version = "1.17.0";

  src = fetchurl {
    url = "https://github.com/akitaonrails/${pname}/releases/download/v${version}/${pname}-linux-x86_64.tar.gz";
    hash = "sha256-uQd6SmgRlV4jk7tVOBLkBwYhJqnccQav0aJGh1wfAE4=";
  };

  sourceRoot = ".";
  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeBinaryWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    openssl
    zlib
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 ai-jail $out/bin/ai-jail
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/ai-jail \
      --prefix PATH : ${lib.makeBinPath [ bubblewrap ]} \
      --set BWRAP_BIN "${bubblewrap}/bin/bwrap" \
      --unset TMPDIR
  '';
}
