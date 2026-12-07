{
  pkgs,
  lib,
  username,
  ...
}:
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
    oo7.enable = true;
    dbus = {
      enable = true;
      packages = [
        pkgs.gcr_4
        (pkgs.writeTextDir "share/dbus-1/services/org.freedesktop.secrets.service" ''
          [D-BUS Service]
          Name=org.freedesktop.secrets
          Exec=${pkgs.coreutils}/bin/false
          SystemdService=oo7-daemon.service
        '')
      ];
    };
  };

  security.pam.services.greetd.oo7.enable = true;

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
      pkgs.oo7-portal
    ];
    config.sway."org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
  };
}
