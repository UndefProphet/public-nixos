# Turns a plain attrset of SSH targets into programs.ssh.hosts/knownHosts.
#
# This module is public and contains no fleet knowledge: the target list is
# supplied by the consuming machine's configuration (conf.sshTargets). The
# private flake feeds it the real fleet (see ../private/targets.nix); the
# public example machine simply leaves it empty.
{ lib, ... }:
{
  flake.modules.nixos.sshTargets =
    { config, lib, ... }:
    let
      cfg = config.conf.sshTargets;

      targetType = lib.types.submodule {
        options = {
          hostName = lib.mkOption {
            type = lib.types.str;
            description = "Hostname or IP to connect to.";
          };

          user = lib.mkOption {
            type = lib.types.str;
            default = "root";
          };

          port = lib.mkOption {
            type = lib.types.nullOr lib.types.port;
            default = null;
          };

          proxyJump = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "SSH ProxyJump target, e.g. root@bastion.example.invalid.";
          };

          identityFile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };

          publicKey = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Host public key; when set, also emitted into programs.ssh.knownHosts.";
          };
        };
      };

      hosts = cfg |> lib.mapAttrs (
        _: t:
        { HostName = t.hostName; } // lib.optionalAttrs (t.proxyJump != null) { ProxyJump = t.proxyJump; }
        // lib.optionalAttrs (t.port != null) { Port = t.port; }
        // lib.optionalAttrs (t.identityFile != null) { IdentityFile = t.identityFile; }
      );

      withKeys = cfg |> lib.filterAttrs (_: t: t.publicKey != null);
      hostKeys = withKeys |> lib.mapAttrsToList (
        _: t: lib.nameValuePair t.hostName { inherit (t) publicKey; }
      );
      portKeys =
        withKeys
        |> lib.mapAttrsToList (
          _: t:
          lib.optionals (t.port != null) [
            (lib.nameValuePair "[${t.hostName}]:${toString t.port}" { inherit (t) publicKey; })
          ]
        )
        |> lib.concatLists;
      knownHosts = lib.listToAttrs (hostKeys ++ portKeys);
    in
    {
      options.conf.sshTargets = lib.mkOption {
        type = lib.types.attrsOf targetType;
        default = { };
        description = "SSH targets rendered into programs.ssh.hosts (and knownHosts when a publicKey is given).";
      };

      config = lib.mkIf (cfg != { }) {
        programs.ssh.hosts = hosts;
        programs.ssh.knownHosts = knownHosts;
      };
    };
}
