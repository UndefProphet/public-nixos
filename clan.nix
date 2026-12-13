# Public clan inventory: machines/instances that are safe to publish.
# Private inventory (infra fleet, secrets layout, addresses) lives in the
# private repo's own clan.nix - it reuses clanServices/example from here via
# importApply on the public flake input (see examples/private/clan.nix).
{ lib, self, ... }:
{
  # Unique among all clans you want to use together.
  meta.name = "public";
  meta.domain = "public";

  modules = {
    # The shared clan service, via the flake output exported in
    # flake/flake-parts.nix — the same reference the private flake uses
    # (self.inputs.public.clanModules.example).
    "example" = self.clanModules.example;
  };

  inventory = {
    machines = {
      example-1 = {
        deploy.targetHost = "root@example-1.example.invalid";
        deploy.buildHost = "localhost";
        tags = [ "nixos" ];
      };
    };

    instances = {
      # Applied to every public machine. extraModules are plain NixOS modules
      # (paths) - this is the clan-native way to share machine config, as in
      # the infra repo's `base` importer instance.
      base = {
        module.name = "importer";
        roles.default.tags = [ "nixos" ];
        roles.default.extraModules = [
          # Plain NixOS modules live outside the import-tree'd ./modules
          # tree (those files are flake-parts modules registering
          # flake.modules.nixos.*); referenced here via the exported
          # nixosModules output (see flake/flake-parts.nix).
          self.nixosModules.base
        ];
      };

      example = {
        module = {
          name = "example";
          input = "self";
        };

        roles.server.tags.all = { };
        roles.server.settings.motd = "hello from the public clan";
        roles.server.settings.package = "hello";
      };

      # NOTE: the usual `sshd` and `user-root` service instances are not
      # enabled here on purpose: they need generated clan vars
      # (`clan vars generate`, files under vars/) before the machine config
      # fully evaluates, which a fresh template clone does not have yet.
      # Re-enable them (as in the infra repo's clan.nix) once vars are
      # generated for the real machines.
    };
  };

  # Clan auto-imports machines/<name>/{configuration,disko,hardware-configuration}.nix
  # for each inventory machine. This declaration registers the machine; the
  # configuration itself lives in machines/example-1/.
  machines.example-1 = { ... }: { };
}
