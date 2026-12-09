{
  pkgs,
  username,
  pkgs-unstable,
  pkgs-custom,
  ...
}:
{
  imports = [
    ./desktop/alacritty.nix
    ./desktop/sway.nix
    ./activitywatch.nix
    ./shell/bash.nix
    ./agents/antigravity.nix
    ./agents/claude-code.nix
    ./agents/codex.nix
    ./agents/opencode.nix
    ./chromium.nix
    ./desktop/gammastep.nix
    ./keepassxc.nix
    ./librewolf.nix
    ./matrix.nix
    ./obs.nix
    ./sops.nix
    ./shell/starship.nix
    ./syncthing.nix
    ./shell/tmux.nix
  ];

  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "mocha";
    accent = "blue";
  };

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    sessionVariables = {
      XDG_DATA_DIRS = "$XDG_DATA_DIRS:$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share";
      GTK_IM_MODULE = "cedilla";
      QT_IM_MODULE = "cedilla";
      IBUS_ENABLE_SYNC_MODE = "1";
    };
    stateVersion = "26.11";
    packages = with pkgs; [
      lazygit
      dust
      bat
      fd
      ripgrep
      eza
      fzf
      jaq
      tcpdump
      pavucontrol
      bc
      libreoffice
      yazi

      unzip
      gpu-screen-recorder

      pkgs-unstable.kaggle
      pkgs-unstable.gh
      forgejo-cli

      yubikey-manager
      btop

      kubectl
      kubectx
      kubernetes-helm
      k9s
      pkgs-unstable.kind
      pkgs-unstable.k0sctl

      pkgs-unstable.devenv
      pkgs-unstable.nodejs
      pkgs-unstable.bubblewrap
      pkgs-unstable.yq-go
      podman
      (pkgs.symlinkJoin {
        name = "element-desktop-keepassxc";
        paths = [ pkgs-unstable.element-desktop ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/element-desktop \
            --add-flags "--password-store=gnome-libsecret"
        '';
      })
      pkgs-unstable.t3code
      pkgs-custom.t3-browser

      pkgs-custom.nvim
      pkgs-custom.betterbird
      pkgs-custom.vastai
      pkgs-custom.google-colab-cli
      pkgs-custom.ai-jail
      pkgs-custom.helium
      pkgs-custom.affine-mcp-server

      nerd-fonts.fira-code
      font-awesome
      freefont_ttf
      liberation_ttf

      ruff
      nixfmt
      jq
      stylua

      shellcheck
      shfmt
      shellharden
    ];
  };

  fonts.fontconfig.enable = true;
  xdg = {
    mime.enable = true;
    autostart.enable = true;
  };

  programs.fzf.enableBashIntegration = true;
  programs.home-manager.enable = true;
}
