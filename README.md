# clan-configuration (public) + clan-private (private)

Two clan.lol flakes, one direction of dependency:

```
public  (this repo)  ---inputs--->  nothing private
private (separate repo) ---inputs---> public
```

The public flake holds the reusable core: `flake/` (flake-parts modules),
`modules/` (`flake.modules.nixos.*` registry), `machine-modules/` (plain
NixOS modules clan instances reference by path), `clanServices/` (clan
services), and the public machines in `machines/` + inventory in `clan.nix`.

The private flake holds everything that must not be published: the infra
fleet's inventory (addresses, roles, instance settings), private machines
under `machines/`, private plain modules, sops/vars, and any service defined
only there. It inputs this repo and reuses its modules/services by path.

## Why not git submodules, and why not a private input here

- **Submodules**: nix flakes copy the git-tracked tree of the flake source;
  submodule contents are a separate repo mounted at a path and are not
  usable as flake source files (clan also discovers `machines/<name>/` by
  walking the flake dir). You end up fighting both tools.
- **Private input in the public flake**: flake inputs are fetched eagerly
  and pinned in `flake.lock`. A private input in the public flake breaks
  evaluation for anyone without access (CI, a fresh clone, a public
  builder) and leaks the private repo's lock entry into the public repo.
  "Optional" inputs do not exist in flakes.
- **Private flake inputs public** (chosen): the public flake evaluates
  standalone with zero credentials; the private flake is the only place
  that needs SSH access to both repos. Shared definitions live in public
  and are referenced from private via the public flake's exported
  outputs (`self.inputs.public.clanModules.<name>`,
  `self.inputs.public.nixosModules.<name>`; clan inventory modules
  receive `self`, not `inputs`) — never by reaching into the public
  source tree by path, so public's internal layout can move freely.

Trade-off to know: clan discovers machines from the *evaluating* flake's
`machines/` directory, so each repo owns its own machines. Shared things
are modules and clan services (referenced by path in the inventory), not
whole machine configurations.

## Layout (public)

| Path | Contents |
|---|---|
| `flake.nix` | clan-core + flake-parts + import-tree; `clan.imports = [ ./clan.nix ]` |
| `flake/` | flake-parts modules, auto-imported by import-tree: systems + the reusable `flake.flakeModules.default` export (`flake/flake-parts.nix`), devshell (`flake/devshell.nix`) |
| `modules/` | NixOS modules registered as `flake.modules.nixos.<name>`, options under `conf.*` (your nixos-configuration style). Auto-imported; `_`-prefixed files are skipped |
| `machine-modules/` | Plain NixOS modules referenced by path from clan inventory instances (`extraModules`), infra-repo style. Kept out of `modules/` because import-tree would feed them to flake-parts |
| `clanServices/<name>/` | Clan services (`_class = "clan.service"`, roles + `options/` + per-instance `nixosModule`) |
| `clan.nix` | Public inventory: `meta`, `modules` (service registry), `machines`, `instances` |
| `machines/<name>/` | Per-machine config; clan auto-imports `configuration.nix`, `disko.nix`, `hardware-configuration.nix` |
| `examples/private/` | Template for the private repo root: copy to a new private repo, point its `public` input at this repo |

Auto-import rules: drop a `.nix` file in `flake/` or `modules/` and it is
wired in by `import-tree` -- nothing is listed by hand in `flake.nix`.

## Layout (private, template in `examples/private/`)

The instantiated repos are
`github.com/UndefProphet/public-nixos` (public, this repo) and
`github.com/UndefProphet/infrastructure-nixos` (private, from
`examples/private/`). To (re)create the private repo from the template:

1. Copy `examples/private/` to the root of the private repo. Its
   `inputs.public.url` already points at `github:UndefProphet/public-nixos`.
   For local co-development:
   `--override-input public path:/path/to/clan-configuration`.
2. Replace the example machine/instance in its `clan.nix` with the real
   fleet inventory (e.g. port `think-1..5`, the `cluster` service instance
   and its settings from the infra repo).
3. Port private-only services into its `clanServices/`, private plain
   NixOS modules into its `machine-modules/`, machines into `machines/`,
   and secrets into `sops/` + `vars/` (age-encrypted; still keep the repo
   private - metadata and public keys leak less, but inventory does).
4. `git init`, add, commit; `nix flake lock` to pin `public`.

Shared-but-moved definitions: if a service/module exists in both the old
infra repo and here, keep the definition in exactly one place (public if
shareable, private if not) and reference it, don't copy it.

## Usage

Public standalone (no credentials needed):

```bash
nix flake check                       # evals everything, incl. machine configs
nix eval '.#nixosConfigurations.example-1.config.networking.hostName'
nix develop                           # clan-cli devshell
clan machines list
```

Private repo (needs access to both repos):

```bash
nix flake check
nix eval '.#nixosConfigurations.svc-1.config.networking.hostName'
clan machines list
clan machines update svc-1            # only when explicitly deploying
```

Bumping the public flake inside the private repo is a normal
`nix flake update public` there; the public repo never changes for a
private-only edit.

## Notes

- New files must be `git add`ed before `nix eval`/`nix flake check` sees
  them: the flake source filter only reads git-tracked files.
- Secrets: use clan's sops integration (`clan secrets set ...`); encrypted
  files can safely live in either repo, but the infra fleet's layout stays
  private regardless.
- `meta.name`/`meta.domain` in each `clan.nix` must be unique among the
  clans used together (`public` here, `private` in the template).
