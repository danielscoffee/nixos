# REA (github:morluto/rea) reverse-engineering CLI and MCP server, pinned.
# npm publishes it without a lockfile, so package-lock.json here was
# generated once with `npm install --package-lock-only --ignore-scripts`;
# regenerate it with the version bump in package.json, then update
# version and npmDepsHash.
{
  lib,
  buildNpmPackage,
  nodejs,
  autoPatchelfHook,
  makeWrapper,
  stdenv,
  runCommandLocal,
  writeText,
}:
buildNpmPackage (finalAttrs: {
  pname = "rea";
  version = "6.9.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./package.json
      ./package-lock.json
    ];
  };
  npmDepsHash = "sha256-XyBcc/QzMN7Shbpv+YiEDPCkeg7i75BPa2sHcn752cY=";

  # Only the optional frida ships an install script (it downloads a
  # prebuilt binding); REA imports it lazily and reports Frida as
  # unavailable without it, so it is dropped below.
  npmFlags = [ "--ignore-scripts" ];
  dontNpmBuild = true;

  # node-pty's prebuilt binding links against libstdc++.
  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    rm -rf node_modules/frida
    mkdir -p $out/lib/rea
    cp -r node_modules $out/lib/rea/
    makeWrapper ${lib.getExe nodejs} $out/bin/rea \
      --add-flags $out/lib/rea/node_modules/rea-agents/scripts/rea.mjs
    runHook postInstall
  '';

  # Plugin for Claude Code and Codex: the reverse-engineer-anything skill
  # plus the MCP server. The npm tarball omits upstream's .claude-plugin/
  # and .codex-plugin/ manifests, so they are written here.
  passthru.plugin =
    let
      description = "Reverse engineer anything with agents, from app behavior down to native binaries.";
      server = {
        command = lib.getExe finalAttrs.finalPackage;
        args = [ "mcp" ];
      };
      manifest = {
        name = "rea";
        inherit (finalAttrs) version;
        inherit description;
        skills = "./skills";
      };
      claudeManifest = writeText "rea-claude-plugin.json" (
        builtins.toJSON (manifest // { mcpServers.rea = server; })
      );
      codexManifest = writeText "rea-codex-plugin.json" (
        builtins.toJSON (manifest // { mcpServers = "./.codex-plugin/mcp.json"; })
      );
      codexMcp = writeText "rea-codex-mcp.json" (
        builtins.toJSON {
          mcpServers.rea = server // {
            startup_timeout_sec = 30;
          };
        }
      );
    in
    runCommandLocal "rea" { inherit (finalAttrs) version; } ''
      install -Dm644 ${claudeManifest} $out/.claude-plugin/plugin.json
      install -Dm644 ${codexManifest} $out/.codex-plugin/plugin.json
      install -Dm644 ${codexMcp} $out/.codex-plugin/mcp.json
      cp -r ${finalAttrs.finalPackage}/lib/rea/node_modules/rea-agents/skills $out/skills
    '';

  meta = {
    description = "Reverse engineer anything from your terminal or agent with one CLI and MCP server";
    homepage = "https://github.com/morluto/rea";
    license = lib.licenses.mit;
    mainProgram = "rea";
    platforms = lib.platforms.linux;
  };
})
