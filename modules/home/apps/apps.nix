{ pkgs, inputs, ... }:
let
  # Discord 1.0.171 only registers modules via its native updater, which nixpkgs
  # disables -> "Cannot find module 'discord_desktop_core'". Backport of nixpkgs
  # 6199c76f81 (point build_info.json at the bundled modules). Idempotent with the
  # upstream fix; drop once nixos-unstable includes it.
  discord = pkgs.discord.override {
    unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        for app in $out/opt/*/; do
          ${pkgs.jq}/bin/jq --arg root "''${app}modules" \
            '. + { disableUpdater: true, localModulesRoot: $root }' \
            "$app/resources/build_info.json" > build_info.json
          install -m444 build_info.json "$app/resources/build_info.json"
        done
      '';
    });
  };
in
{
  imports = [
    ./apps/obs.nix
    ./apps/dunst.nix
    ./apps/chatgpt.nix
    ./apps/claude-desktop.nix
    ./apps/quickshell.nix
    ./apps/picom.nix
    ./apps/ulauncher.nix
  ];

  xdg.configFile."television" = {
    source = ../../../dotfiles/television;
    recursive = true;
  };

  xdg.configFile."flameshot/flameshot.ini" = {
    force = true;
    text = ''
      [General]
      useX11LegacyScreenshot=true
    '';
  };

  home.packages = with pkgs; [
    proton-vpn
    stoat-desktop
    mangohud
    firefox
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    jetbrains-toolbox
    unzip
    television
    anki
    flatpak
    gearlever
    shotcut
    btop
    brightnessctl
    obsidian
    bitwarden-desktop
    chromium
    discord # local override above
    vesktop
    flameshot
    droidcam
    spotify
    pavucontrol
  ];
}
