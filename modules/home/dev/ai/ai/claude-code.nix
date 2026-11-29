{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.programs.claude-code) configDir;
  settingsPath = "${configDir}/settings.json";
  nixSettings = config.home.file.${settingsPath}.source;

  src = import ./skill-sources.nix { inherit pkgs inputs; };
  sandbox = import ./sandbox.nix { inherit lib pkgs; };
  # Official release ahead of nixpkgs; bump with pkgs/claude-code/update.sh.
  claudePackage = pkgs.claude-code.override {
    manifest = lib.importJSON ../../../../../pkgs/claude-code/manifest.zst.json;
  };

  # ~/.codex is writable for the codex plugin; ~/.playwright and
  # awesome-design-md feed skills.
  sandboxRw = [
    ".codex"
    ".local/share/rtk"
  ];
  sandboxRo = [
    ".playwright"
    ".local/share/awesome-design-md"
  ];

  # `claude-work`: a second account with its own login and history in
  # ~/.claude-work, sharing these managed entries of ~/.claude. Its
  # sandbox exposes only them, so the main login stays hidden.
  workConfigDir = "${config.home.homeDirectory}/.claude-work";
  sharedConfig = [
    "CLAUDE.md"
    "RTK.md"
    "commands"
    "output-styles"
    "skills"
    "workflows"
  ];
  # `gh-work`: the GitHub account for work, with its own login in
  # ~/.config/gh-work (`gh-work auth login`). claude-work hands the
  # sandbox this login instead of the main one, or none at all.
  ghWorkConfigDir = "${config.xdg.configHome}/gh-work";
  ghWork = pkgs.writeShellScriptBin "gh-work" ''
    unset GH_TOKEN
    export GH_CONFIG_DIR=${lib.escapeShellArg ghWorkConfigDir}
    exec ${pkgs.gh}/bin/gh "$@"
  '';
  claudeWork = pkgs.writeShellScriptBin "claude-work" ''
    export CLAUDE_CONFIG_DIR=${lib.escapeShellArg workConfigDir}
    unset GH_TOKEN
    export GH_CONFIG_DIR=${lib.escapeShellArg ghWorkConfigDir}
    exec ${sandbox.script}/bin/ai-sandbox ${
      lib.escapeShellArgs (
        lib.concatMap (p: [
          "-w"
          p
        ]) ([ workConfigDir ] ++ sandboxRw)
        ++ lib.concatMap (p: [
          "-r"
          p
        ]) (map (n: "${configDir}/${n}") sharedConfig ++ sandboxRo)
      )
    } -- ${claudePackage}/bin/claude "$@"
  '';
  # Picked from github:emilkowalski/skills; animate-expo, ask-sonner and
  # write-swift are skipped (no Expo, Sonner or Swift in use), and ask-emil
  # routes to them.
  pickedEmilSkills = [
    "animate"
    "animation-performance"
    "animation-vocabulary"
    "apple-design"
    "break-ui"
    "choreograph"
    "emil-design-eng"
    "find-animation-opportunities"
    "gestures"
    "improve-animations"
    "learn-taste"
    "mobile-native"
    "pick-ui-library"
    "prototype"
    "remove-animations"
    "review-animations"
  ];
  # Dropped from the vercel collection: targets React Native.
  excludedSkills = [
    "react-native-skills"
  ];
  # Reachable as /<name> but never auto-loaded: triggers that overlap
  # impeccable, animate or humanizer; deliberate audits, reviews and
  # interviews; and the biggest descriptions.
  # The GSAP and three.js packs join this list in the build script.
  invokeOnlySkills = [
    "animation-vocabulary"
    "break-ui"
    "build-threejs-scroll-worlds"
    "bunshin"
    "cast"
    "choreograph"
    "craftwork-design"
    "design-dna"
    "diagram-design"
    "find-animation-opportunities"
    "gestures"
    "grill-me"
    "hallmark"
    "improve-animations"
    "motion-design"
    "paint"
    "ponytail-audit"
    "ponytail-debt"
    "refactoring-ui"
    "remove-animations"
    "shader-dev"
    "stop-slop"
    "taste-skill"
    "transitions-dev"
    "ui-ux-pro-max"
    "vercel-optimize"
    "web-design-guidelines"
    "writing-guidelines"
  ];
  # Claude Code only discovers skills/<name>/SKILL.md, so flatten the
  # nested upstream collections Pi loads as skills/{taste,vercel}/<name>.
  skills = pkgs.runCommandLocal "claude-code-shared-skills" { } ''
    mkdir -p $out
    ln -s ${src.playwrightCliSource}/skills/playwright-cli $out/playwright-cli
    ln -s ${src.graphifySkills}/claude $out/graphify
    ln -s ${./claude/skills/model-routing} $out/model-routing
    ln -s ${src.securityAuditSkill}/skills/security-audit $out/security-audit
    ln -s ${src.seoSource}/skills/seo $out/seo
    ln -s ${src.createReadmeSkill} $out/create-readme
    ln -s ${src.onetakeSkill} $out/onetake
    ln -s ${src.stopSlopSkill} $out/stop-slop
    ln -s ${src.humanizerSkill} $out/humanizer
    ln -s ${src.impeccableSkill} $out/impeccable
    ln -s ${src.transitionsDevSource}/skills/transitions-dev $out/transitions-dev
    ln -s ${src.uiUxProMaxSkill} $out/ui-ux-pro-max
    ln -s ${src.craftworkSkill} $out/craftwork-design
    ln -s ${src.wondelaiSkills}/refactoring-ui $out/refactoring-ui
    ln -s ${src.diagramDesignSkill} $out/diagram-design
    ln -s ${src.frontendSlidesSkill} $out/frontend-slides
    ln -s ${./claude/skills/high-end-frontend} $out/high-end-frontend
    for d in ${src.tasteSkills}/skills/*/ ${src.vercelAgentSkills}/skills/*/; do
      ln -s "$d" "$out/$(basename "$d")"
    done
    for d in ${src.ponytailSkills}/*/; do
      ln -s "$d" "$out/$(basename "$d")"
    done
    for s in ${lib.escapeShellArgs src.localSkills}; do
      ln -s ${./pi/skills}/"$s" "$out/$s"
    done
    for s in ${lib.escapeShellArgs pickedEmilSkills}; do
      ln -s ${src.emilSkills}/skills/"$s" "$out/$s"
    done
    for s in ${lib.escapeShellArgs excludedSkills}; do
      rm "$out/$s" || { echo "excluded skill $s not found upstream" >&2; exit 1; }
    done

    # UI/motion packs, reached through high-end-frontend. Genjutsu's
    # entry skills find _jutsu/ as their sibling.
    invoke_only=(${lib.escapeShellArgs invokeOnlySkills})
    for d in ${src.gsapSkills}/skills/*/ ${src.threejsSkills}/skills/*/; do
      s=$(basename "$d")
      # Teaches removed WebGPU post-processing APIs and pre-OutputPass
      # color handling.
      [ "$s" = threejs-postprocessing ] && continue
      ln -s "$d" "$out/$s"
      invoke_only+=("$s")
    done
    ln -s ${src.motionDesignSource}/skills/motion-design $out/motion-design
    ln -s ${src.designDnaSkill} $out/design-dna
    ln -s ${src.hallmarkSkill} $out/hallmark
    ln -s ${src.minimaxSkills}/skills/shader-dev $out/shader-dev
    ln -s ${src.mengtoSkills}/agent-skills/web-design/build-threejs-scroll-worlds $out/build-threejs-scroll-worlds
    for s in bunshin cast paint _jutsu; do
      ln -s ${src.genjutsuSource}/skills/$s $out/$s
    done

    for s in "''${invoke_only[@]}"; do
      skill=$(readlink -f "$out/$s")
      rm "$out/$s"
      cp -r "$skill" "$out/$s"
      chmod -R u+w "$out/$s"
      if [ "$(head -1 "$out/$s/SKILL.md")" != "---" ]; then
        echo "$s: SKILL.md has no frontmatter to patch" >&2
        exit 1
      fi
      # Upstream may already set it; a second key breaks the YAML.
      grep -q '^disable-model-invocation:' "$out/$s/SKILL.md" \
        || sed -i '1a disable-model-invocation: true' "$out/$s/SKILL.md"
    done
    # Genjutsu pre-approves Bash/Edit/Write (bunshin adds Agent and
    # Workflow) for its whole run; drop that so its runs prompt as usual.
    for s in bunshin cast paint; do
      sed -i '/^allowed-tools:/d' "$out/$s/SKILL.md"
    done
  '';
  # Codex delegation/review plugin. State lives in CLAUDE_PLUGIN_DATA or
  # $TMPDIR, so a read-only store copy works.
  codexPluginCc = inputs.codex-plugin-cc;
in
{
  # Claude Code writes to settings.json at runtime (/model, /effort, ...),
  # so keep it a mutable file in both profiles: Nix-declared keys win,
  # runtime keys persist.
  home.file.${settingsPath}.enable = false;

  # Moving a skill into invokeOnlySkills turns its home-files entry from a
  # whole-directory symlink into a real directory. Home Manager's cleanOldGen
  # skips paths that still exist in newGenFiles, and linkNewGen's `mkdir -p` for
  # nested subdirs (e.g. references/) then traverses the stale symlink into
  # /nix/store (EROFS). Clear any symlink where newGenFiles now has a directory.
  home.activation.claudeCodeUnlinkReplacedDirs = lib.hm.dag.entryBefore [ "linkGeneration" ] ''
    newGenFiles="$(readlink -e "$newGenPath/home-files")"
    if [ -n "$newGenFiles" ]; then
      while IFS= read -r -d "" relDir; do
        if [ -L "$HOME/$relDir" ]; then
          run rm -- "$HOME/$relDir"
        fi
      done < <(${pkgs.findutils}/bin/find "$newGenFiles" -mindepth 1 -type d -printf '%P\0')
    fi
  '';

  home.activation.claudeCodeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    for target in ${
      lib.escapeShellArgs [
        settingsPath
        "${workConfigDir}/settings.json"
      ]
    }; do
      run mkdir -p "$(dirname "$target")"
      if [ -L "$target" ]; then
        run rm "$target"
      fi
      if [ -f "$target" ] && ${pkgs.jq}/bin/jq -e . "$target" >/dev/null 2>&1; then
        tmp="$(mktemp)"
        ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$target" ${nixSettings} > "$tmp"
        run install -m644 "$tmp" "$target"
        rm -f "$tmp"
      else
        run install -m644 ${nixSettings} "$target"
      fi
    done
  '';

  home.activation.claudeWorkConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p ${lib.escapeShellArg workConfigDir}
    for n in ${lib.escapeShellArgs sharedConfig}; do
      link=${lib.escapeShellArg workConfigDir}/$n
      if [ -e "$link" ] && [ ! -L "$link" ]; then
        warnEcho "$link exists; not linking it to ${configDir}/$n"
      else
        run ln -sfnT ${lib.escapeShellArg configDir}/"$n" "$link"
      fi
    done
  '';

  # The sandboxed launcher sets CLAUDE_CONFIG_DIR, which moves the global
  # config (.claude.json) into the config dir; seed it from the old
  # location once. The original stays behind for rollbacks.
  home.activation.claudeCodeGlobalConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    new=${lib.escapeShellArg "${config.programs.claude-code.configDir}/.claude.json"}
    if [ -f "$HOME/.claude.json" ] && [ ! -e "$new" ]; then
      run mkdir -p "$(dirname "$new")"
      run cp -p "$HOME/.claude.json" "$new"
    fi
  '';

  # Saved Workflow scripts: each runs as /<name> in every project.
  home.file."${config.programs.claude-code.configDir}/workflows/routed-task.js".source =
    ./claude/workflows/routed-task.js;

  home.file.".claude/RTK.md" = {
    force = true;
    text = ''
      # RTK - Rust Token Killer

      **Usage**: Token-optimized CLI proxy (60-90% savings on dev operations)

      ## Meta Commands (always use rtk directly)

      ```bash
      rtk gain              # Show token savings analytics
      rtk gain --history    # Show command usage history with savings
      rtk discover          # Analyze Claude Code history for missed opportunities
      rtk proxy <cmd>       # Execute raw command without filtering (for debugging)
      ```

      ## Installation Verification

      ```bash
      rtk --version         # Should show: rtk X.Y.Z
      rtk gain              # Should work (not "command not found")
      which rtk             # Verify correct binary
      ```

      ⚠️ **Name collision**: If `rtk gain` fails, you may have reachingforthejack/rtk (Rust Type Kit) installed instead.

      ## Hook-Based Usage

      All other commands are automatically rewritten by the Claude Code hook.
      Example: `git status` → `rtk git status` (transparent, 0 tokens overhead)

      Refer to CLAUDE.md for full command reference.
    '';
  };

  programs.claude-code = {
    enable = true;
    # Runs inside the bubblewrap sandbox.
    package = sandbox.wrap {
      package = claudePackage;
      rw = [ ".claude" ] ++ sandboxRw;
      ro = sandboxRo;
      # Claude rewrites .claude.json atomically, so the sandbox cannot
      # bind that one file; keep it inside the (bound) config dir instead.
      env.CLAUDE_CONFIG_DIR = config.programs.claude-code.configDir;
    };
    inherit skills;
    plugins.codex = "${codexPluginCc}/plugins/codex";
    # TypeSafe (Jev) skill as upstream's typesafe@typesafe-ai plugin:
    # /typesafe:typesafe-ai.
    plugins.typesafe = src.typesafeAiSkills;
    # REA reverse-engineering MCP server and skill (pkgs/rea).
    plugins.rea = (pkgs.callPackage ../../../../../pkgs/rea/package.nix { }).plugin;
    # Fonts, icons, components and references for /craftwork-design;
    # sign in once through /mcp (OAuth, free account; paid assets need Pro).
    mcpServers.craftwork = {
      type = "http";
      url = "https://craftwork.design/api/mcp";
    };

    settings = {
      model = "claude-opus-5-5";
      permissionMode = "acceptEdits";
      includeCoAuthoredBy = false;
      cleanupPeriodDays = 30;

      env = {
        CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
      };

      permissions = {
        defaultMode = "acceptEdits";
        disableBypassPermissionsMode = "disable";
        deny = [
          "Bash(rm -rf /:*)"
          "Bash(rm -rf ~:*)"
          "Bash(sudo rm:*)"
          "Bash(git push --force:*)"
          "Bash(git reset --hard:*)"
          "Bash(git clean -fd:*)"
          "Read(~/.ssh/**)"
          "Read(~/.gnupg/**)"
          "Read(**/.env*)"
          "Read(**/secrets/**)"
        ];
      };

      hooks = {
        PreToolUse = [
          {
            matcher = "Bash";
            hooks = [
              {
                type = "command";
                command = "rtk hook claude";
              }
            ];
          }
        ];
      };
    };

    context = ''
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
      - Sessions run inside a bubblewrap sandbox (`ai-sandbox`): only the project (git top-level), `/tmp` and `~/.claude` are writable, and `$HOME` is a private scratch home without SSH, GPG or npm credentials. The gh login is available as `GH_TOKEN`, so `gh` and git over HTTPS to GitHub work; docker is reachable only in sessions launched with `AI_SANDBOX_DOCKER=1`. Failed writes or missing credentials elsewhere are by design: report them instead of working around them.

      @RTK.md
    '';

    commands = {
      plan = ''
        ---
        description: Build concise implementation plan without editing files
        argument-hint: [task]
        allowed-tools: Read, Grep, Glob, Bash(git status:*), Bash(git diff:*), Bash(find:*), Bash(rg:*)
        ---

        Inspect repository and create concise implementation plan for: $ARGUMENTS

        Rules:
        - Do not edit files.
        - Identify relevant files, risks, verification commands.
        - End with numbered steps and first command to run.
      '';

      fix = ''
        ---
        description: Fix bug with root-cause workflow
        argument-hint: [bug or failure]
        ---

        Fix: $ARGUMENTS

        Workflow:
        1. Reproduce or locate failing behavior.
        2. Identify root cause, not symptom.
        3. Make smallest safe change.
        4. Add/update tests only if explicitly asked.
        5. Run relevant verification.
        6. Report changed files and command output summary.
      '';

      review = ''
        ---
        description: Review current diff for bugs, safety, tests, maintainability
        allowed-tools: Read, Grep, Glob, Bash(git diff:*), Bash(git status:*), Bash(git log:*)
        ---

        Review current changes for correctness, safety, tests, and maintainability.

        Focus:
        - Bugs/regressions
        - Missing tests or verification
        - Security/secrets/destructive operations
        - Overbroad diffs

        Use `git diff --stat` and `git diff`. Return findings by severity, with file/line when possible.
      '';

      "commit-msg" = ''
        ---
        description: Propose commit messages without committing
        allowed-tools: Bash(git diff:*), Bash(git status:*), Bash(git log:*)
        ---

        Inspect staged and unstaged changes. Propose 3 commit messages.

        Do not commit unless explicitly asked.
        Prefer conventional style when obvious.
      '';
    };

    outputStyles = {
      concise = ''
        # Concise

        Answer terse, direct, technical.
        Use bullets for findings.
        Include file paths and commands when relevant.
        Avoid praise, filler, and long explanations unless asked.
      '';
    };

    lspServers = {
      nix = {
        command = "nil";
        args = [ ];
        extensionToLanguage = {
          ".nix" = "nix";
        };
      };

      typescript = {
        command = "typescript-language-server";
        args = [ "--stdio" ];
        extensionToLanguage = {
          ".ts" = "typescript";
          ".tsx" = "typescriptreact";
          ".js" = "javascript";
          ".jsx" = "javascriptreact";
        };
      };

      python = {
        command = "basedpyright-langserver";
        args = [ "--stdio" ];
        extensionToLanguage = {
          ".py" = "python";
        };
      };

      go = {
        command = "gopls";
        args = [ ];
        extensionToLanguage = {
          ".go" = "go";
        };
      };

      java = {
        command = "jdtls";
        args = [ ];
        extensionToLanguage = {
          ".java" = "java";
        };
      };
    };
  };

  home.packages = with pkgs; [
    claudeWork
    ghWork
    nil
    nixfmt
    basedpyright
    gopls
    jdt-language-server
    typescript
    typescript-language-server
    nodejs
    git
    ripgrep
    fd
    jq
  ];
}
