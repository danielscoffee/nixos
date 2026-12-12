{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  src = import ./skill-sources.nix { inherit pkgs inputs; };
  agents = import ./agents.nix { inherit lib pkgs; };
  sandbox = import ./sandbox.nix { inherit lib pkgs; };
  rea = pkgs.callPackage ../../../../../pkgs/rea/package.nix { };
in
{
  home.file.".pi/agent/skills" = {
    force = true;
    recursive = true;
    source = src.mkSkills {
      name = "pi-shared-skills";
      skillsHome = "~/.pi/agent/skills";
      graphifyAgent = "pi";
      includeRea = true;
    };
  };
  home.file.".pi/agent/mcp.json" = {
    force = true;
    text = builtins.toJSON {
      mcpServers.rea = {
        command = lib.getExe rea;
        args = [ "mcp" ];
      };
    };
  };

  home.file.".pi/agent/extensions/jev.ts".source = ./pi/extensions/jev.ts;

  home.file.".pi/agent/extensions/rtk.ts" = {
    force = true;
    text = ''
      // RTK Pi extension — rewrites bash commands to use rtk for token savings.
      // Requires: rtk >= 0.23.0 in PATH.
      //
      // This is a thin delegating extension: all rewrite logic lives in `rtk rewrite`,
      // which is the single source of truth (src/discover/registry.rs).
      // To add or change rewrite rules, edit the Rust registry — not this file.
      //
      // Exit code contract for `rtk rewrite`:
      //   0 + stdout  Rewrite found → mutate command
      //   1           No RTK equivalent → pass through unchanged
      //   3 + stdout  Rewrite (advisory) → mutate command

      import type { ExtensionAPI } from "@earendil-works/pi-coding-agent"
      import { isToolCallEventType } from "@earendil-works/pi-coding-agent"

      const REWRITE_TIMEOUT_MS = 2_000
      const MIN_SUPPORTED_RTK_MINOR = 23

      // Parse "X.Y.Z" semver, return [major, minor, patch] or null.
      function parseSemver(raw: string): [number, number, number] | null {
        const m = raw.trim().match(/(\d+)\.(\d+)\.(\d+)/)
        if (!m) return null
        return [parseInt(m[1], 10), parseInt(m[2], 10), parseInt(m[3], 10)]
      }

      // Calls `rtk rewrite`; returns the rewritten command or null (pass through).
      async function rewriteCommand(
        pi: ExtensionAPI,
        cmd: string,
        signal?: AbortSignal
      ): Promise<string | null> {
        const result = await pi.exec("rtk", ["rewrite", cmd], {
          timeout: REWRITE_TIMEOUT_MS,
          signal,
        })
        if (result.killed) return null
        if (result.code !== 0 && result.code !== 3) return null
        return result.stdout.trim() || null
      }

      export default async function (pi: ExtensionAPI) {
        // Probe rtk version at load time; disables extension if missing or too old.
        const ver = await pi.exec("rtk", ["--version"], { timeout: REWRITE_TIMEOUT_MS })
        if (ver.code !== 0) {
          console.warn("[rtk] rtk binary not found in PATH — extension disabled")
          return
        }

        // Warn and bail if rtk predates 0.23.0 (when `rtk rewrite` was introduced).
        const parsed = parseSemver(ver.stdout.replace(/^rtk\s+/, ""))
        if (parsed) {
          const [major, minor] = parsed
          if (major === 0 && minor < MIN_SUPPORTED_RTK_MINOR) {
            console.warn(`[rtk] rtk ''${ver.stdout.trim()} is too old (need >= 0.23.0) — extension disabled`)
            return
          }
        }

        pi.on("tool_call", async (event, ctx) => {
          try {
            if (!isToolCallEventType("bash", event)) return

            const cmd = event.input.command
            if (typeof cmd !== "string" || cmd.trim() === "") return

            if (cmd.startsWith("rtk ")) return
            if (process.env.RTK_DISABLED === "1") return

            // Delegate to RTK.
            const rewritten = await rewriteCommand(pi, cmd, ctx.signal)
            if (rewritten && rewritten !== cmd) {
              event.input.command = rewritten
            }
          } catch (err) {
            // Fail open: never block execution on an unexpected error.
            console.warn("[rtk] unexpected error in tool_call handler; passing through command", err)
            return
          }
        })
      }
    '';
  };

  home.file.".pi/agent/AGENTS.md" = {
    force = true;
    source = ./pi/AGENTS.md;
  };
  home.file.".pi/agent/agents" = {
    force = true;
    recursive = true;
    source = agents.piDir;
  };
  home.file.".pi/agent/prompts/autonomous.md" = {
    force = true;
    source = ./pi/prompts/autonomous.md;
  };
  home.file.".pi/agent/prompts/grill.md" = {
    force = true;
    source = ./pi/prompts/grill.md;
  };
  home.file.".pi/agent/prompts/repo-health.md" = {
    force = true;
    source = ./pi/prompts/repo-health.md;
  };
  home.file.".pi/agent/prompts/security-audit.md" = {
    force = true;
    source = ./pi/prompts/security-audit.md;
  };

  programs.pi-coding-agent = {
    enable = true;
    # Runs inside the bubblewrap sandbox; ~/.playwright and
    # awesome-design-md feed skills.
    package = sandbox.wrap {
      package = pkgs.pi-coding-agent;
      rw = [
        ".pi"
        ".local/share/rtk"
      ];
      ro = [
        ".playwright"
        ".local/share/awesome-design-md"
      ];
    };

    extraPackages = with pkgs; [
      nil
      basedpyright
      gopls
      jdt-language-server
      typescript
      nodejs
      bun
      src.playwrightCli
      rtk
      git
      ripgrep
      fd
      jq
    ];

    settings = {
      defaultProjectTrust = "ask";
      defaultProvider = "openai-codex";
      defaultModel = "gpt-6.2-sol";
      defaultThinkingLevel = "xhigh";

      packages = [
        "npm:pi-caveman@1.0.12"
        "npm:pi-superpowers@0.2.0"
        "npm:pi-web-access@0.48.0"
        "npm:pi-subagents@0.90.0"
        "npm:pi-lens@4.6.1"
        "npm:pi-powerline-footer@0.22.0"
        "npm:@ayulab/pi-rewind@0.4.6"
        "npm:@dietrichgebert/ponytail@5.3.3"
        "npm:pi-advisor@0.3.0"
      ];
    };
  };
}
