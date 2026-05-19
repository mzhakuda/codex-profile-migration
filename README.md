# Codex Profile Migration

Portable Codex setup bundles organized for reuse and possible storage in a dedicated repo.

## Layout

- `profiles/macos/`
  Unpacked migration bundle for another macOS machine.

- `profiles/wsl2/`
  Unpacked migration bundle for running Codex inside WSL2 on Windows.

- `archives/macos.tar.gz`
  Compressed archive of the macOS bundle.

- `archives/wsl2.tar.gz`
  Compressed archive of the WSL2 bundle.

## Which one to use

- If the target machine is Windows with WSL2, use `profiles/wsl2/`.
- If the target machine is another Mac, use `profiles/macos/`.

## Restore

WSL2:

```bash
cd profiles/wsl2
./restore-codex-profile-wsl2.sh
```

macOS:

```bash
cd profiles/macos
./restore-codex-profile.sh
```

## Repo notes

- The unpacked `profiles/` folders are the repo-friendly source of truth.
- The `archives/` files are convenience exports and are ignored by default.
- `archives/macos.tar.gz` is over GitHub's normal `100 MB` file limit, so do not commit it unless you use another storage path such as Releases or Git LFS.

## Current recommendation

For your Windows machine, use only the WSL2 profile unless you still want to keep the macOS variant for future reuse.
