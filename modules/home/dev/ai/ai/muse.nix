{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  src = import ./skill-sources.nix { inherit pkgs inputs; };
  agents = import ./agents.nix { inherit lib pkgs; };
  sandbox = import ./sandbox.nix { inherit lib pkgs; };
  rea = pkgs.callPackage ../../../../../pkgs/rea/package.nix { };
  jsonFormat = pkgs.formats.json { };

  settingsPath = "${config.xdg.configHome}/muse/settings.json";
  nixSettings = jsonFormat.generate "muse-settings.json" {
    schema_version = 1;
    context = {
      foreign_personal_rules = false;
      foreign_personal_skills = false;
    };
    agent_definitions.safe_mode = false;
    mcpServers.rea = {
      type = "stdio";
      command = lib.getExe rea;
      args = [ "mcp" ];
      mode = "optional";
    };
  };
in
{
  # Keep ~/.config/muse/settings.json writable for runtime preferences:
  # Nix-declared keys win on activation while runtime keys persist.
  home.activation.museSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    target=${lib.escapeShellArg settingsPath}
    run mkdir -p "$(dirname "$target")"
    if [ -L "$target" ]; then
      run rm "$target"
    fi
    if [ -f "$target" ] && ${pkgs.jq}/bin/jq -e . "$target" >/dev/null 2>&1; then
      tmp="$(mktemp)"
      ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$target" ${nixSettings} > "$tmp"
      run install -m600 "$tmp" "$target"
      rm -f "$tmp"
    else
      run install -m600 ${nixSettings} "$target"
    fi
  '';

  xdg.configFile = {
    "muse/AGENTS.md" = {
      force = true;
      text = agents.mkContext {
        sandboxEnable = sandbox.enable;
        writableDir = "~/.config/muse";
      };
    };
    "muse/agents" = {
      force = true;
      source = agents.muse;
    };
    "muse/skills" = {
      force = true;
      recursive = true;
      source = src.mkSkills {
        name = "muse-shared-skills";
        skillsHome = "~/.config/muse/skills";
        graphifyAgent = "agents";
        includeRea = true;
      };
    };
  };

  home.packages = [
    (sandbox.wrap {
      package = pkgs.muse-code;
      rw = [
        ".config/muse"
        ".local/share/muse"
        ".cache/muse"
        ".local/share/rtk"
      ];
      ro = [
        ".playwright"
        ".local/share/awesome-design-md"
      ];
    })
  ];
}
