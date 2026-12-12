# Single source of truth for the shared specialist agents (prompt bodies live
# in ./pi/agents/*.md) and user preference context across all AI harnesses.
{ lib, pkgs }:
let
  tomlFormat = pkgs.formats.toml { };

  stripLeadingNewlines =
    s: if lib.hasPrefix "\n" s then stripLeadingNewlines (lib.removePrefix "\n" s) else s;

  readBody =
    file:
    let
      parts = lib.splitString "\n---\n" (builtins.readFile file);
    in
    if builtins.length parts < 2 then
      throw "agents.nix: ${toString file} is missing YAML frontmatter delimiter"
    else
      stripLeadingNewlines (lib.concatStringsSep "\n---\n" (lib.drop 1 parts));

  specs = {
    architect = {
      description = "Read-only system design advisor for repository architecture and migration decisions";
      mode = "read-only";
      web = false;
      skills = [ ];
    };
    asker = {
      description = "Read-only decision interviewer that resolves one dependent choice at a time";
      mode = "read-only";
      web = false;
      skills = [ "grill-me" ];
    };
    developer = {
      description = "Sole-writer implementation executor for approved application and repository changes";
      mode = "writer";
      web = false;
      skills = [ ];
    };
    devops-infra = {
      description = "Writer-capable specialist for Nix CI/CD containers releases systemd deployment and supply-chain config";
      mode = "writer";
      web = true;
      skills = [ ];
    };
    nixos-diagnostician = {
      description = "Read-only NixOS integration diagnostician for declarative ownership and failure analysis";
      mode = "read-only";
      web = true;
      skills = [ "nix-managed-debugging" ];
    };
    qa = {
      description = "Read-only acceptance and test specialist for regression and user-flow validation";
      mode = "read-only";
      web = false;
      skills = [ ];
    };
    searcher = {
      description = "Read-only local repository search specialist for compressed code evidence";
      mode = "read-only";
      web = false;
      skills = [ ];
    };
    security-auditor = {
      description = "Read-only application and supply-chain security auditor with evidence-ranked findings";
      mode = "read-only";
      web = true;
      skills = [ ];
    };
  };

  bodies = lib.mapAttrs (name: _: readBody (./pi/agents + "/${name}.md")) specs;

  claudeTools =
    spec:
    if spec.mode == "writer" then
      if spec.web then
        "Read, Grep, Glob, Bash, Edit, Write, WebSearch, WebFetch"
      else
        "Read, Grep, Glob, Bash, Edit, Write"
    else if spec.web then
      "Read, Grep, Glob, WebSearch, WebFetch"
    else
      "Read, Grep, Glob";

  antigravityTools =
    spec:
    if spec.mode == "writer" then
      if spec.web then
        "[read_file, edit_file, write_file, run_command, manage_task, search_web]"
      else
        "[read_file, edit_file, write_file, run_command, manage_task]"
    else if spec.web then
      "[read_file, search_web]"
    else
      "[read_file]";

  # Sorted & unique native Muse tool IDs (Muse's definition audit rejects
  # unsorted, duplicate, or unknown tool names).
  museTools =
    spec:
    if spec.mode == "writer" then
      if spec.web then
        ''["bash_input", "edit_file", "read_file", "search", "shell", "web_fetch", "web_search", "write_file"]''
      else
        ''["bash_input", "edit_file", "read_file", "search", "shell", "write_file"]''
    else if spec.web then
      ''["read_file", "search", "web_fetch", "web_search"]''
    else
      ''["read_file", "search"]'';

  skillPointer =
    skillsHome: skills:
    lib.optionalString (skills != [ ]) (
      "First read and follow the skill instructions at: "
      + lib.concatMapStringsSep ", " (s: "${skillsHome}/${s}/SKILL.md") skills
      + "\n\n"
    );

  mkClaudeAgent =
    name: spec:
    let
      skillsYaml = lib.optionalString (spec.skills != [ ]) (
        "skills:\n" + lib.concatMapStrings (s: "  - ${s}\n") spec.skills
      );
    in
    ''
      ---
      name: ${name}
      description: ${builtins.toJSON spec.description}
      tools: ${claudeTools spec}
      ${skillsYaml}---

      ${bodies.${name}}
    '';

  mkAntigravityAgent =
    name: spec:
    let
      skillsYaml = lib.optionalString (spec.skills != [ ]) (
        "skills: [" + lib.concatMapStringsSep ", " builtins.toJSON spec.skills + "]\n"
      );
    in
    ''
      ---
      name: ${name}
      description: ${builtins.toJSON spec.description}
      subagent: true
      mainAgent: true
      tools: ${antigravityTools spec}
      ${skillsYaml}---

      ${bodies.${name}}
    '';

  mkMuseAgent = name: spec: ''
    ---
    name: ${name}
    description: ${builtins.toJSON spec.description}
    tools: ${museTools spec}
    ---

    ${skillPointer "~/.config/muse/skills" spec.skills}${bodies.${name}}
  '';
in
{
  piDir = ./pi/agents;

  claude = lib.mapAttrs mkClaudeAgent specs;

  codex = {
    settings = lib.mapAttrs (name: spec: {
      inherit (spec) description;
      config_file = "agents/${name}.toml";
    }) specs;

    files = lib.mapAttrs' (
      name: spec:
      lib.nameValuePair ".codex/agents/${name}.toml" {
        force = true;
        source = tomlFormat.generate "codex-agent-${name}.toml" {
          inherit name;
          inherit (spec) description;
          sandbox_mode = if spec.mode == "writer" then "workspace-write" else "read-only";
          developer_instructions = "${skillPointer "~/.codex/skills" spec.skills}${bodies.${name}}";
        };
      }
    ) specs;
  };

  antigravity = pkgs.runCommandLocal "antigravity-shared-agents" { } (
    "mkdir -p $out\n"
    + lib.concatStrings (
      lib.mapAttrsToList (
        name: spec:
        let
          file = pkgs.writeText "${name}.md" (mkAntigravityAgent name spec);
        in
        "install -Dm644 ${file} $out/${name}.md\n"
      ) specs
    )
  );

  muse = pkgs.runCommandLocal "muse-shared-agents" { } (
    "mkdir -p $out\n"
    + lib.concatStrings (
      lib.mapAttrsToList (
        name: spec:
        let
          file = pkgs.writeText "${name}.md" (mkMuseAgent name spec);
        in
        "install -Dm644 ${file} $out/${name}.md\n"
      ) specs
    )
  );

  mkContext =
    {
      sandboxEnable,
      writableDir,
      extraLines ? "",
    }:
    ''
      # User preferences

      - Be terse, direct, technical. Skip fluff.
      - Before code changes: inspect context, state plan briefly, then edit.
      - Prefer minimal, focused diffs. Do not rewrite unrelated code.
      - Do not write or add tests unless explicitly asked. Running existing tests/checks is fine.
      - Use `rg`/`fd` for search. Read files before editing.
      - For bugs: reproduce or identify failing path, find root cause, fix, verify.
      - Run relevant checks before claiming done. Show commands + results.
      - Do not commit, push, force-reset, delete data, or run destructive commands unless explicitly asked.
      - If task touches secrets, credentials, auth, or prod config: pause and ask.
      - For Nix/NixOS: prefer `nix flake check`, `nix build`, `nixos-rebuild dry-run` before switch.
      ${lib.optionalString sandboxEnable "- Sessions run inside a bubblewrap sandbox (`ai-sandbox`): only the project (git top-level), `/tmp` and `${writableDir}` are writable, and `$HOME` is a private scratch home without SSH, GPG or npm credentials. The gh login is available as `GH_TOKEN`, so `gh` and git over HTTPS to GitHub work; docker is reachable only in sessions launched with `AI_SANDBOX_DOCKER=1`. Failed writes or missing credentials elsewhere are by design: report them instead of working around them."}
    ''
    + extraLines;
}
