# Auto-imported by clan for machine `example-1` (declared in clan.nix).
# Hardware/disko files alongside this one (hardware-configuration.nix,
# disko.nix, facter.json) are picked up the same way when present.
{ ... }:
{
  # Normally written by nixos-generate-config into hardware-configuration.nix;
  # set explicitly here so the example evaluates without one.
  nixpkgs.hostPlatform = "x86_64-linux";

  networking.hostName = "example-1";

  # Placeholders so the template evaluates standalone. Replace with the
  # real hardware-configuration.nix / disko.nix (auto-imported by clan when
  # present next to this file) for an actual machine.
  fileSystems."/".device = "/dev/disk/by-label/nixos";
  fileSystems."/".fsType = "ext4";
  boot.loader.systemd-boot.enable = true;

  # The `example` clan service instance (clan.nix) already sets /etc/motd;
  # nothing else is required for this machine to evaluate.
}
