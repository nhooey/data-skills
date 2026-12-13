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
      inputs.nixpkgs.follows = "nixpkgs";
    };
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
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
        inputs.devshell.flakeModule
        inputs.treefmt-nix.flakeModule
      ];

      perSystem =
        { system, pkgs, ... }:
        let
          # The repository's own commands as one tool: a dev shell command,
          # and the tool its bats tests run in `nix flake check`.
          skills-dev = pkgs.writeShellApplication {
            name = "skills-dev";
            runtimeInputs = with pkgs; [
              bash
              bats
              git
              gnused
              yq-go
            ];
            text = builtins.readFile ./scripts/skills-dev.sh;
          };
        in
        {
          packages = base.packages.${system};
          apps = base.apps.${system};

          checks = {
            # Building the aggregate builds every skill package.
            skills = base.packages.${system}.agent-skills-nhooey-data-all;
            skill-frontmatter = pkgs.runCommand "skill-frontmatter" { nativeBuildInputs = [ pkgs.yq-go ]; } ''
              ${pkgs.bash}/bin/bash ${./checks/skill-frontmatter.sh} ${./skills}
              touch $out
            '';
            # The bats tests: that check's on fixture skills, and skills-dev's.
            tests =
              pkgs.runCommand "tests"
                {
                  nativeBuildInputs = [
                    pkgs.bats
                    pkgs.yq-go
                  ];
                  SKILL_FRONTMATTER = ./checks/skill-frontmatter.sh;
                  SKILLS_DIR = ./skills;
                  SKILLS_DEV = pkgs.lib.getExe skills-dev;
                }
                ''
                  bats ${./tests}
                  touch $out
                '';
          };

          devshells.default = {
            name = "data-skills";
            motd = ''

              🚀 Entering data-skills dev shell — run `menu` for commands
            '';
            commands = [
              # ci
              {
                category = "ci";
                name = "check";
                help = "Run nix flake check";
                command = "nix flake check";
              }

              # dev
              {
                category = "dev";
                name = "fmt";
                help = "Format the tree with treefmt";
                command = "nix fmt";
              }
              {
                category = "dev";
                name = "skills-dev";
                help = "build: build skills; lint: check SKILL.md frontmatter; test: run the bats tests";
                package = skills-dev;
              }

              # maintenance
              {
                category = "maintenance";
                name = "update-flake";
                help = "Update flake.lock";
                command = "nix flake update";
              }
            ];
          };

          treefmt = {
            projectRootFile = "flake.nix";
            programs.nixfmt.enable = true;
            programs.shfmt.enable = true;
            programs.yamlfmt.enable = true;
          };
        };
    };
}
