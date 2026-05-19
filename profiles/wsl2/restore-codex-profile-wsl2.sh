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
    cp -a "$src" "$dst"
    log "backed up: $src -> $dst"
  fi
}

copy_tree() {
  local src="$1"
  local dst="$2"

  mkdir -p "$dst"
  cp -a "$src"/. "$dst"/
}

append_if_missing() {
  local file="$1"
  local marker="$2"
  local snippet="$3"

  touch "$file"
  if grep -Fq "$marker" "$file"; then
    log "shell snippet already present: $file"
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
backup_if_exists "$HOME/.codex/skills/interview-prep__reviewpractice" ".codex/skills/interview-prep__reviewpractice"
backup_if_exists "$HOME/.bashrc" ".bashrc"
backup_if_exists "$HOME/.zshrc" ".zshrc"

home_escaped="${HOME//|/\\|}"
sed "s|__HOME__|$home_escaped|g" \
  "$payload_dir/.codex/config.toml.template" \
  > "$HOME/.codex/config.toml"
log "installed: $HOME/.codex/config.toml"

copy_tree "$payload_dir/.codex/bin" "$HOME/.codex/bin"
copy_tree "$payload_dir/.codex/plugins/cache" "$HOME/.codex/plugins/cache"
copy_tree "$payload_dir/.codex/.tmp/bundled-marketplaces/openai-bundled" "$HOME/.codex/.tmp/bundled-marketplaces/openai-bundled"
copy_tree "$payload_dir/.codex/.tmp/marketplaces/umputun-cc-thingz" "$HOME/.codex/.tmp/marketplaces/umputun-cc-thingz"
copy_tree "$payload_dir/.cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime" \
  "$HOME/.cache/codex-runtimes/codex-primary-runtime/plugins/openai-primary-runtime"

find "$HOME/.codex/skills" -maxdepth 1 -type l -name 'plugin__*' -exec rm -f {} +
"$HOME/.codex/bin/sync-project-skills" --plugins-only

copy_tree "$payload_dir/.codex/skills/interview-prep__reviewpractice" \
  "$HOME/.codex/skills/interview-prep__reviewpractice"
log "installed imported skill: $HOME/.codex/skills/interview-prep__reviewpractice"

if [[ -d "$HOME/src/projects" ]]; then
  "$HOME/.codex/bin/sync-project-skills" --projects-only || true
else
  log "note: ~/src/projects not found, skipped project-local skill sync"
fi

shell_snippet_path="$bundle_dir/shell/codex-shell-snippet.sh"
shell_snippet="$(<"$shell_snippet_path")"
append_if_missing "$HOME/.bashrc" 'alias codexskip=' "$shell_snippet"

if [[ -e "$HOME/.zshrc" ]]; then
  append_if_missing "$HOME/.zshrc" 'alias codexskip=' "$shell_snippet"
fi

if grep -qi microsoft /proc/version 2>/dev/null; then
  log "detected WSL environment"
else
  log "note: this script is intended for WSL2/Linux shells"
fi

if ! command -v codex >/dev/null 2>&1; then
  log "note: codex CLI not found in PATH"
  log "install it inside WSL2 with: npm i -g @openai/codex"
fi

log
log "restore complete"
log "backup directory: $backup_root"
log "next: open a new shell or run 'exec bash', then start a new Codex session"
