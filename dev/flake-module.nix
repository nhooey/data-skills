{
  inputs,
  self,
  ...
}:
{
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
        text = builtins.readFile ../scripts/skills-dev.sh;
      };
    in
    {
      checks = {
        # Building the aggregate builds every skill package.
        skills = self.packages.${system}.agent-skills-nhooey-data-all;
        skill-frontmatter = pkgs.runCommand "skill-frontmatter" { nativeBuildInputs = [ pkgs.yq-go ]; } ''
          ${pkgs.bash}/bin/bash ${../scripts/skill-frontmatter.sh} ${../skills}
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
              SKILL_FRONTMATTER = ../scripts/skill-frontmatter.sh;
              SKILLS_DIR = ../skills;
              SKILLS_DEV = pkgs.lib.getExe skills-dev;
            }
            ''
              bats ${../tests}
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
}
