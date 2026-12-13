# Private clan inventory: machines, addresses and service instances that
# must not be published. Shared definitions come from the public flake.
# Clan inventory modules are called with { lib, self, ... } (no `inputs`).
{ lib, self, ... }:
{
  # Must differ from the public clan's meta.name/domain.
  meta.name = "private";
  meta.domain = "private";

  modules = {
    # Same clan service as the public clan, registered from the public
    # flake input. One definition, two inventories.
    "example" =
      lib.modules.importApply (self.inputs.public + "/clanServices/example") { inherit lib; };

    # A purely private service would live in ./clanServices/ in this repo
    # and be registered the same way with a local path.
  };

  inventory = {
    machines = {
      svc-1 = {
        deploy.targetHost = "root@10.0.2.11";
        deploy.buildHost = "localhost";
        tags = [ "nixos" ];
      };
    };

    instances = {
      # Plain NixOS modules from the public repo, applied by path.
      base = {
        module.name = "importer";
        roles.default.tags = [ "nixos" ];
        roles.default.extraModules = [
          (self.inputs.public + "/machine-modules/base.nix")
          # ./machine-modules/secret-hardening.nix  # private-only additions
        ];
      };

      example = {
        module = {
          name = "example";
          input = "self";
        };

        roles.server.machines.svc-1.settings = {
          motd = "hello from the private clan";
          package = "hello";
        };
      };
    };
  };

  machines.svc-1 = { ... }: { };
}
