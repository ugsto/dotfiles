{
  config,
  inputs,
  pkgs,
  pkgs-custom,
  ...
}:
{
  imports = [ inputs.noctalia.homeModules.default ];
  home.packages = [ pkgs-custom.ai-usagebar ];

  sops.templates."ai-usagebar-config.toml".content = ''
    [ui]
    primary = "anthropic"

    [anthropic]
    enabled = true

    [openai]
    enabled = true

    [antigravity]
    enabled = true

    [kimi]
    enabled = true
    api_key = "${config.sops.placeholder.kimi_api_key}"

    [zai]
    enabled = true
    api_key = "${config.sops.placeholder.zai_api_key}"

    [deepseek]
    enabled = true
    api_key = "${config.sops.placeholder.deepseek_api_key}"

    [minimax]
    enabled = true
    api_key = "${config.sops.placeholder.minimax_api_key}"

    [openrouter]
    enabled = true
    api_key = "${config.sops.placeholder.openrouter_api_key}"

    [opencode-go]
    enabled = true
    api_key = "${config.sops.placeholder.opencode_api_key}"
  '';

  xdg.configFile."ai-usagebar/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink
      config.sops.templates."ai-usagebar-config.toml".path;

  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    settings = {
      shell = {
        corner_radius_scale = 0.5;
        font_family = "sans-serif";
        lang = "en";
        polkit_agent = true;

        screenshot = {
          save_to_file = false;
          copy_to_clipboard = true;
          freeze_screen = true;
        };
      };

      theme = {
        palette = "catppuccin-mocha";
      };

      bar.main = {
        enabled = true;
        position = "top";
        start = [ "control-center" ];
        center = [ "workspaces" ];
        end = [
          "ai-usage"
          "clock"
          "bluetooth"
          "network"
          "battery"
          "tray"
        ];
      };

      plugins.enabled = [
        "felipeartur/ai-usagebar"
        "noctalia/screen_recorder"
      ];

      plugin_settings."felipeartur/ai-usagebar" = {
        refresh_minutes = 5;
      };

      widget = {
        control-center = {
          type = "control-center";
          icon = "distributor-logo";
        };
        workspaces = {
          type = "workspaces";
          hide_unoccupied = false;
        };
        ai-usage = {
          type = "felipeartur/ai-usagebar:bar";
          vendor = "auto";
          provider_limit = 2;
          visualization = "gauge";
          extras = "countdown";
        };
        clock = {
          type = "clock";
          format = "%H:%M";
        };
        bluetooth = {
          type = "bluetooth";
        };
        network = {
          type = "network";
        };
        battery = {
          type = "battery";
        };
        tray = {
          type = "tray";
        };
      };

      location = {
        auto_locate = false;
      };

      weather = {
        enabled = false;
      };

      idle = {
        pre_action_fade_seconds = 0;
        behavior = {
          dim = {
            timeout = 300;
            action = "command";
            command = "${pkgs.brightnessctl}/bin/brightnessctl -s set 10%";
            resume_command = "${pkgs.brightnessctl}/bin/brightnessctl -r";
          };
          screen-off = {
            timeout = 600;
            action = "screen_off";
          };
        };
      };

      dock = {
        enabled = false;
      };

      control_center = {
        position = "close_to_bar_button";
        shortcuts = [
          { type = "wifi"; }
          { type = "bluetooth"; }
          { type = "wallpaper"; }
          { type = "notification"; }
          { type = "power_profile"; }
          { type = "nightlight"; }
        ];
      };

      wallpaper = {
        enabled = true;
        default.path = ./wallpapers/frieren.png;
      };
    };
  };
}
