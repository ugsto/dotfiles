{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  libxkbcommon,
  libGL,
  vulkan-loader,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  libxcb,
}:
let
  # dlopen'd by the GUI (winit/wgpu), not in DT_NEEDED
  runtimeLibs = [
    libxkbcommon
    libGL
    vulkan-loader
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "solidcraft";
  version = "0.54.1";

  src = fetchurl {
    url = "https://github.com/tangency-labs/solidcraft/releases/download/v${finalAttrs.version}/solidcraft-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-cdP3rb866XG/uCF9Ns/eZWcI8iHQI9jj4UX3IchIVxE=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin share $out/
    wrapProgram $out/bin/solidcraft \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}
    runHook postInstall
  '';

  meta = {
    description = "Open-source parametric 3D CAD in Rust, with MCP automation";
    homepage = "https://solidcraft.io/";
    license = with lib.licenses; [
      mit
      asl20
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "solidcraft";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
