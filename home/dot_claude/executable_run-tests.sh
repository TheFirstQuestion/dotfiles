#!/usr/bin/env bash
# Runs every skill's tests from the dotfiles checkout. Skill tests are never applied to ~/.claude (see .chezmoiignore), so they are read from the repo: DOTFILE_REPO_PATH is set by ~/.zshrc, or defaults to ~/dotfiles.
set -euo pipefail
REPO="${DOTFILE_REPO_PATH:-$HOME/dotfiles}"
SKILLS_DIR="$REPO/home/dot_claude/skills"
total_pass=0; total_fail=0
shopt -s nullglob

# Source file names carry chezmoi's executable_ prefix; the tests themselves are plain bash scripts.
for test_file in "$SKILLS_DIR"/*/tests/executable_test-skill.sh; do
  skill=$(basename "$(dirname "$(dirname "$test_file")")")
  echo "=== $skill ==="
  status=0
  output=$(bash "$test_file") || status=$?
  echo "$output"
  pass=$(echo "$output" | grep -oE '[0-9]+ passed' | grep -oE '[0-9]+' || echo 0)
  fail=$(echo "$output" | grep -oE '[0-9]+ failed' | grep -oE '[0-9]+' || echo 0)
  total_pass=$((total_pass + pass))
  total_fail=$((total_fail + fail))
done

echo ""
echo "=== Total: $total_pass passed, $total_fail failed ==="
exit $((total_fail > 0 ? 1 : 0))
