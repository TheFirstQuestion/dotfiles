# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
export ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"

export MANPATH="/usr/local/man:$MANPATH"

# Preferred editor
export EDITOR='nano'

# DOTFILE_REPO_PATH (the checkout) is exported by ~/.zshrc before this file is sourced. Functions and scripts are read from the applied copies under ~/.local/share/dotfiles/.
export SOURCE_ALL_FUNCTIONS="$HOME/.local/share/dotfiles/functions/source-all-functions.sh"
# To detect if we are sourcing vs running the function
export SCRIPT_SOURCED="yes"
source $SOURCE_ALL_FUNCTIONS
unset SCRIPT_SOURCED

# Color codes
export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[0;33m'
export NC='\033[0m' # No Color
