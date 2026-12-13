# Example NixOS module in the nixos-configuration style: registered under
# flake.modules.nixos.*, options under conf.*, auto-imported via import-tree.
# This file is a flake-parts module, NOT a plain NixOS module - do not put it
# in a clan instance's extraModules (that slot takes plain NixOS modules,
# see machine-modules/base.nix). To use flake.modules.nixos.* entries on a clan
# machine, import them from the machine's configuration.nix by path through
# the flake input, or promote the module to a plain file and reference it
# from the inventory instance instead (the infra repo's pattern).
{ lib, ... }:
{
  flake.modules.nixos.example =
    { config, pkgs, ... }:
    let
      cfg = config.conf.example;
    in
    {
      options.conf.example = {
        enable = lib.mkEnableOption { };
        motd = lib.mkOption {
          type = lib.types.str;
          default = "example";
          description = "Message of the day shown at login.";
        };
      };

      config = lib.mkIf cfg.enable {
        environment = {
          etc."motd".text = cfg.motd;
          systemPackages = [ pkgs.hello ];
        };
      };
    };
}
