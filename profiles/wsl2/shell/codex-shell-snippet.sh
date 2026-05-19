# >>> codex helpers >>>
# Codex local helpers
export PATH="$HOME/.codex/bin:$PATH"

# Current Codex CLI does not expose `-yolo`; this is the equivalent behavior.
# Use only in trusted workspaces.
alias codexskip='codex --dangerously-bypass-approvals-and-sandbox'
alias codexs='codex --dangerously-bypass-approvals-and-sandbox'
alias codexyolo='codex --dangerously-bypass-approvals-and-sandbox'
# <<< codex helpers <<<
