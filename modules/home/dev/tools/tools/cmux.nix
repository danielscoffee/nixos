{
  lib,
  pkgs,
  ...
}:
let
  # cmux's desktop app is macOS-only; on Linux it ships the official Rust TUI
  # as a static musl binary through npm (cmux-tui-linux-x64).
  cmux = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "cmux";
    version = "0.13.4";

    src = pkgs.fetchurl {
      url = "https://registry.npmjs.org/cmux-tui-linux-x64/-/cmux-tui-linux-x64-${finalAttrs.version}.tgz";
      hash = "sha512-YH2wIm5yFk3iymg49qO0ns923a+ei1RHu8gWVJlKFM56W/TDEUXph+tHI59pzlj/vz2pbaWnn6FNBhXAg0us0w==";
    };

    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;
    dontPatchELF = true;

    installPhase = ''
      runHook preInstall

      install -Dm755 bin/cmux-tui "$out/bin/cmux-tui"
      install -Dm755 bin/cmux-tui-hook "$out/bin/cmux-tui-hook"
      ln -s cmux-tui "$out/bin/cmux"

      runHook postInstall
    '';

    meta = {
      description = "cmux terminal multiplexer for coding agents (TUI)";
      homepage = "https://cmux.com";
      license = lib.licenses.mit;
      mainProgram = "cmux";
      platforms = [ "x86_64-linux" ];
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    };
  });
in
{
  home.packages = [ cmux ];

  # Match the tmux prefix (M-s in tmux.nix) instead of cmux's Ctrl-b default.
  # Pressing Alt-s twice sends a literal Alt-s through (send-prefix follows).
  xdg.configFile."cmux/cmux-tui.json".text = builtins.toJSON {
    keys.prefix = "alt+s";
  };
}
