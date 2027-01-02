# 12 - Flake module contract

Ojuny tools find generated modules by their flake module name:

- `flake.modules.nixos.system-configuration`
- `flake.modules.nixos.users`
- `flake.modules.nixos.host-imports`
- `flake.modules.nixos.system-hardware`
- `flake.modules.nixos.system-bootloader`
- `flake.modules.nixos.system-hardware-quirks`
- `flake.nixosConfigurations.<host>`

The fallback paths remain under `modules/` for a flattened fork.

The template exposes the preparation apps:

- `prepare-repo`
- `regenerate-hardware`
- `seed-home`
- `ojuny-bootorder`
- `setup`
- `check`

`ojuny.repoPath` is projected to `/etc/ojuny/flake-path` and exported as
`OJUNY_REPO_PATH`. Annotated options stay in a plain attribute set or directly
inside `lib.mkIf`.

Every template declares its own upstream URL through `ojuny.flakeUpstream` in
its generated configuration module. Maintainers set that value to their own
mainline repository; forks inherit it unchanged. When non-empty, the system
projects it to `/etc/ojuny/flake-upstream` as one URL followed by a newline,
mode `0644`; empty omits the file. Tools resolve upstream as: explicit
`upstream` git remote, host direct fork parent metadata,
`/etc/ojuny/flake-upstream` for the installed flake, saved selection, then
manual entry. No repository organization or template URL is hardcoded.
`prepare-repo --upstream-url <url>` writes the value when creating a new
configuration module and preserves an existing assignment when omitted.
