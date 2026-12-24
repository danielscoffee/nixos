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
    affectui = {
      url = "github:flohoeller/affectui";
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
    dimensional-drawing = {
      url = "github:enesozturk/dimensional-drawing";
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
    gsap-skills = {
      url = "github:greensock/gsap-skills";
      flake = false;
    };
    humanizer = {
      url = "github:blader/humanizer";
      flake = false;
    };
    logo-design-skill = {
      url = "github:kaankiziltug/logo-design-skill";
      flake = false;
    };
    make-interfaces-feel-better = {
      url = "github:jakubkrehel/make-interfaces-feel-better";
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
    remotion-skills = {
      url = "github:remotion-dev/skills";
      flake = false;
    };
    security-audit-skill = {
      url = "github:cloudflare/security-audit-skill";
      flake = false;
    };
    # Tag must match the seo CLI in pkgs/seo; bump both together.
    seo-skill = {
      url = "github:iannuttall/seo/v0.70.3";
      flake = false;
    };
    smintfy-skills = {
      url = "github:Smintfy/skills";
      flake = false;
    };
    taste-skill = {
      url = "github:Leonxlnx/taste-skill";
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
    vercel-agent-skills = {
      url = "github:vercel-labs/agent-skills";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      mkHost =
        configuration:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [ configuration ];
        };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      nixosModules.server = ./modules/server;

      nixosConfigurations = {
        server = mkHost ./hosts/server/configuration.nix;
        default = mkHost ./hosts/default/configuration.nix;
        wsl = mkHost ./hosts/wsl/configuration.nix;
        loqe = mkHost ./hosts/loqe/configuration.nix;
      };

      homeConfigurations.daniel = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        extraSpecialArgs = { inherit inputs; };
        modules = [ ./modules/home/home.nix ];
      };
    };
}
