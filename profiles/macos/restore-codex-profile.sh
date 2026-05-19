#!/usr/bin/env bash
set -euo pipefail

bundle_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
payload_dir="$bundle_dir/payload"
backup_root="$HOME/.codex-migration-backups/$(date +%Y%m%d-%H%M%S)"

log() {
  printf '%s\n' "$*"
}

backup_if_exists() {
  local src="$1"
  local dst="$backup_root/$2"

  if [[ -e "$src" || -L "$src" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -R "$src" "$dst"
    log "backed up: $src -> $dst"
  fi
}

append_if_missing() {
  local file="$1"
  local marker="$2"
  local snippet="$3"

  touch "$file"
  if grep -Fq "$marker" "$file"; then
    log "shell snippet already present: $marker"
    return
  fi

  printf '\n%s\n' "$snippet" >> "$file"
  log "updated shell config: $file"
}

mkdir -p \
  "$HOME/.codex" \
  "$HOME/.codex/bin" \
  "$HOME/.codex/plugins" \
  "$HOME/.codex/skills" \
  "$HOME/.codex/.tmp/bundled-marketplaces" \
  "$HOME/.codex/.tmp/marketplaces" \
  "$HOME/.cache/codex-runtimes/codex-primary-runtime/plugins" \
  "$backup_root"

backup_if_exists "$HOME/.codex/config.toml" ".codex/config.toml"
backup_if_exists "$HOME/.codex/bin/sync-project-skills" ".codex/bin/sync-project-skills"
backup_if_exists "$HOME/.codex/plugins/cache" ".codex/plugins/cache"
backup_if_exists "$HOME/.codex/.tmp/bundled-marketplaces/openai-bundled" ".codex/.tmp/bundled-marketplaces/openai-bundled"
backup_if_exists "$HOME/.codex/.tmp/marketplaces/umputun-cc-thingz" ".codex/.tmp/marketplaces/umputun-cc-thingz"
backup_if_exists "$HOME/.cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime" ".cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime"
backup_if_exists "$HOME/.codex/computer-use" ".codex/computer-use"
backup_if_exists "$HOME/.zshrc" ".zshrc"

perl -0pe 's#__HOME__#$ENV{HOME}#g' \
  "$payload_dir/.codex/config.toml.template" \
  > "$HOME/.codex/config.toml"
log "installed: $HOME/.codex/config.toml"

rsync -a "$payload_dir/.codex/bin/" "$HOME/.codex/bin/"
rsync -a "$payload_dir/.codex/plugins/cache/" "$HOME/.codex/plugins/cache/"
rsync -a "$payload_dir/.codex/.tmp/bundled-marketplaces/openai-bundled/" "$HOME/.codex/.tmp/bundled-marketplaces/openai-bundled/"
rsync -a "$payload_dir/.codex/.tmp/marketplaces/umputun-cc-thingz/" "$HOME/.codex/.tmp/marketplaces/umputun-cc-thingz/"
rsync -a "$payload_dir/.cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime/" \
  "$HOME/.cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime/"
rsync -a "$payload_dir/.codex/computer-use/" "$HOME/.codex/computer-use/"

find "$HOME/.codex/skills" -maxdepth 1 -type l -name 'plugin__*' -exec rm -f {} +
"$HOME/.codex/bin/sync-project-skills" --plugins-only

if [[ -d "$HOME/src/projects" ]]; then
  "$HOME/.codex/bin/sync-project-skills" --projects-only || true
else
  log "note: ~/src/projects not found, skipped project-local skill sync"
fi

shell_snippet_path="$bundle_dir/shell/codex-shell-snippet.zsh"
shell_snippet="$(<"$shell_snippet_path")"
append_if_missing "$HOME/.zshrc" "codexskip='codex --dangerously-bypass-approvals-and-sandbox'" "$shell_snippet"

log
log "restore complete"
log "backup directory: $backup_root"
log "next: open a new terminal or run 'exec zsh', then start a new Codex session"
