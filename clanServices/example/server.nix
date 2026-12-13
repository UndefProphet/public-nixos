{ instanceName, machine, settings, config, pkgs, lib, ... }:
{
  environment = {
    etc."motd".text = lib.mkDefault settings.motd;
    systemPackages = [
      (lib.getAttr settings.package pkgs)
    ];
  };
}
