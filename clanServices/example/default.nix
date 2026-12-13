# Example clan service, shared between the public clan and the private one.
# The private repo registers this same directory via
#   lib.modules.importApply (inputs.public + "/clanServices/example") { inherit lib; }
# so the service definition changes once, in public.
{ lib, ... }:
{
  _class = "clan.service";

  manifest = {
    name = "example";
    description = "Example service: installs a package and writes its motd setting to /etc/motd.";
    categories = [ "System" ];
    readme = ''
      Minimal clan.service: one role (`server`), settings declared in
      options/server.nix, implementation in server.nix wired through
      importApply in perInstance.
    '';
  };

  roles.server = {
    description = "Runs the example service on the machine.";
    interface = ./options/server.nix;

    perInstance =
      perInstance:
      {
        nixosModule =
          { config, pkgs, lib, ... }:
          let
            args = {
              inherit (perInstance) instanceName machine roles settings;
              inherit config lib pkgs;
            };
          in
          {
            imports = [
              (lib.modules.importApply ./server.nix args)
            ];
          };
      };
  };
}
