# Plain NixOS module applied to every public machine through the `base`
# importer instance in clan.nix. Unlike modules/example.nix this is NOT
# registered under flake.modules.nixos.* - it is referenced by path.
{ lib, ... }:
{
  networking.firewall.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # system.stateVersion is provided by clan-core (clanCore/state-version);
  # do not set it here or it conflicts.
}
