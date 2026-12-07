{
  pkgs,
  pkgs-unstable,
  config,
  lib,
  username,
  hostname,
  netbirdClients ? [ ],
  ...
}:
let
  commonNetbirdClients = [
    {
      name = "wt0";
      settings = {
        port = 51821;
      };
      managementUrlSecret = "netbird_wt0_management_url";
      setupKeyFile = "/var/lib/netbird-wt0.key";
    }
  ];

  allNetbirdClients = commonNetbirdClients ++ netbirdClients;

  mkClientWrapper =
    clientName:
    let
      clientCfg = config.services.netbird.clients.${clientName};
      clientEnvWithoutConfig = lib.removeAttrs clientCfg.environment [ "NB_CONFIG" ];
      exportLines = lib.concatStringsSep "\n" (
        lib.mapAttrsToList (key: value: ''
          if [[ ! -v ${key} ]]; then
            export ${key}=${lib.escapeShellArg value}
          fi
        '') clientEnvWithoutConfig
      );
    in
    pkgs.writeShellApplication {
      name = "netbird-${clientName}";
      text = ''
        ${exportLines}

        if [[ "''${1-}" == "service" && ! -v NB_CONFIG ]]; then
          export NB_CONFIG=${lib.escapeShellArg clientCfg.environment.NB_CONFIG}
        fi

        exec ${lib.escapeShellArg (lib.getExe config.services.netbird.package)} "$@"
      '';
    };

  mkDaemonService =
    client:
    lib.nameValuePair "netbird-${client.name}" {
      environment.NB_CONFIG = config.services.netbird.clients.${client.name}.environment.NB_CONFIG;
    };

  mkUpService =
    client:
    let
      netbirdUnit = "netbird-${client.name}";
      managementUrlFile = config.sops.secrets.${client.managementUrlSecret}.path;
      clientWrapper = config.services.netbird.clients.${client.name}.wrapper;
    in
    lib.nameValuePair "${netbirdUnit}-up" {
      description = "Bring up NetBird client ${client.name}";
      wantedBy = [ "multi-user.target" ];

      requires = [
        "${netbirdUnit}.service"
        "sops-install-secrets.service"
      ];

      after = [
        "${netbirdUnit}.service"
        "sops-install-secrets.service"
      ];

      unitConfig.StartLimitIntervalSec = 0;

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        Restart = "on-failure";
        RestartSec = "2s";
        TimeoutStartSec = "2min";
      };

      script = ''
        set -euo pipefail

        export NB_MANAGEMENT_URL="$(
          < ${lib.escapeShellArg managementUrlFile}
        )"

        ${lib.optionalString (client ? setupKeyFile) ''
          export NB_SETUP_KEY="$(
            < ${lib.escapeShellArg client.setupKeyFile}
          )"
        ''}

        exec ${lib.escapeShellArg (lib.getExe clientWrapper)} up
      '';
    };
in
{
  sops = {
    age.keyFile = "/home/${username}/.config/sops/age/keys.txt";
    defaultSopsFile = ../secrets/secret.yaml;

    secrets = lib.genAttrs (map (client: client.managementUrlSecret) allNetbirdClients) (_: { });
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/sops-nix 0700 root root -"
  ];

  networking = {
    hostName = hostname;
    networkmanager.enable = true;
  };

  users.users.${username}.extraGroups = [
    "networkmanager"
  ];

  services = {
    resolved.enable = true;

    netbird = {
      ui.enable = false;
      package = pkgs-unstable.netbird;
      clients = lib.listToAttrs (
        map (
          client:
          lib.nameValuePair client.name (
            client.settings
            // {
              wrapper = lib.mkForce (mkClientWrapper client.name);
            }
          )
        ) allNetbirdClients
      );
    };
  };

  systemd.services = lib.listToAttrs (
    (map mkDaemonService allNetbirdClients) ++ (map mkUpService allNetbirdClients)
  );
}
