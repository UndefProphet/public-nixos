{
  description = "PRIVATE clan.lol configuration (infra fleet) - template";

  # Copy this whole directory to the root of the private repo and replace
  # the `public` url below with the real public repo. The private flake
  # inputs the public one; the public flake never inputs this one.
  inputs = {
    nixpkgs.follows = "public/nixpkgs";

    # Public clan configuration: shared modules/ (flake.modules.nixos.*),
    # machine-modules/, clanServices/ and the clan-cli devshell bits.
    public.url = "github:UndefProphet/public-nixos";
    # For local development of both flakes side by side:
    # public.url = "path:../clan-configuration";
    # Then override per-checkout with:
    #   nix build --override-input public path:/path/to/clan-configuration '.#...'

    clan-core.url = "https://git.clan.lol/clan/clan-core/archive/main.tar.gz";
    clan-core.inputs.nixpkgs.follows = "nixpkgs";
    clan-core.inputs.flake-parts.follows = "public/flake-parts";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    import-tree.url = "github:denful/import-tree";
  };

  outputs =
    inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.clan-core.flakeModules.default
        # Reusable module exported by the public flake: systems +
        # import-tree of the public ./modules tree.
        inputs.public.flakeModules.default
        # This repo's own flake-parts modules, auto-imported the same way.
        (import-tree [ ./flake ])
      ];

      # Private inventory only. Machines/instances here are never visible
      # from the public flake.
      clan.imports = [ ./clan.nix ];
    };
}
