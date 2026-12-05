{
  config,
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
    ./agents/claude-code.nix
    ./agents/codex.nix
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
    stateVersion = "26.05";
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

      yubikey-manager
      btop

      pkgs-unstable.devenv
      pkgs-unstable.nodejs
      pkgs-unstable.bubblewrap
      pkgs-unstable.yq-go
      (pkgs.symlinkJoin {
        name = "element-desktop-keepassxc";
        paths = [ pkgs-unstable.element-desktop ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/element-desktop \
            --add-flags "--password-store=gnome-libsecret"
        '';
      })
      pkgs-unstable.antigravity-cli

      pkgs-custom.nvim
      pkgs-custom.betterbird
      pkgs-custom.vastai
      pkgs-custom.google-colab-cli
      pkgs-custom.ai-jail
      pkgs-custom.ai-usagebar
      pkgs-custom.helium
      pkgs-custom.omnigent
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

  programs.opencode = {
    enable = true;
    package = pkgs-unstable.opencode;
    settings.mcp.servers.openpencil = {
      type = "remote";
      inherit (config.programs.claude-code.mcpServers.openpencil) url;
      protocol = "legacy";
    };
  };
}
