{
  pkgs,
  pkgs-unstable,
  pkgs-custom,
  ...
}:
{
  imports = [
    ../common.nix
    ./gaming.nix
    ./creative-mcp.nix
  ];

  home.packages = with pkgs; [
    android-file-transfer
    zbar
    tor
    torsocks
    zotero
    pkgs-unstable.aseprite
    pkgs-unstable.gimp
    pkgs-unstable.freecad
    pkgs-unstable.calculix-ccx
    pkgs-unstable.gmsh
    pkgs-unstable.inkscape
    pkgs-unstable.orca-slicer
    pkgs-unstable.freetube
    pkgs-unstable.ferdium
    pkgs-unstable.tor-browser
    pkgs-unstable.arduino
    pkgs-unstable.blender
    pkgs-unstable.openscad-unstable
    pkgs-unstable.openutau
    pkgs-custom.affine
    pkgs-custom.grayjay
    pkgs-custom.solidcraft
    (pkgs-unstable.python3.withPackages (ps: [
      ps.mujoco
      ps.numpy
    ]))
  ];

  services.flatpak = {
    enable = true;
    packages = [
      "com.bambulab.BambuStudio"
      "org.skytemple.SkyTemple"
      "io.github.marco_calautti.DeltaPatcher"
    ];
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];
  };
}
