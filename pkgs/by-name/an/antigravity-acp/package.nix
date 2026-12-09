{
  stdenv,
  fetchurl,
  unzip,
  autoPatchelfHook,
}:
stdenv.mkDerivation rec {
  pname = "antigravity-acp";
  version = "1.4.5";

  src = fetchurl {
    url = "https://dl.google.com/agy-extensions/releases/linux/agy-acp-server-${version}-linux-x86_64.zip";
    sha256 = "923923a0d7dc8073f66cc6f78647a3107e3a7ee2b7e1a24df8b3927b5188013b";
  };

  nativeBuildInputs = [
    unzip
    autoPatchelfHook
  ];

  buildInputs = [
    stdenv.cc.cc.lib
  ];

  sourceRoot = ".";
  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/libexec/antigravity-acp" "$out/bin"
    unzip -q "$src" -d "$out/libexec/antigravity-acp"
    chmod +x "$out/libexec/antigravity-acp/agy_acp_server.par" "$out/libexec/antigravity-acp/localharness_external"
    ln -s "$out/libexec/antigravity-acp/agy_acp_server.par" "$out/bin/agy_acp_server.par"

    runHook postInstall
  '';

  meta = {
    description = "Google Antigravity ACP runtime for T3 Code";
    homepage = "https://antigravity.google";
    mainProgram = "agy_acp_server.par";
    platforms = [ "x86_64-linux" ];
  };
}
