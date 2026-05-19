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

sync_managed_block() {
  local file="$1"
  local start_marker="$2"
  local end_marker="$3"
  local snippet="$4"
  local tmp_file

  touch "$file"

  if grep -Fq "$start_marker" "$file"; then
    tmp_file="$(mktemp)"
    awk \
      -v start_marker="$start_marker" \
      -v end_marker="$end_marker" \
      -v snippet="$snippet" '
        BEGIN {
          in_block = 0
          replaced = 0
        }
        index($0, start_marker) {
          if (!replaced) {
            print snippet
            replaced = 1
          }
          in_block = 1
          next
        }
        in_block && index($0, end_marker) {
          in_block = 0
          next
        }
        !in_block {
          print
        }
        END {
          if (!replaced) {
            print snippet
          }
        }
      ' "$file" > "$tmp_file"
    mv "$tmp_file" "$file"
    log "synced shell config: $file"
    return
  fi

  printf '\n%s\n' "$snippet" >> "$file"
  log "updated shell config: $file"
}

prune_legacy_codex_shell_snippet() {
  local file="$1"
  local tmp_file

  [[ -e "$file" ]] || return 0
  grep -Fq "# >>> codex helpers >>>" "$file" || return 0
  grep -Fq "alias codexskip='codex --dangerously-bypass-approvals-and-sandbox'" "$file" || return 0

  tmp_file="$(mktemp)"
  awk '
    BEGIN {
      skip = 0
    }
    /^# Codex local helpers$/ {
      getline line2
      getline line3
      getline line4
      if (
        line2 == "export PATH=\"$HOME/.codex/bin:$PATH\"" &&
        line3 == "" &&
        line4 == "# Codex: run without approvals or sandbox. Use only in trusted workspaces."
      ) {
        getline line5
        if (line5 == "alias codexskip='\''codex --dangerously-bypass-approvals-and-sandbox'\''") {
          skip = 1
          next
        }
        print $0
        print line2
        print line3
        print line4
        print line5
        next
      }
      print $0
      print line2
      print line3
      print line4
      next
    }
    skip {
      skip = 0
      next
    }
    {
      print
    }
  ' "$file" > "$tmp_file"
  mv "$tmp_file" "$file"
  log "pruned legacy shell snippet: $file"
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
log "note: computer-use is left disabled in WSL because the bundled client is macOS-only"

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
prune_legacy_codex_shell_snippet "$HOME/.bashrc"
sync_managed_block "$HOME/.bashrc" '# >>> codex helpers >>>' '# <<< codex helpers <<<' "$shell_snippet"

if [[ -e "$HOME/.zshrc" ]]; then
  prune_legacy_codex_shell_snippet "$HOME/.zshrc"
  sync_managed_block "$HOME/.zshrc" '# >>> codex helpers >>>' '# <<< codex helpers <<<' "$shell_snippet"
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

if ! command -v bwrap >/dev/null 2>&1 && ! command -v bubblewrap >/dev/null 2>&1; then
  log "note: bubblewrap is not installed system-wide; Codex will use its bundled bubblewrap"
  log "install it in Ubuntu/Debian with: sudo apt install bubblewrap"
fi

log "if codex_apps reports token_invalidated, run 'codex login' inside WSL2 and start a new Codex session"

log
log "restore complete"
log "backup directory: $backup_root"
log "next: open a new shell or run 'exec bash', then start a new Codex session"
