# Auto-imported by clan for machine `svc-1` (declared in this repo's
# clan.nix). Private machines only ever exist in the private repo; the
# public flake knows nothing about them.
{ ... }:
{
  nixpkgs.hostPlatform = "x86_64-linux";

  networking.hostName = "svc-1";

  # Placeholders; replace with real hardware-configuration.nix / disko.nix.
  fileSystems."/".device = "/dev/disk/by-label/nixos";
  fileSystems."/".fsType = "ext4";
  boot.loader.systemd-boot.enable = true;
}
