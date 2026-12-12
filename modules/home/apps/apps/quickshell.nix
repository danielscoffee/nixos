{
  # dshell (dotfiles/quickshell/dshell) is the i3 bar; i3 starts it with
  # `quickshell -c dshell` because it needs $I3SOCK, so no systemd unit.
  programs.quickshell = {
    enable = true;
    configs.dshell = ../../../../dotfiles/quickshell/dshell;
  };
}
