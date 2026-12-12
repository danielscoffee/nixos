# Rosé Pine GTK 3 theme plus the GTK 4 (libadwaita) color stylesheet, from
# rose-pine/gtk. nixpkgs dropped rose-pine-gtk-theme because its GTK 2 part
# needs the removed murrine engine; GTK 2 is left out here, so it isn't needed.
{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation {
  pname = "rose-pine-gtk";
  version = "0-unstable-2026-10-29";

  src = fetchFromGitHub {
    owner = "rose-pine";
    repo = "gtk";
    rev = "598be13da94f7083ddfc65d3601690ce650ea244";
    hash = "sha256-5+sC3SiW6HIruR86kbr0GjfoJLbiGg1VIR6fzCMm2i0=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/themes $out/share/gtk-4.0
    cp -r gtk3/rose-pine-gtk $out/share/themes/
    chmod -R u+w $out/share/themes
    rm -r $out/share/themes/rose-pine-gtk/gtk-2.0
    cp gtk4/rose-pine.css $out/share/gtk-4.0/
    runHook postInstall
  '';

  meta = {
    description = "Rosé Pine GTK 3 theme and GTK 4 colors";
    homepage = "https://github.com/rose-pine/gtk";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
