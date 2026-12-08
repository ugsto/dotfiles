{
  config,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:
let
  claude = config.programs.claude-code;
  inherit (import ./agent-sources.nix pkgs)
    caveman
    engineer-100x
    mattpocock-skills
    ponytail
    rtkContext
    ;

  skillsIn =
    dir:
    lib.mapAttrs (name: _: "${dir}/${name}") (
      lib.filterAttrs (name: type: type == "directory" && builtins.pathExists "${dir}/${name}/SKILL.md") (
        builtins.readDir dir
      )
    );

  mattpocockSkills =
    (builtins.fromJSON (builtins.readFile "${mattpocock-skills}/.claude-plugin/plugin.json")).skills;

  skills =
    skillsIn claude.skills
    // skillsIn "${caveman}/skills"
    // skillsIn "${ponytail}/skills"
    // skillsIn "${engineer-100x}/skills"
    // lib.listToAttrs (
      map (path: lib.nameValuePair (baseNameOf path) "${mattpocock-skills}/${path}") mattpocockSkills
    );

  rtkPlugin = pkgs.runCommandLocal "opencode-rtk-plugin" { } ''
    export HOME=$TMPDIR
    ${pkgs-unstable.rtk}/bin/rtk init -g --opencode --no-patch >/dev/null 2>&1
    mkdir -p $out
    cp $HOME/.config/opencode/plugins/rtk.ts $out/rtk.ts
    ${pkgs.jq}/bin/jq -n --arg name "rtk-opencode-plugin" \
      '{name: $name, type: "module", exports: {".": "./rtk.ts"}}' > $out/package.json
  '';

  mcpServers = {
    codegraph = {
      type = "local";
      command = [
        (lib.getExe pkgs-unstable.codegraph)
        "serve"
        "--mcp"
      ];
    };

    affine = {
      type = "remote";
      inherit (claude.mcpServers.affine) url;
      oauth.client_id = claude.mcpServers.affine.oauth.clientId;
    };

    openpencil = {
      type = "remote";
      inherit (claude.mcpServers.openpencil) url;
      protocol = "legacy";
    };
  };
in
{
  programs.opencode = {
    enable = true;
    package =
      (pkgs.symlinkJoin {
        name = "opencode-standalone-${pkgs-unstable.opencode.version}";
        paths = [ pkgs-unstable.opencode ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/opencode \
            --add-flags "--standalone"
        '';
      })
      // {
        inherit (pkgs-unstable.opencode) version meta;
      };

    context = rtkContext + "\n" + lib.removePrefix "@RTK.md\n\n" claude.context;

    inherit skills;

    settings = {
      mcp.servers = mcpServers;
      plugins = [
        "${ponytail}"
        "${rtkPlugin}"
      ];
    };
  };
}
