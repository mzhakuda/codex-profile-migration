# Codex Migration Bundle

This bundle copies the Codex setup from the source Mac into a portable package that can be restored on another Mac.

Included:
- `payload/.codex/config.toml.template`
- `payload/.codex/bin/sync-project-skills`
- `payload/.codex/plugins/cache/`
- `payload/.codex/.tmp/bundled-marketplaces/openai-bundled/`
- `payload/.codex/.tmp/marketplaces/umputun-cc-thingz/`
- `payload/.cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime/`
- `payload/.codex/computer-use/`
- `project-skills.txt`
- `plugin-skills.txt`
- `shell/codex-shell-snippet.zsh`
- `restore-codex-profile.sh`

Excluded on purpose:
- `~/.codex/auth.json`
- `~/.codex/history.jsonl`
- `~/.codex/memories/`
- `~/.codex/sessions/`
- `~/.codex/log*`
- `~/.codex/*.sqlite*`
- `~/.codex/.codex-global-state.json`

Why:
- `auth.json` contains login/session material and should only be moved intentionally.
- histories, memories, sessions, and sqlite logs are large machine state, not required for your Codex config and skills.

What this restores:
- your Codex model/settings config
- enabled plugin skill payloads and plugin cache
- the `codexskip` shell alias and `~/.codex/bin` PATH entry
- the surfaced plugin skills rebuilt under `~/.codex/skills`

What it does not restore automatically:
- project-local skills inside repos you have not cloned yet
- Codex login state

Restore on the new machine:

```bash
cd /path/to/codex-migration-bundle
./restore-codex-profile.sh
```

After restore:
1. Open a new terminal or run `exec zsh`.
2. Start a new Codex session so the active skill list refreshes.
3. If your repos live somewhere other than `~/src/projects`, run `sync-project-skills --root /your/projects/root` after those repos are cloned.

Notes:
- The restore script backs up any existing target files into `~/.codex-migration-backups/<timestamp>/`.
- Absolute paths from the source machine are rewritten to the new machine's `$HOME` when `config.toml` is restored.
- If you also want the login/session moved, create a second private transfer for `~/.codex/auth.json` instead of baking it into this bundle by default.
