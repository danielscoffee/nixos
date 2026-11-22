{ inputs, lib, ... }: {
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/system.nix
    ../../modules/nix-ld.nix
    ../../modules/nixpkgs/nixpkgs.nix
    ./config/k8s.nix
    ./config/pipewire.nix
    ./config/daniel.nix
    ./config/docker.nix
    ./config/boot.nix
    inputs.home-manager.nixosModules.home-manager
  ]
  # Untracked machine-local modules; only visible via the Makefile's path: flake.
  ++ lib.optional (builtins.pathExists ../../private/default.nix) ../../private;
}
