{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  src = import ./skill-sources.nix { inherit pkgs inputs; };
  agents = import ./agents.nix { inherit lib pkgs; };
  sandbox = import ./sandbox.nix { inherit lib pkgs; };
  # Official release ahead of nixpkgs; bump with pkgs/antigravity-cli/update.sh.
  antigravityCli = pkgs.callPackage ../../../../../pkgs/antigravity-cli/package.nix { };
  rea = pkgs.callPackage ../../../../../pkgs/rea/package.nix { };
in
{
  # Ensure ~/.gemini exists before the first launch so bwrap's --bind-try
  # mounts the real directory instead of writing to the sandbox shadow home.
  home.activation.antigravityGeminiDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.gemini"
  '';

  # agy scans ~/.gemini/config/{skills,agents,AGENTS.md} rather than
  # ~/.gemini/antigravity-cli/skills (which programs.antigravity-cli.skills uses).
  home.file.".gemini/config/AGENTS.md" = {
    force = true;
    text = agents.mkContext {
      sandboxEnable = sandbox.enable;
      writableDir = "~/.gemini";
    };
  };
  home.file.".gemini/config/skills" = {
    force = true;
    recursive = true;
    source = src.mkSkills {
      name = "antigravity-shared-skills";
      skillsHome = "~/.gemini/config/skills";
      graphifyAgent = "agents";
      includeRea = true;
    };
  };
  home.file.".gemini/config/agents" = {
    force = true;
    recursive = true;
    source = agents.antigravity;
  };

  programs.antigravity-cli = {
    enable = true;
    mutableSettings = true;
    package = sandbox.wrap {
      package = antigravityCli;
      defaultArgs = [
        "--model"
        "Orchestrator (Carbon)"
      ];
      rw = [
        ".gemini"
        ".local/share/rtk"
      ];
      ro = [
        ".playwright"
        ".local/share/awesome-design-md"
      ];
    };
    mcpServers.rea = {
      command = lib.getExe rea;
      args = [ "mcp" ];
    };
  };
}
