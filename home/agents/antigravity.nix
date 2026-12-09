{
  config,
  lib,
  pkgs,
  pkgs-custom,
  pkgs-unstable,
  ...
}:
let
  claude = config.programs.claude-code;
  inherit (import ./agent-sources.nix pkgs) rtkContext;

  mcpServers =
    lib.mapAttrs (
      name: server:
      removeAttrs server [
        "type"
        "alwaysLoad"
        "oauth"
      ]
      // lib.optionalAttrs (name == "codegraph") {
        command = lib.getExe pkgs-unstable.codegraph;
      }
    ) (removeAttrs claude.mcpServers [ "affine" ])
    // {
      affine = {
        command = lib.getExe pkgs-custom.mcp-remote;
        args = [
          claude.mcpServers.affine.url
          "--static-oauth-client-info"
          (builtins.toJSON {
            client_id = claude.mcpServers.affine.oauth.clientId;
            token_endpoint_auth_method = "none";
          })
          "--callback-path"
          "/callback"
        ];
      };
    };

  hooks = pkgs.writeText "antigravity-hooks.json" (
    builtins.toJSON {
      rtk = {
        PreToolUse = [
          {
            matcher = "run_command";
            hooks = [
              {
                type = "command";
                command = "${lib.getExe pkgs-unstable.rtk} hook antigravity";
              }
            ];
          }
        ];
      };
    }
  );
  mergeHooks = pkgs.writeShellScript "merge-antigravity-hooks" ''
    set -euo pipefail
    hooks_file="$1"
    managed_hooks="$2"
    mkdir -p "$(dirname "$hooks_file")"
    tmp_file="$(mktemp "$(dirname "$hooks_file")/hooks.json.XXXXXX")"
    trap 'rm -f "$tmp_file"' EXIT
    if [ -s "$hooks_file" ]; then
      ${lib.getExe pkgs.jq} -s '.[0] * .[1]' "$hooks_file" "$managed_hooks" > "$tmp_file"
    else
      ${lib.getExe pkgs.jq} '.' "$managed_hooks" > "$tmp_file"
    fi
    if [ ! -f "$hooks_file" ] || ! cmp -s "$tmp_file" "$hooks_file"; then
      mv "$tmp_file" "$hooks_file"
    fi
  '';
in
{
  home.packages = [
    pkgs-unstable.antigravity-cli
    pkgs-custom.antigravity-acp
  ];

  home.file = {
    ".gemini/GEMINI.md".text = rtkContext + "\n" + lib.removePrefix "@RTK.md\n\n" claude.context;
    ".gemini/config/mcp_config.json".text = builtins.toJSON { inherit mcpServers; };
  };

  home.activation.antigravityHooks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${mergeHooks} "$HOME/.gemini/config/hooks.json" ${hooks}
  '';
}
