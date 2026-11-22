{
  description = "FLAKES";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent.url = "github:NousResearch/hermes-agent/v0.23.0";
    # Zen isn't in nixpkgs; this flake wraps the official upstream release binaries.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # Codex CLI from official release binaries; bump with flakes/codex/update.sh.
    codex = {
      url = "path:./flakes/codex";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Agent skills (modules/home/dev/ai/ai/skill-sources.nix); `make update`
    # moves them to upstream HEAD.
    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };
    awesome-design-md = {
      url = "github:VoltAgent/awesome-design-md";
      flake = false;
    };
    codex-plugin-cc = {
      url = "github:openai/codex-plugin-cc";
      flake = false;
    };
    design-dna = {
      url = "github:zanwei/design-dna";
      flake = false;
    };
    diagram-design = {
      url = "github:cathrynlavery/diagram-design";
      flake = false;
    };
    emil-skills = {
      url = "github:emilkowalski/skills";
      flake = false;
    };
    frontend-slides = {
      url = "github:zarazhangrui/frontend-slides";
      flake = false;
    };
    genjutsu = {
      url = "github:AThevon/genjutsu";
      flake = false;
    };
    gsap-skills = {
      url = "github:greensock/gsap-skills";
      flake = false;
    };
    hallmark = {
      url = "github:nutlope/hallmark";
      flake = false;
    };
    humanizer = {
      url = "github:blader/humanizer";
      flake = false;
    };
    mengto-skills = {
      url = "github:MengTo/Skills";
      flake = false;
    };
    minimax-skills = {
      url = "github:MiniMax-AI/skills";
      flake = false;
    };
    motion-design-skill = {
      url = "github:LottieFiles/motion-design-skill";
      flake = false;
    };
    onetake = {
      url = "github:feitangyuan/onetake";
      flake = false;
    };
    playwright-cli = {
      url = "github:microsoft/playwright-cli";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    security-audit-skill = {
      url = "github:cloudflare/security-audit-skill";
      flake = false;
    };
    # Tag must match the seo CLI in pkgs/seo; bump both together.
    seo-skill = {
      url = "github:iannuttall/seo/v0.25.0";
      flake = false;
    };
    stop-slop = {
      url = "github:hardikpandya/stop-slop";
      flake = false;
    };
    taste-skill = {
      url = "github:Leonxlnx/taste-skill";
      flake = false;
    };
    threejs-skills = {
      url = "github:CloudAI-X/threejs-skills";
      flake = false;
    };
    transitions-dev = {
      url = "github:Jakubantalik/transitions.dev";
      flake = false;
    };
    typesafe-ai-skills = {
      url = "github:typesafe-ai/skills";
      flake = false;
    };
    ui-ux-pro-max-skill = {
      url = "github:nextlevelbuilder/ui-ux-pro-max-skill";
      flake = false;
    };
    vercel-agent-skills = {
      url = "github:vercel-labs/agent-skills";
      flake = false;
    };
    wondelai-skills = {
      url = "github:wondelai/skills";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      nixosModules.server = ./modules/server;
      checks.${system}.server = import ./tests/server.nix { flake = self; };

      nixosConfigurations = {
        server = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [ ./hosts/server/configuration.nix ];
        };

        default = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/default/configuration.nix
            {
              environment.systemPackages = [ ];
            }
          ];
        };

        wsl = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [ ./hosts/wsl/configuration.nix ];
        };

        loqe = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/loqe/configuration.nix
            {
              environment.systemPackages = [ ];
            }
          ];
        };
      };

      homeConfigurations = {
        daniel = home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit system; };
          extraSpecialArgs = { inherit inputs; };
          modules = [ ./modules/home/home.nix ];
        };
      };
    };
}
