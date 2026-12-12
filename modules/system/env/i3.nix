{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.xserver = {
    enable = true;
    desktopManager.xterm.enable = false;
    # The session is "dshell+i3" (DESKTOP_SESSION, XDG_CURRENT_DESKTOP; what
    # fastfetch/macchina show) rather than "none+i3". This is NixOS's "none"
    # desktop manager (desktop-managers/none.nix) under dshell's name, so keep
    # its start script identical to that one. dshell itself is started by i3
    # (exec_always in the i3 config) because it needs i3's $I3SOCK.
    desktopManager.session = [
      {
        name = "dshell";
        start = ''
          ${lib.optionalString config.services.xserver.desktopManager.runXdgAutostartIfNone ''
            /run/current-system/systemd/bin/systemctl --user start xdg-autostart-if-no-desktop-manager.target
          ''}
          # NixOS also lists "dshell" on its own (no window manager). Picked
          # there, nothing set waitPID: start i3 as its own session does, so
          # it's the same session as "dshell+i3" instead of an empty one.
          if [ -z "$waitPID" ]; then
            ${(lib.findFirst (s: s.name == "i3") null config.services.xserver.windowManager.session).start}
          fi
        '';
      }
    ];
    windowManager.i3 = {
      package = pkgs.i3;
      enable = true;
      extraPackages = with pkgs; [
        i3status
        i3lock
      ];
    };
  };

  services = {
    displayManager.defaultSession = "dshell+i3";
    # Battery data for the dshell bar.
    upower.enable = true;
  };

  programs.dconf.enable = true;
}
