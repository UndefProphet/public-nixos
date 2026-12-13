# Core flake-parts wiring, auto-imported by import-tree from flake.nix.
# Also exports the reusable surface the private flake consumes:
#   imports = [ inputs.public.flakeModules.default ];
#   clan.modules.<name> = inputs.public.clanModules.<name>;
#   extraModules = [ inputs.public.nixosModules.<name> ];
# Consumers use these outputs instead of reaching into this repo's source
# tree by path, so the internal layout can change without breaking them.
{ inputs, lib, ... }:
{
  # Declares the flake.modules.* outputs so several files under modules/
  # can each register flake.modules.nixos.<name> and merge.
  imports = [ inputs.flake-parts.flakeModules.modules ];

  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  flake.flakeModules.default = {
    imports = [
      inputs.flake-parts.flakeModules.modules
      (inputs.import-tree [ ../modules ])
    ];

    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };

  # Clan services exported for other clans (registered from the consumer's
  # clan.nix as clan.modules.<name>). One definition, many inventories.
  flake.clanModules = {
    example = lib.modules.importApply ../clanServices/example { inherit lib; };
  };

  # Plain NixOS modules exported for clan instances' extraModules in other
  # flakes (machine-modules/, referenced here by path exactly once).
  flake.nixosModules.base = ../machine-modules/base.nix;
}
