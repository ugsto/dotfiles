{
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.noctalia.homeModules.default ];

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
          "clock"
          "bluetooth"
          "network"
          "battery"
          "tray"
        ];
      };

      plugins.enabled = [
        "noctalia/screen_recorder"
      ];

      widget = {
        control-center = {
          type = "control-center";
          icon = "distributor-logo";
        };
        workspaces = {
          type = "workspaces";
          hide_unoccupied = false;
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

  systemd.user.services.noctalia.Service.KillMode = "process";
}
