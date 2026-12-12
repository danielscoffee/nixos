{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  hardware = ./hardware-configuration.nix;
  hasHardware = builtins.pathExists hardware;
in
{
  imports = [
    ../../modules/server
    # Power caps, battery charge limit and disk temps for this laptop.
    ./power.nix
    # Mason-installed language servers and tools in the nvim config.
    ../../modules/nix-ld.nix
    inputs.home-manager.nixosModules.home-manager
  ]
  ++ lib.optional hasHardware hardware;

  assertions = [
    {
      assertion = hasHardware;
      message = "Missing hosts/server/hardware-configuration.nix. Run `make hardware HOST=server` on the server laptop, then use `make build HOST=server`.";
    }
  ];

  networking.hostName = "server";
  # Allow LAN IPv4 SSH without opening port 22 globally. Adjust for a different LAN.
  networking.firewall.extraCommands = ''
    iptables -w -A nixos-fw -s 192.168.100.17/24 -p tcp --dport 22 -j nixos-fw-accept
  '';

  boot.loader = {
    systemd-boot.enable = lib.mkDefault true;
    efi.canTouchEfiVariables = lib.mkDefault true;
  };

  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "br-abnt2";

  programs.fish.enable = true;

  users.manageLingering = true;
  users.users.daniel = {
    isNormalUser = true;
    shell = pkgs.fish;
    linger = true; # Keep rootless Docker running between SSH sessions.
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    # Provision your public key before relying on SSH access.
    openssh.authorizedKeys.keyFiles = lib.optional (builtins.pathExists ./admin.pub) ./admin.pub;
  };

  nixpkgs.config.allowUnfree = true;
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs; };
    users.daniel = import ../../modules/home/server.nix;
  };

  system.stateVersion = "24.05";
}
