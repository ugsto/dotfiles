{
  pkgs,
  pkgs-unstable,
  pkgs-custom,
  ...
}:
{
  catppuccin = {
    enable = true;
    flavor = "mocha";
    accent = "blue";
  };

  home = {
    stateVersion = "26.05";
    packages = with pkgs; [
      lazygit
      android-file-transfer
      zbar
      dust
      bat
      fd
      ripgrep
      eza
      fzf
      jaq
      tcpdump
      pavucontrol
      tor
      torsocks
      bc
      kubectl
      kubectx
      kubernetes-helm
      k9s
      zotero
      libreoffice
      zoom-us
      yazi
      pkgs-unstable.drawio
      hcloud
      terragrunt

      unzip
      gpu-screen-recorder

      slack
      glab
      pkgs-unstable.kaggle
      pkgs-unstable.gh
      trivy
      crane

      yubikey-manager
      btop

      pkgs-unstable.aseprite

      pkgs-unstable.gimp
      pkgs-unstable.freecad
      pkgs-unstable.calculix-ccx
      pkgs-unstable.gmsh
      (pkgs-unstable.python3.withPackages (ps: [
        ps.mujoco
        ps.numpy
      ]))
      pkgs-unstable.inkscape
      pkgs-unstable.orca-slicer
      pkgs-unstable.devenv
      pkgs-unstable.kind
      pkgs-unstable.freetube
      pkgs-unstable.ferdium
      pkgs-unstable.tor-browser
      pkgs-unstable.arduino
      pkgs-unstable.blender
      pkgs-unstable.doctl
      pkgs-unstable.openscad-unstable
      pkgs-unstable.nodejs
      pkgs-unstable.bubblewrap
      pkgs-unstable.antigravity-cli
      pkgs-unstable.opencode
      pkgs-unstable.yq-go
      pkgs-unstable.openutau
      pkgs-unstable.k0sctl
      pkgs-unstable.openbao
      (pkgs.symlinkJoin {
        name = "element-desktop-keepassxc";
        paths = [ pkgs-unstable.element-desktop ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/element-desktop \
            --add-flags "--password-store=gnome-libsecret"
        '';
      })
      (pkgs-unstable.google-cloud-sdk.withExtraComponents [
        pkgs-unstable.google-cloud-sdk.components.gke-gcloud-auth-plugin
      ])
      pkgs-unstable.t3code
      pkgs-custom.affine

      pkgs-custom.nvim
      pkgs-custom.betterbird
      pkgs-custom.grayjay
      pkgs-custom.vastai
      pkgs-custom.google-colab-cli
      pkgs-custom.mgccli
      pkgs-custom.openlogi
      pkgs-custom.ai-usagebar
      pkgs-custom.helium
      pkgs-custom.solidcraft
      pkgs-custom.drawio-cli
      pkgs-custom.deepseek-harness
      pkgs-custom.orca
      pkgs-custom.omnigent
      pkgs-custom.argocd-agentctl
      pkgs-custom.affine-mcp-server

      nerd-fonts.fira-code
      font-awesome
      freefont_ttf
      liberation_ttf

      pkgs.ruff
      pkgs.nixfmt
      pkgs.jq
      pkgs.stylua

      pkgs.shellcheck
      pkgs.shfmt
      pkgs.shellharden
      pkgs.bicep

      (pkgs.stdenv.mkDerivation rec {
        pname = "ai-jail";
        version = "1.17.0";

        src = pkgs.fetchurl {
          url = "https://github.com/akitaonrails/${pname}/releases/download/v${version}/${pname}-linux-x86_64.tar.gz";
          hash = "sha256-uQd6SmgRlV4jk7tVOBLkBwYhJqnccQav0aJGh1wfAE4=";
        };

        sourceRoot = ".";
        dontConfigure = true;
        dontBuild = true;

        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeBinaryWrapper
        ];

        buildInputs = [
          pkgs.stdenv.cc.cc.lib
          pkgs.openssl
          pkgs.zlib
        ];

        installPhase = ''
          runHook preInstall
          install -Dm755 ai-jail $out/bin/ai-jail
          runHook postInstall
        '';

        postFixup = ''
          wrapProgram $out/bin/ai-jail \
            --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.bubblewrap ]} \
            --set BWRAP_BIN "${pkgs.bubblewrap}/bin/bwrap" \
            --unset TMPDIR
        '';
      })
    ];
  };

  fonts.fontconfig.enable = true;
  xdg = {
    mime.enable = true;
    autostart.enable = true;
    desktopEntries = { };
  };

  programs.fzf.enableBashIntegration = true;
  programs.home-manager.enable = true;

  imports = [
    ./activitywatch.nix
    ./bash.nix
    ./claude-code.nix
    ./codex.nix
    ./deepseek-harness.nix
    ./chromium.nix
    ./gammastep.nix
    ./keepassxc.nix
    ./librewolf.nix
    ./matrix.nix
    ./obs.nix
    ./openlogi.nix
    ./sops.nix
    ./starship.nix
    ./syncthing.nix
    ./tmux.nix
  ];
}
