{
  description = "Public clan.lol configuration (workstations, shared modules and services)";

  # This is the PUBLIC flake. It must evaluate with no credentials and no
  # private input: the infra/private fleet lives in a separate private flake
  # that inputs this one (see examples/private/ and README.md). Do not add
  # the private repo as an input here - flake inputs are fetched eagerly and
  # recorded in flake.lock, so a private input here would break public eval
  # for anyone without access. Do not use git submodules either: nix flakes
  # cannot use submodule contents reliably (they are not part of the parent
  # tree the flake copies, and clan's machine discovery expects real files).
  inputs = {
    nixpkgs.follows = "clan-core/nixpkgs";

    clan-core.url = "https://git.clan.lol/clan/clan-core/archive/main.tar.gz";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "clan-core/nixpkgs";

    import-tree.url = "github:denful/import-tree";
  };

  outputs =
    inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      # import-tree turns every .nix file under ./flake and ./modules into a
      # flake-parts module. Nothing is listed by hand; drop a file in and it
      # is wired in. Files/dirs prefixed with "_" are skipped by import-tree.
      imports = [
        inputs.clan-core.flakeModules.default
        # import-tree returns a single module covering all given trees.
        (import-tree [
          ./flake
          ./modules
        ])
      ];

      # Clan inventory for the public machines. The private flake has its own
      # clan.nix and does not import this one (see examples/private/clan.nix).
      clan.imports = [ ./clan.nix ];
    };
}
