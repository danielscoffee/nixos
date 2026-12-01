{
  lib,
  pkgs,
  ...
}:
let
  sandbox = import ./sandbox.nix { inherit lib pkgs; };
  # Official release ahead of nixpkgs; bump with pkgs/antigravity-cli/update.sh.
  antigravityCli = pkgs.callPackage ../../../../../pkgs/antigravity-cli/package.nix { };
in
{
  # Ensure ~/.gemini exists before the first launch so bwrap's --bind-try
  # mounts the real directory instead of writing to the sandbox shadow home.
  home.activation.antigravityGeminiDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.gemini"
  '';

  home.packages = [
    (sandbox.wrap {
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
    })
  ];
}
