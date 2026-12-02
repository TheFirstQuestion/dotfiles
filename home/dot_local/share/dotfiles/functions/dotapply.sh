# Pull the latest dotfiles and apply them with chezmoi. Replaces the old dotbot function.
# Default: git pull, then a plain `chezmoi apply` (which prompts before overwriting a file that was edited outside the repo), then reload oh-my-zsh.
# --headless (for Claude, which cannot answer prompts): skip the pull and the reload, and run `chezmoi apply --error-on-conflict`, which refuses to overwrite drifted files and exits non-zero instead. It writes real files to the real home.
# Never passes --force. On a brand-new machine the first apply comes from install.sh, not from this function.
dotapply() {
  if [[ "${1:-}" == "--headless" ]]; then
    chezmoi apply --error-on-conflict
    return
  fi
  git -C "$DOTFILE_REPO_PATH" pull || return
  chezmoi apply || return
  omz reload
}
