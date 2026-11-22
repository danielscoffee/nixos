{ pkgs, ... }:
{
  # Claude Desktop keeps its sign-in in the Secret Service; i3 has none.
  # LightDM's PAM stack substacks `login`, which this unlocks at login.
  services.gnome.gnome-keyring.enable = true;

  # Cowork only probes Debian paths for its VM, never PATH. The firmware
  # VARS path is derived from CODE by name. /dev/kvm and /dev/vhost-vsock
  # are already 0666 on NixOS, so no kvm group is needed.
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/qemu-system-x86_64 - - - - ${pkgs.qemu_kvm}/bin/qemu-system-x86_64"
    "L+ /usr/bin/virtiofsd - - - - ${pkgs.virtiofsd}/bin/virtiofsd"
    "d /usr/share/OVMF 0755 root root - -"
    "L+ /usr/share/OVMF/OVMF_CODE.fd - - - - ${pkgs.OVMF.fd}/FV/OVMF_CODE.fd"
    "L+ /usr/share/OVMF/OVMF_VARS.fd - - - - ${pkgs.OVMF.fd}/FV/OVMF_VARS.fd"
  ];
}
