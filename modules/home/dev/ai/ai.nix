{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./ai/codex.nix
    ./ai/claude-code.nix
    ./ai/pi.nix
  ];

  nixpkgs.overlays = [
    (_: prev: {
      rtk = prev.rtk.overrideAttrs {
        # Rust 1.97 exposes dead code in rtk 0.43.0 test builds.
        # Remove after nixos-unstable includes nixpkgs 2f08d991.
        env.RUSTFLAGS = "--cap-lints warn";
      };
    })
  ];

  home.packages = [
    (import ./ai/skill-sources.nix { inherit pkgs inputs; }).graphifyCli
    # CLI behind the `seo` skill; pinned so the skill never runs `npm i -g`.
    (pkgs.callPackage ../../../../pkgs/seo/package.nix { })
    pkgs.rtk
    # `ai-sandbox -- CMD` runs any command in the agents' sandbox.
    (import ./ai/sandbox.nix { inherit lib pkgs; }).script
  ];
}
