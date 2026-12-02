#!/usr/bin/env bash
# The one entry point for setting up a machine: installs the tools, then applies the dotfiles with chezmoi. Written as a script so the steps stay accurate.
# Clone the repo to ~/dotfiles first; the script runs from the checkout.
# Every step is idempotent: re-running the script skips anything that is already done.
# Run it directly (not via run_script), since it is meant to work before zsh and the shell functions are set up:
#   ~/dotfiles/install.sh
# Prerequisites (macOS): install these apps by hand first; the script checks for them and stops if either is missing.
#   - Visual Studio Code, in /Applications
#   - iTerm2, in /Applications
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

step() { echo -e "${YELLOW}==> $1${NC}"; }
done_msg() { echo -e "${GREEN}    $1${NC}"; }

# This script lives at the root of the checkout.
DOTFILE_REPO_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

########################################  macOS  ########################################

# Homebrew (also installs the Xcode Command Line Tools if they are missing). The installer asks for your password, so run this script in a real terminal. Apple Silicon only (/opt/homebrew); Intel Macs install to /usr/local and are not handled here.
mac_install_homebrew() {
  step "Homebrew"
  if [[ -x /opt/homebrew/bin/brew ]]; then
    done_msg "Already installed."
  else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    done_msg "Installed."
  fi
  # Make brew available for the rest of this script. New shells get it from zsh/zshrc.
  eval "$(/opt/homebrew/bin/brew shellenv)"
}

# Command-line tools from Homebrew. Packages that are already installed are skipped (not upgraded; `brew upgrade` handles that).
# - gh: GitHub CLI. After installing, run `gh auth login` once (interactive) and let it set up git's GitHub credentials so pushes work. The script prints this reminder.
# - chezmoi: applies the dotfiles (see mac_apply_dotfiles).
# - node: provides npx, which the Claude Code status line (ccstatusline) falls back to when no local binary is installed, and which runs MCP servers such as chrome-devtools.
mac_install_brew_packages() {
  step "Homebrew packages"
  local packages=("gh" "node" "chezmoi")
  local pkg
  for pkg in "${packages[@]}"; do
    if brew list --formula "$pkg" &>/dev/null; then
      done_msg "$pkg already installed."
    else
      brew install "$pkg"
      done_msg "Installed $pkg."
    fi
  done
  if ! gh auth status &>/dev/null; then
    done_msg "Run 'gh auth login' once to sign in to GitHub and set up git's credentials."
  fi
}

# MesloLGS NF, the font Powerlevel10k is designed for. Each file downloads to a .part file first and is only renamed into place once complete, so an interrupted download is retried on the next run instead of being mistaken for an installed font. After installing, set it as the font in iTerm2 (Settings > Profiles > Text > Font).
mac_install_p10k_font() {
  step "MesloLGS NF font (for Powerlevel10k)"
  local font_dir="$HOME/Library/Fonts"
  local base_url="https://github.com/romkatv/powerlevel10k-media/raw/master"
  local styles=("Regular" "Bold" "Italic" "Bold Italic")
  local style file
  mkdir -p "$font_dir"
  for style in "${styles[@]}"; do
    file="MesloLGS NF ${style}.ttf"
    if [[ -f "$font_dir/$file" ]]; then
      done_msg "$file already installed."
    else
      curl -fsSL -o "$font_dir/$file.part" "$base_url/${file// /%20}"
      mv -- "$font_dir/$file.part" "$font_dir/$file"
      done_msg "Installed $file."
    fi
  done
}

# Install every extension listed in vscode/extensions.txt (blank lines and # comments are skipped). Already-installed extensions are skipped by VS Code itself. A failed install (e.g. an extension that was renamed or unpublished) is reported but doesn't stop the runbook.
mac_install_vscode_extensions() {
  step "VS Code extensions"
  local code_bin="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
  if [[ ! -x "$code_bin" ]]; then
    done_msg "VS Code's code command not found; skipping."
    return
  fi
  local id
  while IFS= read -r id || [[ -n "$id" ]]; do
    id="${id%%#*}"
    id="${id//[[:space:]]/}"
    [[ -z "$id" ]] && continue
    # </dev/null keeps the code CLI from reading the rest of the list off this loop's stdin.
    "$code_bin" --install-extension "$id" </dev/null || echo "    Failed to install $id."
  done <"$DOTFILE_REPO_PATH/vscode/extensions.txt"
}

# Create the Archive folders, then apply the dotfiles. The apply's pre-check aborts if the Archive folders are missing, so init-archive runs first. chezmoi init prompts once for this machine's group and machine name; to answer without a prompt, run `chezmoi init --apply --source ~/dotfiles --promptString group=<group>,machine=<machine>` yourself instead. The first apply on a Mac that used the old Dotbot links runs the one-time migration script.
mac_apply_dotfiles() {
  step "Archive folders"
  # init-archive.sh exits if the folder it is given does not exist yet.
  mkdir -p "$HOME/Archive"
  "$DOTFILE_REPO_PATH/home/dot_local/share/dotfiles/scripts/executable_init-archive.sh" "$HOME/Archive"
  step "Apply dotfiles (chezmoi)"
  chezmoi init --apply --source "$DOTFILE_REPO_PATH"
}

# The Claude Code hooks in layers/macos call ~/.config/iterm2/cc-status, a link into the iTerm2 app bundle that iTerm2's own shell-utilities installer normally creates. Create it if it is missing so the hooks do not fail on a new Mac.
mac_link_iterm_cc_status() {
  step "iTerm2 cc-status link (Claude Code hooks)"
  local target="/Applications/iTerm.app/Contents/Resources/utilities/cc-status"
  local link="$HOME/.config/iterm2/cc-status"
  if [[ -e "$link" || -L "$link" ]]; then
    done_msg "Already present."
  elif [[ -x "$target" ]]; then
    mkdir -p "$(dirname "$link")"
    ln -s "$target" "$link"
    done_msg "Linked."
  else
    done_msg "iTerm2's cc-status utility not found; skipping."
  fi
}

# Stop before changing anything if a prerequisite app (see the top of this file) is missing.
mac_check_prerequisites() {
  step "Prerequisites"
  local app missing=0
  # iTerm2's app bundle is named iTerm.app.
  for app in "Visual Studio Code" "iTerm"; do
    if [[ -d "/Applications/$app.app" ]]; then
      done_msg "$app is installed."
    else
      echo "    Missing: /Applications/$app.app. Install it, then re-run this script." >&2
      missing=1
    fi
  done
  if ((missing)); then
    exit 1
  fi
}

setup_mac() {
  mac_check_prerequisites
  mac_install_homebrew
  mac_install_brew_packages
  mac_install_p10k_font
  mac_install_vscode_extensions
  mac_link_iterm_cc_status
  mac_apply_dotfiles
}

########################################  Linux  ########################################

setup_linux() {
  echo "Linux setup is not written yet; nothing to do."
}

#######################################  Windows  #######################################

setup_windows() {
  echo "Windows setup is not written yet; nothing to do."
}

#########################################  Main  ########################################

case "$OSTYPE" in
  darwin*) setup_mac ;;
  linux-gnu*) setup_linux ;;
  msys* | cygwin* | win32*) setup_windows ;;
  *) echo "Unrecognized OS ($OSTYPE); nothing to do." ;;
esac

echo -e "${GREEN}New machine setup finished.${NC}"
