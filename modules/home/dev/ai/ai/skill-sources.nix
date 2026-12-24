# Third-party agent skills shared across Claude Code, Codex, Pi, Antigravity
# and Muse Code. Most are `flake = false` inputs in flake.nix; impeccable,
# create-readme and craftwork-design are pinned here by hand.
{ pkgs, inputs }:
let
  inherit (pkgs) lib;
  # nixpkgs' graphify re-execs `sys.executable -m graphify`, which fails from
  # the bare-interpreter wrapper; the env wrapper points sys.executable here.
  graphifyPython = pkgs.python3.withPackages (ps: [ (ps.toPythonModule pkgs.graphify) ]);
in
rec {
  # Local skills in ./pi/skills shared across harnesses. code-review is added
  # conditionally via mkSkills (skipped on Claude Code, where /code-review is
  # built in).
  localSkills = [
    "apply-2027-visual-trend"
    "autonomous-atomic"
    "create-brand-direction"
    "design-app-sidebar"
    "design-hero-section"
    "design-page-transition"
    "design-site-navigation"
    "domain-modeling"
    "find-design-references"
    "grill-me"
    "make-ascii-art"
    "make-micrographic"
    "nix-managed-debugging"
    "pick-background-effect"
    "pick-color-palette"
    "pick-icon-set"
    "pick-motion-library"
    "pick-typefaces"
    "pick-ui-components"
    "plan-first-1000-users"
    "study-engineering-case"
    "teach"
    "wizard"
    "write-honest-sales-copy"
    "writing-for-agents"
  ];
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
    "fix-layout-shift"
    "gestures"
    "improve-animations"
    "interrupt-ui"
    "learn-taste"
    "mobile-native"
    "pick-ui-library"
    "prototype"
    "remove-animations"
    "review-animations"
    "ui-research"
  ];
  # Dropped from the vercel and taste collections: targets React Native;
  # overlaps impeccable.
  excludedSkills = [
    "react-native-skills"
    "taste-skill"
  ];
  # Reachable as /<name> (or $skill / /skill:<name>) but never auto-loaded:
  # triggers that overlap impeccable, animate or humanizer; deliberate audits,
  # reviews and interviews; and the biggest descriptions.
  invokeOnlySkills = [
    "animation-vocabulary"
    "break-ui"
    "choreograph"
    "craftwork-design"
    "design-dna"
    "diagram-design"
    "find-animation-opportunities"
    "gestures"
    "grill-me"
    "gsap-core"
    "gsap-frameworks"
    "gsap-performance"
    "gsap-plugins"
    "gsap-react"
    "gsap-scrolltrigger"
    "gsap-timeline"
    "gsap-utils"
    "improve-animations"
    "ponytail-audit"
    "ponytail-debt"
    "remove-animations"
    "transitions-dev"
    "vercel-optimize"
    "web-design-guidelines"
    "writing-guidelines"
  ];
  graphifyCli = pkgs.runCommandLocal "graphify-cli-${pkgs.graphify.version}" { } ''
    mkdir -p $out/bin
    ln -s ${graphifyPython}/bin/graphify $out/bin/graphify
  '';
  tasteSkills = inputs.taste-skill;
  vercelAgentSkills = inputs.vercel-agent-skills;
  playwrightCliSource = inputs.playwright-cli;
  # Deps come from package-lock.json's integrity hashes (no npmDepsHash), so
  # `make update` can move the source on its own.
  playwrightCli = pkgs.buildNpmPackage {
    pname = "playwright-cli";
    inherit (lib.importJSON "${playwrightCliSource}/package.json") version;

    src = playwrightCliSource;
    npmDeps = pkgs.importNpmLock { npmRoot = "${playwrightCliSource}"; };
    inherit (pkgs.importNpmLock) npmConfigHook;
    npmRebuildFlags = [ "--ignore-scripts" ];
    dontNpmBuild = true;

    nativeBuildInputs = [ pkgs.makeWrapper ];
    postInstall = ''
      wrapProgram "$out/bin/playwright-cli" --set NO_UPDATE_NOTIFIER 1
    '';

    doInstallCheck = true;
    nativeInstallCheckInputs = [ pkgs.versionCheckHook ];
    versionCheckProgram = "${placeholder "out"}/bin/playwright-cli";

    meta = {
      description = "Token-efficient Playwright CLI for coding agents";
      homepage = "https://github.com/microsoft/playwright-cli";
      license = lib.licenses.asl20;
      mainProgram = "playwright-cli";
    };
  };
  emilSkills = inputs.emil-skills;
  # Invoke-only, reached through high-end-frontend.
  gsapSkills = inputs.gsap-skills;
  # One skill each. dimensional-drawing-motion is left out (npm-installs
  # Playwright and its own Chromium); remotion-best-practices bundles the
  # other Remotion skills as references.
  pickedDesignSkills = {
    affectui = "${inputs.affectui}/skills/affectui";
    dimensional-drawing = "${inputs.dimensional-drawing}/skills/dimensional-drawing";
    isometric-technical-drawing = "${inputs.smintfy-skills}/skills/isometric-technical-drawing";
    logo-design = "${inputs.logo-design-skill}/skills/logo-design";
    make-interfaces-feel-better = "${inputs.make-interfaces-feel-better}/skills/make-interfaces-feel-better";
    remotion-best-practices = "${inputs.remotion-skills}/skills/remotion-best-practices";
  };
  securityAuditSkill = inputs.security-audit-skill;
  # Ponytail's skills without its always-on hooks (Pi loads the full npm
  # package instead). `ponytail` itself becomes invoke-only, since its
  # description triggers on any coding task.
  ponytailSkills =
    let
      src = inputs.ponytail;
    in
    pkgs.runCommandLocal "ponytail-skills" { } ''
      mkdir -p $out
      for s in ponytail ponytail-audit ponytail-debt; do
        cp -r ${src}/skills/$s $out/$s
      done
      chmod -R u+w $out
      skill=$out/ponytail/SKILL.md
      if [ "$(head -1 $skill)" != "---" ]; then
        echo "ponytail: SKILL.md no longer starts with frontmatter" >&2
        exit 1
      fi
      sed -i '1a disable-model-invocation: true' $skill
      install -Dm644 /dev/stdin $out/ponytail/agents/openai.yaml <<'EOF'
      policy:
        allow_implicit_invocation: false
      EOF
    '';
  # One skill from github:github/awesome-copilot; the repo is too big to
  # fetch whole.
  createReadmeSkill =
    let
      base = "https://raw.githubusercontent.com/github/awesome-copilot/82701c24b99488536ca399ff4789a458b7a05db7";
      skill = pkgs.fetchurl {
        url = "${base}/skills/create-readme/SKILL.md";
        hash = "sha256-qT+RYb7zJOOhVQ/HnU8BtmCj+36txEVWd9ms5NopZaw=";
      };
      license = pkgs.fetchurl {
        url = "${base}/LICENSE";
        hash = "sha256-4yRJ0jCFOZrcEiL3oXQItzBVAljlFifBU8sQjKmVWCM=";
      };
    in
    pkgs.runCommandLocal "create-readme-skill" { } ''
      install -Dm644 ${skill} $out/SKILL.md
      install -Dm644 ${license} $out/LICENSE
    '';
  # seoskill.dev; the input tag matches the seo CLI in pkgs/seo.
  seoSource = inputs.seo-skill;
  # PolyForm Noncommercial 1.0.0.
  onetakeSkill = inputs.onetake;
  # TypeSafe (Jev) agent skill; the repo root is also the Claude Code
  # plugin `typesafe`.
  typesafeAiSkills = inputs.typesafe-ai-skills;
  transitionsDevSource = inputs.transitions-dev;
  # Only SKILL.md + LICENSE: the repo root also carries .claude-plugin/,
  # which would make Claude Code load the folder as a plugin.
  humanizerSkill =
    let
      src = inputs.humanizer;
    in
    pkgs.runCommandLocal "humanizer-skill" { } ''
      install -Dm644 ${src}/SKILL.md $out/SKILL.md
      install -Dm644 ${src}/LICENSE $out/LICENSE
    '';
  # The skill's launcher runs a bundled engine before trying ~/.impeccable
  # or a network download, so ship the pinned static release binary there.
  # Pinned by hand: the skill and engine versions must move together.
  impeccableSkill =
    let
      src = pkgs.fetchFromGitHub {
        owner = "pbakaus";
        repo = "impeccable";
        rev = "8693e5f8046858886ab24a99ab1051b2ef0797ae";
        hash = "sha256-AFIxCmtWchrwCkuSGzeNTOm3NYpjohZ42RtoFehIyaU=";
      };
      engineVersion = "0.1.42";
      engines = {
        x86_64-linux = {
          arch = "linux-x64";
          hash = "sha256-E7MhZcN6aTv8PyoGb08P/nlB+nh0AZmsMVLw6oEponQ=";
        };
        aarch64-linux = {
          arch = "linux-arm64";
          hash = "sha256-TIcCfej2Mel/+c41q/bFpFiftTP+E8XQEQ4RpSa1s/g=";
        };
      };
      engine = engines.${pkgs.stdenv.hostPlatform.system} or null;
      engineBin =
        if engine == null then
          null
        else
          pkgs.fetchurl {
            url = "https://github.com/pbakaus/impeccable/releases/download/engine-v${engineVersion}/impeccable-${engine.arch}";
            inherit (engine) hash;
          };
    in
    pkgs.runCommandLocal "impeccable-skill" { } (
      ''
        cp -r ${src}/.claude/skills/impeccable $out
        chmod -R u+w $out
        if [ "$(tr -d '[:space:]' < $out/scripts/VERSION)" != ${engineVersion} ]; then
          echo "impeccable: skill expects engine $(cat $out/scripts/VERSION), pinned ${engineVersion}" >&2
          exit 1
        fi
      ''
      + pkgs.lib.optionalString (engineBin != null) ''
        install -Dm755 ${engineBin} $out/scripts/bin/${engine.arch}/impeccable
      ''
    );
  # The repo root is the skill; keep what SKILL.md loads and drop the
  # translated READMEs and tests.
  designDnaSkill =
    let
      src = inputs.design-dna;
    in
    pkgs.runCommandLocal "design-dna-skill" { } ''
      mkdir -p $out
      cp -r ${src}/SKILL.md ${src}/LICENSE ${src}/references ${src}/scripts $out/
      chmod -R u+w $out
      rm -r $out/scripts/test
    '';
  # Onboarding writes brand tokens into the installed style-guide.md,
  # which is read-only here; route it through the profile library and
  # project marker the skill already supports.
  diagramDesignSkill =
    let
      src = inputs.diagram-design;
    in
    pkgs.runCommandLocal "diagram-design-skill" { } ''
      cp -r ${src}/skills/diagram-design $out
      chmod -R u+w $out
      substituteInPlace $out/SKILL.md \
        --replace-fail 'That reference owns failures, the protected default, and save behavior.' \
        'That reference owns failures, the protected default, and save behavior.

      **Read-only install.** This copy lives in the Nix store, so `references/style-guide.md` cannot be written. Wherever onboarding or `load` would write the working copy, save the full guide (the shipped body with the new tokens applied) as a profile with `save` from `references/profiles.md` instead, then, if the user agrees, select it with the project marker. Keeping the default skin means the marker `profile: default`.'
    '';
  # Point the scripts at Nix tools: python-pptx for PPTX import, and for
  # PDF export nixpkgs' playwright with the system Chromium instead of an
  # npm install and a downloaded browser, which cannot run on NixOS.
  frontendSlidesSkill =
    let
      src = inputs.frontend-slides;
      python = pkgs.python3.withPackages (ps: [ ps.python-pptx ]);
    in
    pkgs.runCommandLocal "frontend-slides-skill" { } ''
      cp -r ${src}/plugins/frontend-slides/skills/frontend-slides $out
      chmod -R u+w $out
      substituteInPlace $out/SKILL.md \
        --replace-fail 'Run `python scripts/extract-pptx.py <input.pptx> <output_dir>` (install python-pptx if needed: `pip install python-pptx`)' \
          'Run `${python.interpreter} '"$out"'/scripts/extract-pptx.py <input.pptx> <output_dir>`' \
        --replace-fail 'bash scripts/' "bash $out/scripts/"
      substituteInPlace $out/scripts/extract-pptx.py \
        --replace-fail '#!/usr/bin/env python3' '#!${python.interpreter}'
      substituteInPlace $out/scripts/export-pdf.sh \
        --replace-fail 'npm install playwright &>/dev/null' \
          'mkdir -p node_modules && ln -s ${pkgs.playwright-test}/lib/node_modules/playwright node_modules/playwright' \
        --replace-fail 'npx playwright install chromium 2>/dev/null' ':' \
        --replace-fail 'await chromium.launch()' \
          "await chromium.launch({ executablePath: '${pkgs.lib.getExe pkgs.chromium}' })"
    '';
  # Craftwork publishes its skill (what @craftwork-design/wizard installs)
  # only at the unversioned https://craftwork.design/SKILL.md, with no
  # license, so pin a Wayback snapshot of it instead of vendoring; the
  # archive serves it gzipped. To update, request web.archive.org/save/
  # of that URL and pin the new timestamp. Its resource tools come from
  # the craftwork MCP server in claude-code.nix.
  craftworkSkill =
    let
      skill = pkgs.fetchurl {
        url = "https://web.archive.org/web/20261104003426id_/https://craftwork.design/SKILL.md";
        hash = "sha256-hyQcdgJgVql2w5oi5EbKv3Owacxm04VDS/t2THHBvR8=";
      };
    in
    pkgs.runCommandLocal "craftwork-design-skill" { } ''
      mkdir -p $out
      gzip -dc ${skill} > $out/SKILL.md
    '';
  # Moved out of anthropics/claude-code; ships SKILL.md + LICENSE.txt.
  frontendDesignSkill = "${inputs.anthropic-skills}/skills/frontend-design";
  # Graphify's per-agent skill bundles (SKILL.md + references/), laid out as
  # <agent>/ for agents, claude, codex and pi. Upstream's interpreter probe can't
  # see through the Nix bash wrapper and falls back to `pip`/`uv tool install`,
  # so pin it to graphifyPython. No .graphify_version stamp: without it the
  # CLI never rewrites these copies.
  graphifySkills =
    let
      share = "${pkgs.graphify}/${pkgs.python3.sitePackages}/graphify";
    in
    pkgs.runCommandLocal "graphify-skills-${pkgs.graphify.version}" { } ''
      for agent in agents claude codex pi; do
        case $agent in
          claude) skill=skill.md ;;
          *) skill=skill-$agent.md ;;
        esac
        install -Dm644 ${share}/$skill $out/$agent/SKILL.md
        cp -r ${share}/skills/$agent/references $out/$agent/references
        substituteInPlace $out/$agent/SKILL.md \
          --replace-fail 'PYTHON=""' 'PYTHON="${graphifyPython.interpreter}"' \
          --replace-fail 'PYTHON="python3"' 'PYTHON="${graphifyPython.interpreter}"'
      done
    '';

  # Assemble the full curated skill directory for a given harness.
  # Normalizes mismatched frontmatter names, applies invoke-only flags for both
  # SKILL.md (disable-model-invocation) and Codex/Muse (agents/openai.yaml),
  # and rewrites hardcoded ~/.claude/skills paths to `skillsHome`.
  mkSkills =
    {
      name,
      skillsHome,
      graphifyAgent ? "agents",
      includeCodeReview ? true,
      includeTypesafe ? true,
      includeRea ? false,
      extraSkills ? { },
    }:
    let
      reaPlugin = (pkgs.callPackage ../../../../../pkgs/rea/package.nix { }).plugin;
      raw = pkgs.runCommandLocal "${name}-raw" { } ''
        mkdir -p $out
        ln -s ${playwrightCliSource}/skills/playwright-cli $out/playwright-cli
        ln -s ${graphifySkills}/${graphifyAgent} $out/graphify
        ln -s ${securityAuditSkill}/skills/security-audit $out/security-audit
        ln -s ${seoSource}/skills/seo $out/seo
        ln -s ${createReadmeSkill} $out/create-readme
        ln -s ${onetakeSkill} $out/onetake
        ln -s ${humanizerSkill} $out/humanizer
        ln -s ${impeccableSkill} $out/impeccable
        ln -s ${transitionsDevSource}/skills/transitions-dev $out/transitions-dev
        ln -s ${craftworkSkill} $out/craftwork-design
        ln -s ${diagramDesignSkill} $out/diagram-design
        ln -s ${frontendSlidesSkill} $out/frontend-slides
        ln -s ${./claude/skills/high-end-frontend} $out/high-end-frontend
        ${lib.optionalString includeCodeReview ''
          ln -s ${./pi/skills/code-review} $out/code-review
        ''}
        ${lib.optionalString includeTypesafe ''
          ln -s ${typesafeAiSkills}/skills/typesafe-ai $out/typesafe-ai
        ''}
        ${lib.optionalString includeRea ''
          ln -s ${reaPlugin}/skills/reverse-engineer-anything $out/reverse-engineer-anything
        ''}
        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (skillName: path: "ln -s ${path} $out/${lib.escapeShellArg skillName}") (
            pickedDesignSkills // extraSkills
          )
        )}
        for d in ${tasteSkills}/skills/*/ ${vercelAgentSkills}/skills/*/; do
          ln -s "$d" "$out/$(basename "$d")"
        done
        for d in ${gsapSkills}/skills/*/; do
          ln -s "$d" "$out/$(basename "$d")"
        done
        for d in ${ponytailSkills}/*/; do
          ln -s "$d" "$out/$(basename "$d")"
        done
        for s in ${lib.escapeShellArgs localSkills}; do
          ln -s ${./pi/skills}/"$s" "$out/$s"
        done
        for s in ${lib.escapeShellArgs pickedEmilSkills}; do
          ln -s ${emilSkills}/skills/"$s" "$out/$s"
        done
        for s in ${lib.escapeShellArgs excludedSkills}; do
          rm "$out/$s" || { echo "excluded skill $s not found upstream" >&2; exit 1; }
        done

        ln -s ${designDnaSkill} $out/design-dna

        # Materialize high-end-frontend and impeccable so SKILL.md is always a
        # regular file and rewrite ~/.claude/skills references for this harness.
        for s in high-end-frontend impeccable; do
          skill=$(readlink -f "$out/$s")
          rm "$out/$s"
          cp -rL "$skill" "$out/$s"
          chmod -R u+w "$out/$s"
          ${lib.optionalString (skillsHome != "~/.claude/skills") ''
            find "$out/$s" -name '*.md' -exec sed -i -E ${lib.escapeShellArg "s|(~/)?\\.claude/skills|${skillsHome}|g"} {} +
          ''}
        done

        for s in ${lib.escapeShellArgs invokeOnlySkills}; do
          skill=$(readlink -f "$out/$s")
          rm "$out/$s"
          cp -rL "$skill" "$out/$s"
          chmod -R u+w "$out/$s"
          if [ "$(head -1 "$out/$s/SKILL.md" | tr -d '\r')" != "---" ]; then
            echo "$s: SKILL.md has no frontmatter to patch" >&2
            exit 1
          fi
          # Upstream may already set it; a second key breaks the YAML.
          grep -q '^disable-model-invocation:' "$out/$s/SKILL.md" \
            || sed -i '1a disable-model-invocation: true' "$out/$s/SKILL.md"

          # Keep Codex/Muse invoke-only policy in agents/openai.yaml without
          # clobbering existing interface metadata.
          mkdir -p "$out/$s/agents"
          if [ -f "$out/$s/agents/openai.yaml" ]; then
            if grep -q 'allow_implicit_invocation:' "$out/$s/agents/openai.yaml"; then
              sed -i 's/allow_implicit_invocation:[[:space:]]*true/allow_implicit_invocation: false/' "$out/$s/agents/openai.yaml"
            else
              printf '\npolicy:\n  allow_implicit_invocation: false\n' >> "$out/$s/agents/openai.yaml"
            fi
          else
            printf 'policy:\n  allow_implicit_invocation: false\n' > "$out/$s/agents/openai.yaml"
          fi
        done

        # Normalize mismatched frontmatter names to match the directory name so
        # strict loaders (Antigravity) never drop skills silently.
        for d in "$out"/*/; do
          s=$(basename "$d")
          [ -f "$d/SKILL.md" ] || continue
          if [ "$(head -1 "$d/SKILL.md" | tr -d '\r')" != "---" ]; then
            continue
          fi
          fm_name=$(awk 'NR==1{next} /^---[[:space:]]*$/{exit} /^name:/{sub(/^name:[[:space:]]*/, ""); sub(/[[:space:]]+$/, ""); gsub(/^["\x27]|["\x27]$/, ""); print; exit}' "$d/SKILL.md")
          if [ "$fm_name" != "$s" ]; then
            if [ -L "$out/$s" ]; then
              skill=$(readlink -f "$out/$s")
              rm "$out/$s"
              cp -rL "$skill" "$out/$s"
              chmod -R u+w "$out/$s"
            fi
            chmod u+w "$out/$s/SKILL.md"
            if [ -n "$fm_name" ]; then
              sed -i "0,/^name:/s|^name:.*|name: $s|" "$out/$s/SKILL.md"
            else
              sed -i "1a name: $s" "$out/$s/SKILL.md"
            fi
          fi
        done
      '';
    in
    pkgs.runCommandLocal name { } ''
      mkdir -p $out
      for d in ${raw}/*; do
        ln -s "$d" "$out/$(basename "$d")"
      done
    '';
}
