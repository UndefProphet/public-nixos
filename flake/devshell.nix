{ ... }:
{
  perSystem =
    { pkgs, inputs', ... }:
    {
      formatter = pkgs.nixfmt-tree;

      devShells.default = pkgs.mkShell {
        packages = [
          inputs'.clan-core.packages.clan-cli
          pkgs.nixd
          pkgs.nil
          pkgs.nix-inspect
          # sops/age CLIs for `clan secrets ...`; the encrypted files
          # themselves live in vars/ (public-safe, age-encrypted).
          pkgs.sops
          pkgs.age
        ];
      };
    };
}
