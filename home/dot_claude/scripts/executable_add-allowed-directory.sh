#!/bin/bash
# Add a directory to permissions.additionalDirectories in the untracked fragment ~/.config/dotfiles/claude.local.json, then re-apply the dotfiles so the generated ~/.claude/settings.json picks it up.
# Idempotent: skips the edit if the directory is already present. The fragment lives outside the repo because these paths reveal private project layout and worktree paths are ephemeral, so it can never be committed.
set -euo pipefail
# The fragment can also hold autoMode text, so keep it (and its temp copy) private.
umask 077

DIR="${1:-$(pwd)}"
FRAGMENT="$HOME/.config/dotfiles/claude.local.json"

# Create the fragment with minimal structure if it doesn't exist
mkdir -p "$(dirname "$FRAGMENT")"
if [[ ! -f "$FRAGMENT" ]]; then
  echo '{"permissions":{"additionalDirectories":[]}}' > "$FRAGMENT"
fi

jq --arg dir "$DIR" '
  .permissions.additionalDirectories //= [] |
  if (.permissions.additionalDirectories | index($dir)) != null
  then .
  else .permissions.additionalDirectories += [$dir]
  end
' "$FRAGMENT" > "$FRAGMENT.tmp" && mv "$FRAGMENT.tmp" "$FRAGMENT"

echo "Allowed: $DIR"

# dotapply is a zsh function from ~/.local/share/dotfiles/functions, so load the dotfiles environment in a zsh first. --headless refuses to overwrite drifted files instead of prompting (Claude cannot answer prompts).
if ! zsh -c 'source ~/.zshrc >/dev/null 2>&1; dotapply --headless'; then
  echo "dotapply --headless failed; $DIR is saved in $FRAGMENT but is not active yet." >&2
  exit 1
fi
