# Official Antigravity CLI release ahead of nixpkgs; bump with
# pkgs/antigravity-cli/update.sh.
{
  lib,
  stdenvNoCC,
  fetchurl,
  antigravity-cli,
}:
let
  manifest = lib.importJSON ./manifest.json;
  platformKey =
    {
      x86_64-linux = "linux-x64";
      aarch64-linux = "linux-arm";
      x86_64-darwin = "darwin-x64";
      aarch64-darwin = "darwin-arm";
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "antigravity-cli: unsupported system ${stdenvNoCC.hostPlatform.system}");
  platform = manifest.platforms.${platformKey};
in
antigravity-cli.overrideAttrs {
  inherit (manifest) version;
  src = fetchurl {
    inherit (platform) url sha512;
  };
}
