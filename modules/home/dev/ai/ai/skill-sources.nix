# Third-party agent skills shared by Pi, Claude Code and Codex. Most are
# `flake = false` inputs in flake.nix; impeccable, create-readme and
# craftwork-design are pinned here by hand.
{ pkgs, inputs }:
let
  # nixpkgs' graphify re-execs `sys.executable -m graphify`, which fails from
  # the bare-interpreter wrapper; the env wrapper points sys.executable here.
  graphifyPython = pkgs.python3.withPackages (ps: [ (ps.toPythonModule pkgs.graphify) ]);
in
{
  # Local skills in ./pi/skills that Claude Code and Codex share with Pi:
  # vendored (and partly patched) copies of github:mattpocock/skills, plus
  # nix-managed-debugging. code-review stays Pi-only: it collides with Claude
  # Code's built-in /code-review.
  localSkills = [
    "domain-modeling"
    "grill-me"
    "nix-managed-debugging"
    "teach"
    "wizard"
    "writing-for-agents"
  ];
  graphifyCli = pkgs.runCommandLocal "graphify-cli-${pkgs.graphify.version}" { } ''
    mkdir -p $out/bin
    ln -s ${graphifyPython}/bin/graphify $out/bin/graphify
  '';
  tasteSkills = inputs.taste-skill;
  vercelAgentSkills = inputs.vercel-agent-skills;
  playwrightCliSource = inputs.playwright-cli;
  emilSkills = inputs.emil-skills;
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
  stopSlopSkill = inputs.stop-slop;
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
  # SKILL.md runs its search tool by relative path (`python scripts/search.py`)
  # and asks the agent to swap in the skill's absolute path; do that here so
  # it works from the project directory. Its test suite stays out.
  uiUxProMaxSkill =
    let
      src = inputs.ui-ux-pro-max-skill;
    in
    pkgs.runCommandLocal "ui-ux-pro-max-skill" { } ''
      cp -r ${src}/.claude/skills/ui-ux-pro-max $out
      chmod -R u+w $out
      rm -r $out/scripts/tests
      substituteInPlace $out/SKILL.md \
        --replace-fail 'python scripts/search.py' "python \"$out/scripts/search.py\""
    '';
  # UI/motion packs for Claude Code, installed invoke-only and reached
  # through the high-end-frontend skill.
  gsapSkills = inputs.gsap-skills;
  # README says MIT, but the repo ships no LICENSE file.
  threejsSkills = inputs.threejs-skills;
  genjutsuSource = inputs.genjutsu;
  motionDesignSource = inputs.motion-design-skill;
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
  # Most theme palettes live only in the repo's site/css/tokens.css, so
  # point links that leave the skill folder (site/, docs/) at the source.
  hallmarkSkill =
    let
      src = inputs.hallmark;
    in
    pkgs.runCommandLocal "hallmark-skill" { } ''
      cp -r ${src}/skills/hallmark $out
      chmod -R u+w $out
      install -Dm644 ${src}/LICENSE $out/LICENSE
      find $out -name '*.md' -exec sed -i -E 's#\]\((\.\./)+(site|docs)/#](${src}/\2/#g' {} +
    '';
  # skills/shader-dev.
  minimaxSkills = inputs.minimax-skills;
  # agent-skills/web-design/build-threejs-scroll-worlds.
  mengtoSkills = inputs.mengto-skills;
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
  # refactoring-ui.
  wondelaiSkills = inputs.wondelai-skills;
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
  # <agent>/ for claude, codex and pi. Upstream's interpreter probe can't see
  # through the Nix bash wrapper and falls back to `pip`/`uv tool install`,
  # so pin it to graphifyPython. No .graphify_version stamp: without it the
  # CLI never rewrites these copies.
  graphifySkills =
    let
      share = "${pkgs.graphify}/${pkgs.python3.sitePackages}/graphify";
    in
    pkgs.runCommandLocal "graphify-skills-${pkgs.graphify.version}" { } ''
      for agent in claude codex pi; do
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
}
