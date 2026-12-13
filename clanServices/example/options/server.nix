{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options = {
    motd = mkOption {
      type = types.str;
      default = "hello from clan";
      description = "Message written to /etc/motd.";
    };

    package = mkOption {
      type = types.str;
      default = "hello";
      description = "Name of the package (from nixpkgs) to install.";
    };
  };
}
