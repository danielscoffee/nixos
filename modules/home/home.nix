{ pkgs, ... }:
let
  rosePineGtk = pkgs.callPackage ../../pkgs/rose-pine-gtk/package.nix { };
in
{
  imports = [
    ./dev/dev.nix
    ./apps/apps.nix
  ];

  home.username = "daniel";
  home.homeDirectory = "/home/daniel";

  home.stateVersion = "24.05";

  # Rosé Pine everywhere (matches dshell, rofi, kitty, tmux, VS Code).
  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "rose-pine-gtk";
      package = rosePineGtk;
    };
    iconTheme = {
      name = "rose-pine";
      package = pkgs.rose-pine-icon-theme;
    };
    # GTK 4/libadwaita ignores GTK 3 themes; recolor it with Rosé Pine's
    # @define-color stylesheet instead.
    gtk4.theme = null;
    gtk4.extraCss = ''@import url("file://${rosePineGtk}/share/gtk-4.0/rose-pine.css");'';
  };

  home.pointerCursor = {
    enable = true;
    name = "BreezeX-RosePine-Linux";
    package = pkgs.rose-pine-cursor;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "kvantum";
    kvantum = {
      enable = true;
      themes = [ pkgs.rose-pine-kvantum ];
      settings.General.theme = "rose-pine-rose";
    };
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    setSessionVariables = true;
    documents = null;
    download = null;
    music = null;
    pictures = null;
    projects = null;
    publicShare = null;
    templates = null;
    videos = null;
  };

  programs.home-manager.enable = true;
}
