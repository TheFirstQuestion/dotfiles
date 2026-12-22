#!/usr/bin/env bash
# Copy gitignored-but-needed files from the main worktree into a new worktree.
# Usage: copy-files.sh <src-repo-root> <dest-worktree-path>

set -euo pipefail

SRC="$1"
DEST="$2"

copy_if_missing() {
  local src_file="$1"
  local dest_file="$2"
  if [[ ! -f "$src_file" ]]; then
    return
  fi
  if [[ -f "$dest_file" ]]; then
    echo "skipped (already exists): $dest_file"
  else
    mkdir -p "$(dirname "$dest_file")"
    cp "$src_file" "$dest_file"
    echo "copied: $dest_file"
  fi
}

# .env* and env-*.json at repo root
while IFS= read -r -d '' file; do
  rel="${file#"$SRC/"}"
  copy_if_missing "$file" "$DEST/$rel"
done < <(find "$SRC" -maxdepth 1 \( -name '.env*' -o -name 'env-*.json' \) -type f -print0)

# Local Claude settings
copy_if_missing "$SRC/.claude/settings.local.json" "$DEST/.claude/settings.local.json"

# MCP server config
copy_if_missing "$SRC/.mcp.json" "$DEST/.mcp.json"
