# Third-party agent skills shared by Pi, Claude Code and Codex. Most are
# `flake = false` inputs in flake.nix; impeccable and create-readme are
# pinned here by hand.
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
        rev = "b49177d32788f2dc585c42831d845dacf1ebed2c";
        hash = "sha256-vtmRhNPnX974JYvn5BKXeJ1JpBusS/0O57zTPVxbJPg=";
      };
      engineVersion = "0.1.27";
      engines = {
        x86_64-linux = {
          arch = "linux-x64";
          hash = "sha256-QdZulFvN/FYABbYa0LayMSsSSJADkmLy5jMi7ycJzP0=";
        };
        aarch64-linux = {
          arch = "linux-arm64";
          hash = "sha256-bOthiMgK20tPzAch5nfiEk15W44kNZmtDXvqMzabLJw=";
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
  # Upstream ships this as a plugin and resolves its search tool through
  # $CLAUDE_PLUGIN_ROOT; as a plain skill, point those paths at the skill
  # itself. Its test suite stays out.
  uiUxProMaxSkill =
    let
      src = inputs.ui-ux-pro-max-skill;
    in
    pkgs.runCommandLocal "ui-ux-pro-max-skill" { } ''
      cp -r ${src}/.claude/skills/ui-ux-pro-max $out
      chmod -R u+w $out
      rm -r $out/scripts/tests
      substituteInPlace $out/SKILL.md \
        --replace-fail '"''${CLAUDE_PLUGIN_ROOT}/.claude/skills/ui-ux-pro-max/' "\"$out/"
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
