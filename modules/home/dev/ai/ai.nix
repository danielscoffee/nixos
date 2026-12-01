{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./ai/antigravity.nix
    ./ai/codex.nix
    ./ai/claude-code.nix
    ./ai/pi.nix
  ];

  home.packages = [
    (import ./ai/skill-sources.nix { inherit pkgs inputs; }).graphifyCli
    # CLI behind the `seo` skill; pinned so the skill never runs `npm i -g`.
    (pkgs.callPackage ../../../../pkgs/seo/package.nix { })
    # CLI behind the rea plugin; its skill prefers an installed `rea` to npx.
    (pkgs.callPackage ../../../../pkgs/rea/package.nix { })
    pkgs.muse-code
    pkgs.rtk
    # Headless browser (CDP, render + stealth) for agents and scraping.
    pkgs.obscura
    # `ai-sandbox -- CMD` runs any command in the agents' sandbox.
    (import ./ai/sandbox.nix { inherit lib pkgs; }).script
  ];
}
