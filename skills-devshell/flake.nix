{
  description = "data-skills dev-shell skill set — an isolated sub-flake invoked at RUNTIME by the root devShell, never a root input. The skill sources live only in THIS flake's lock, so the root data-skills stays a leaf with zero skill inputs and transitive consumers never drag the skill mesh in.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    # `agent-skills-nix` is the builder library, not a skill — it provides
    # `mkDevshellSkillsFlake`.
    agent-skills-nix = {
      url = "github:nhooey/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # agent-skills-nixpkgs' per-family skill combinations, surfaced through their own
    # subdir flake so a combination stays re-composable as a source.
    agent-skills-nixpkgs-combinations = {
      url = "github:nhooey/agent-skills-nixpkgs?dir=sources/combinations";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        agent-skill-flake.follows = "agent-skills-nix";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      agent-skills-nix,
      agent-skills-nixpkgs-combinations,
      ...
    }@inputs:
    agent-skills-nix.lib.mkDevshellSkillsFlake {
      inherit nixpkgs;
      systems = import inputs.systems;
      name = "data-skills-devshell";
      envName = "data-skills-data-skills-devshell";
      packagePrefix = "agent-skill-";
      sources = [
        # The skill-collections family's combination, the one skill source:
        # data-skills uses no language or tool the rest of its family doesn't.
        { source = agent-skills-nixpkgs-combinations.combinations.skill-collections; }
      ];
    };
}
