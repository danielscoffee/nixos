{
  lib,
  pkgs,
  ...
}:
let
  # Official Linux beta ships only as a .deb; latest version is the highest
  # `sort -V` entry in
  # https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages
  claude-desktop = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "claude-desktop";
    version = "5.11492.5";

    src = pkgs.fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${finalAttrs.version}_amd64.deb";
      hash = "sha256-uWIIsgfkULdA99vjBPYHf+2A5/PTfd1UWZHE6CAVZM8=";
    };

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
      dpkg
      makeShellWrapper
      wrapGAppsHook3
    ];

    buildInputs = with pkgs; [
      alsa-lib
      at-spi2-core
      cairo
      cups
      dbus
      expat
      gdk-pixbuf
      glib
      gtk3
      libcap_ng
      libdrm
      libgbm
      libseccomp
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      nspr
      nss
      pango
      pipewire
      stdenv.cc.cc.lib
      systemd
    ];

    runtimeDependencies = map lib.getLib [
      pkgs.libGL
      pkgs.libnotify
      pkgs.libsecret
      pkgs.systemd
    ];

    # `dpkg-deb -x` keeps chrome-sandbox's setuid bit, which the Nix sandbox
    # rejects; Electron uses the user-namespace sandbox instead.
    unpackPhase = ''
      runHook preUnpack
      dpkg-deb --fsys-tarfile "$src" | tar --extract --no-same-owner --no-same-permissions
      runHook postUnpack
    '';

    dontConfigure = true;
    dontBuild = true;
    dontWrapGApps = true;

    # The .deb's postinst (AppArmor profile, apt repo, GNOME search provider)
    # doesn't apply here; only the MIME types are worth keeping.
    installPhase = ''
      runHook preInstall

      mkdir -p "$out/bin" "$out/lib" "$out/share/mime/packages"
      cp -a usr/lib/claude-desktop "$out/lib/"
      cp -a usr/share/applications usr/share/icons "$out/share/"
      cp usr/lib/claude-desktop/resources/linux-mime/com.anthropic.Claude.xml "$out/share/mime/packages/"

      runHook postInstall
    '';

    # gappsWrapperArgs is only populated by the time preFixup runs.
    # bubblewrap, socat and ssh are the .deb's Recommends for Claude Code
    # sandboxing and remote sessions. Chromium only picks libsecret on
    # GNOME/KDE; on i3 it falls back to basic_text and drops the sign-in.
    preFixup = ''
      addAutoPatchelfSearchPath "$out/lib/claude-desktop"

      makeShellWrapper "$out/lib/claude-desktop/claude-desktop" "$out/bin/claude-desktop" \
        --add-flags "--password-store=gnome-libsecret" \
        --prefix PATH : "${
          lib.makeBinPath [
            pkgs.bubblewrap
            pkgs.glib
            pkgs.openssh
            pkgs.socat
            pkgs.xdg-utils
          ]
        }" \
        "''${gappsWrapperArgs[@]}"
    '';

    meta = {
      description = "Claude desktop application by Anthropic (Linux beta)";
      homepage = "https://claude.com/download";
      license = lib.licenses.unfree;
      mainProgram = "claude-desktop";
      platforms = [ "x86_64-linux" ];
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    };
  });
in
{
  home.packages = [ claude-desktop ];
}
