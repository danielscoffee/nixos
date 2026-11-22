{
  imports = [
    ./env/steam.nix
    ./bluetooth/bluetooth.nix
    ./hardware/controllers.nix
    ./env/fonts/fonts.nix
    ./env/i3.nix
    ./env/claude-desktop.nix
  ];

  services.tailscale = {
    enable = true;
    openFirewall = true;
    extraSetFlags = [ "--operator=daniel" ];
  };
}
