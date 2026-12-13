# Core flake-parts wiring, auto-imported by import-tree from flake.nix.
# Also exports the reusable module the private flake imports:
#   imports = [ inputs.public.flakeModules.default ];
# That gives the private flake the same systems and the public ./modules
# (registered as flake.modules.nixos.*) without listing files twice.
{ inputs, lib, ... }:
{
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  flake.flakeModules.default = {
    imports = [ (inputs.import-tree [ ../modules ]) ];

    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}
