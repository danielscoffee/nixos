{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  src = import ./ai/skill-sources.nix { inherit pkgs inputs; };
in
{
  imports = [
    ./ai/antigravity.nix
    ./ai/codex.nix
    ./ai/claude-code.nix
    ./ai/muse.nix
    ./ai/pi.nix
  ];

  # Shared assets used by skills across every AI harness.
  home.file.".local/share/awesome-design-md" = {
    force = true;
    recursive = true;
    source = "${inputs.awesome-design-md}/design-md";
  };
  home.file.".playwright/cli.config.json" = {
    force = true;
    text = builtins.toJSON {
      browser = {
        browserName = "chromium";
        launchOptions.executablePath = lib.getExe pkgs.chromium;
      };
    };
  };

  home.packages = [
    src.graphifyCli
    src.playwrightCli
    # CLI behind the `seo` skill; pinned so the skill never runs `npm i -g`.
    (pkgs.callPackage ../../../../pkgs/seo/package.nix { })
    # CLI behind the rea plugin; its skill prefers an installed `rea` to npx.
    (pkgs.callPackage ../../../../pkgs/rea/package.nix { })
    pkgs.rtk
    # Headless browser (CDP, render + stealth) for agents and scraping.
    pkgs.obscura
    # `ai-sandbox -- CMD` runs any command in the agents' sandbox.
    (import ./ai/sandbox.nix { inherit lib pkgs; }).script
  ];
}
