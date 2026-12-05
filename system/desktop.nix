{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  username,
  ...
}:
let
  inherit (pkgs-unstable)
    oo7
    oo7-pam
    oo7-portal
    oo7-server
    ;
  greetdPam = config.security.pam.services.greetd;
in
{
  services = {
    xserver = {
      enable = true;
    };
    greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd sway";
          user = "greeter";
        };
      };
    };
    gvfs.enable = true;
    printing.enable = false;
    flatpak.enable = true;
    dbus = {
      enable = true;
      packages = [
        pkgs.gcr
        (pkgs.writeTextDir "share/dbus-1/services/org.freedesktop.secrets.service" ''
          [D-BUS Service]
          Name=org.freedesktop.secrets
          Exec=${pkgs.coreutils}/bin/false
          SystemdService=oo7-daemon.service
        '')
      ];
    };
  };

  environment.systemPackages = [ oo7 ];

  systemd = {
    packages = [ oo7-server ];
    user.services.oo7-daemon.wantedBy = [ "default.target" ];
  };

  security = {
    wrappers.oo7-daemon = {
      owner = "root";
      group = "root";
      capabilities = "cap_ipc_lock=ep";
      source = "${oo7-server}/libexec/oo7-daemon";
    };

    # Retire estas regras quando o flake usar o módulo PAM do NixOS 26.11.
    pam.services.greetd.rules = {
      auth = {
        unix-before-oo7 = {
          order = greetdPam.rules.auth.unix.order - 20;
          control = "optional";
          inherit (greetdPam.rules.auth.unix) modulePath;
          settings = {
            nullok = greetdPam.allowNullPassword;
            inherit (greetdPam) nodelay;
            likeauth = true;
          };
        };
        oo7 = {
          order = greetdPam.rules.auth.unix.order - 10;
          control = "optional";
          modulePath = "${oo7-pam}/lib/security/pam_oo7.so";
        };
      };
      session.oo7 = {
        order = greetdPam.rules.session.systemd.order + 10;
        control = "optional";
        modulePath = "${oo7-pam}/lib/security/pam_oo7.so";
        settings.auto_start = true;
      };
    };
  };

  programs = {
    sway.enable = true;
    dconf.enable = true;
  };

  users.users.${username}.extraGroups = [ "video" ];
  xdg.portal = {
    enable = true;
    extraPortals = lib.mkForce [
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-wlr
      oo7-portal
    ];
    config.sway."org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
  };
}
