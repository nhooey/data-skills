{
  description = "data-skills: Agent skills for handling data honestly (figures from queries, measuring before concluding, DuckDB for ad-hoc queries, dated and sourced prices) as a Nix flake.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default";

    # `agent-skills-nix` is the builder library, not a skill — it turns skill
    # directories into installable flakes and aggregates them.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      flake-parts,
      agent-skills-nix,
      ...
    }@inputs:
    let
      # The skills this repo outputs: every skill under ./skills built into
      # per-skill packages plus the base install/preview apps.
      base = agent-skills-nix.lib.mkAllSkillsFlake {
        inherit nixpkgs;
        source = {
          owner = "nhooey";
        };
        skillsDir = ./skills;
        packagePrefix = "agent-skill-";
        # Each skill dir carries the `data-` topic prefix
        # (e.g. `data-hygiene`), so per-skill keys read
        # `agent-skill-nhooey-<skill>`. The aggregate key derives from the
        # owner namespace alone, so name it explicitly to match the sibling
        # repos' `agent-skills-nhooey-<topic>-all` convention.
        name = "agent-skills-nhooey-data-all";
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = [
        inputs.flake-parts.flakeModules.partitions
      ];

      partitionedAttrs = {
        checks = "dev";
        devShells = "dev";
        formatter = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module = {
          imports = [ ./dev/flake-module.nix ];
        };
      };

      perSystem =
        { system, ... }:
        {
          packages = base.packages.${system};
          apps = base.apps.${system};
        };
    };
}
