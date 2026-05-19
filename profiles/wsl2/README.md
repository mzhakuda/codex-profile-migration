# Codex Migration Bundle for WSL2

This bundle is rebuilt specifically for running Codex inside WSL2 on Windows.

Included:
- `payload/.codex/config.toml.template`
- `payload/.codex/bin/sync-project-skills`
- `payload/.codex/plugins/cache/`
- `payload/.codex/.tmp/bundled-marketplaces/openai-bundled/`
- `payload/.codex/.tmp/marketplaces/umputun-cc-thingz/`
- `payload/.cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime/`
- `payload/.codex/skills/interview-prep__reviewpractice/`
- `plugin-skills.txt`
- `project-skills.txt`
- `shell/codex-shell-snippet.sh`
- `restore-codex-profile-wsl2.sh`

Excluded on purpose:
- `~/.codex/auth.json`
- `~/.codex/history.jsonl`
- `~/.codex/memories/`
- `~/.codex/sessions/`
- `~/.codex/log*`
- `~/.codex/*.sqlite*`
- `~/.codex/.codex-global-state.json`
- macOS-only `Codex Computer Use.app`

Important differences from the macOS bundle:
- no `.zsh`-only restore flow
- no macOS `notify` app path in `config.toml`
- no macOS Computer Use app payload
- `computer-use` is not enabled in the restored WSL config because the available client is a macOS Mach-O app and fails with `Exec format error` on Linux/WSL
- your repo-local `reviewpractice` skill is included as an imported personal skill so it works before you clone `interview-prep`

What this restores in WSL2:
- your Codex model/config defaults
- enabled plugin skill payloads and plugin cache
- the `sync-project-skills` helper
- `~/.codex/bin` PATH setup for WSL shells
- the `codexskip`, `codexs`, and `codexyolo` aliases
- plugin-backed personal skill symlinks rebuilt under `~/.codex/skills`
- imported `interview-prep__reviewpractice` skill copied into `~/.codex/skills`

What it does not restore automatically:
- Codex login state
- trust entries for your old macOS project paths
- repo-local skills from repositories you have not cloned, except the imported `reviewpractice` copy

Recommended target:
- WSL2 Ubuntu or another Linux distro where you run Codex from the Linux shell

Restore inside WSL2:

```bash
cd /path/to/codex-migration-bundle-wsl2
./restore-codex-profile-wsl2.sh
```

After restore:
1. Open a new shell or run `exec bash`.
2. If Codex CLI is not installed yet, install it in WSL2:

```bash
npm i -g @openai/codex
```

3. Start a new Codex session so the active skill list refreshes.
4. If your repos live somewhere other than `~/src/projects`, run:

```bash
sync-project-skills --root /your/projects/root
```

Notes:
- The restore script backs up any existing target files into `~/.codex-migration-backups/<timestamp>/`.
- The config template rewrites `__HOME__` to your WSL home directory.
- The imported `interview-prep__reviewpractice` skill is a copy, not a symlink to a repo checkout. If you later clone `interview-prep` in WSL and want the repo-linked version instead, remove `~/.codex/skills/interview-prep__reviewpractice` and rerun `sync-project-skills --projects-only`.
- Current Codex uses `--dangerously-bypass-approvals-and-sandbox` instead of a `-yolo` flag. The restored `codexskip`, `codexs`, and `codexyolo` aliases all map to that behavior.
- If `bwrap`/`bubblewrap` is not installed on `PATH`, Codex falls back to its bundled bubblewrap. Install the distro package if you want to suppress that warning.
- `browser` stays enabled, but `computer-use` is intentionally left disabled in WSL because the bundled executable is macOS-only.
- If `codex_apps` reports `token_invalidated`, your ChatGPT auth token is stale in the running session. Run `codex login` inside WSL2, then start a new Codex session.
