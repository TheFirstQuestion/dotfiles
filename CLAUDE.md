# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A personal dotfiles repo managed by [chezmoi](https://www.chezmoi.io/). `.chezmoiroot` points chezmoi at `home/`, whose files are named after their target paths and applied as real files (not symlinks) into the home directory. Config that differs by OS, group, or machine is merged from fragments in `layers/`. Editing this directory changes nothing live until you apply: edit the repo, then run `dotapply`. Supported: macOS only.

## Key commands

**Set up a machine** (the one entry point; branches on OS, only macOS is implemented). Prerequisites on macOS: Visual Studio Code and iTerm2 installed in `/Applications`; the script stops if either is missing. It installs Homebrew, the GitHub CLI (`gh`), Node, chezmoi, the MesloLGS NF font and the VS Code extensions in `vscode/extensions.txt`, creates the `~/Archive` folders, then runs `chezmoi init --apply`. Every step is idempotent, and new setup steps belong here. The repo must be cloned to `~/dotfiles` first:

```sh
~/dotfiles/install.sh
```

**Pull latest and apply** (the `dotapply` shell function, available after zsh is sourced). `dotapply --headless` is for Claude: it skips the pull and the reload and runs `chezmoi apply --error-on-conflict`, because Claude cannot answer drift prompts. Never use `--force` for routine applies:

```sh
dotapply
```

**Preview before writing:**

```sh
chezmoi diff
chezmoi apply -n
```

**Run a script from `scripts/`** (the `run_script` shell function, which runs the applied copies in `~/.local/share/dotfiles/scripts/`):

```sh
run_script <script-name>   # e.g. run_script update, run_script init-archive
```

**Common scripts:**

- `run_script update` — upgrade OS packages (handles Fedora, Mint, macOS/brew)
- `run_script init-archive ~/Archive` — initialize personal folder structure

**Copy a template into the current directory:**

```sh
template README       # → README.md
template gitignore    # → .gitignore
template env          # → .env.local
```

## Architecture

### chezmoi source tree (`home/`)

- Whole files live under `home/` with chezmoi's attribute prefixes (`dot_`, `private_`, `executable_`, `.tmpl` suffix). The `executable_` prefix is how a file keeps its executable bit; a new executable script needs it.
- `.chezmoi.toml.tmpl` prompts once for `group` and `machine` (the prompt text equals the key so `chezmoi init --promptString group=<value>,machine=<value>` works) and sets `sourceDir = ~/dotfiles`.
- `.chezmoiignore` decides which whole files apply where: one block per section, ordered OS, group, machine.
- `.chezmoidata.toml` holds the Archive folder names, referenced from one place.
- `.chezmoiexternal.toml` declares oh-my-zsh, Powerlevel10k and the zsh plugins (default branch, shallow, refreshed weekly).
- `.chezmoitemplates/` holds `merge-json` (merges JSON fragments), `concat-layers` (joins text fragments) and `layer-dirs` (the layer order).
- `.chezmoiscripts/` holds the one-time Dotbot migration script and the apply-time check that the Archive folders exist.

### Layers (`layers/`)

Fragments merged in this order, later wins: `shared`, OS (`macos`), group (`work/Dimer_Health` or `personal`), machine (`<group>/<machine>`). JSON fragments (Claude and VS Code `settings.json`, strict JSON) deep-merge objects, concatenate and de-duplicate arrays, and let the most specific layer win for scalars; `__HOME__` stands for the home directory. Text fragments (`claude/CLAUDE.md`, `git/gitconfig`, `zsh/env.zsh`) are concatenated in layer order. A missing fragment is skipped. The untracked `~/.config/dotfiles/claude.local.json` is merged last into Claude `settings.json`.

### Shell initialization chain

`~/.zshrc` (exports `DOTFILE_REPO_PATH`) → `~/.local/share/dotfiles/scripts/init-env-vars.sh` → `~/.local/share/dotfiles/functions/source-all-functions.sh` → sources every file in `functions/` individually. Adding a new `.sh` file under `home/dot_local/share/dotfiles/functions/` makes it available in every new shell after the next apply.

### Key environment variables

- `$DOTFILE_REPO_PATH` — the repo checkout (`~/dotfiles`); set only in the `~/.zshrc` template. Use it only for repo-only content (`templates/`, `assets/`, `semgrep/`, `archive/`), never to find `functions/` or `scripts/`.
- `$SOURCE_ALL_FUNCTIONS` — path to the applied function loader (set in `init-env-vars.sh`)
- `$ZSH` / `$ZSH_CUSTOM` — Oh-My-Zsh paths
- Color codes: `$RED`, `$GREEN`, `$YELLOW`, `$NC`

### Directories and what they configure

| Directory | Purpose |
| ----------- | -------- |
| `home/` | chezmoi source tree (zsh, git, ssh, VS Code, prettier, Claude Code config, musescore, applied functions and scripts) |
| `layers/` | Merged config fragments by layer |
| `iterm/` | iTerm2 color scheme (`brogrammer.itermcolors`); repo-only, not applied |
| `archive/` | Configs, scripts, and assets for tools no longer in active use (Atom, i3, polybar, rofi, dunst, autorandr, Nemo, conda, Firefox, Terminator, feh, and old Linux scripts); never applied |
| `semgrep/` | Local-only custom lint rules for VSCode (via Semgrep extension); read from the checkout |
| `assets/` | Binary resources, sorted by file type (`audio/ding.wav`); never applied |
| `docs/` | Notes (e.g. `local-overrides.md`) |
| `templates/` | Starter files (`README`, `gitignore`, `env`); read via `DOTFILE_REPO_PATH` |
| `vscode/` | `extensions.txt`, read by `install.sh` |

### Supporting multiple operating systems

Each file or script handles the operating systems it supports independently, rather than the repo being split into per-OS directories or per-OS install entries. A script branches on `$OSTYPE` internally (see `install.sh`, `scripts/update.sh`, and `functions/notify.sh`), and a config file only carries settings for the platforms it actually serves. Whole-file OS gating uses `.chezmoiignore`; the `macos` layer holds fragments that only macOS needs.

## Rules for this repo

- Never put secrets, internal domains or hostnames, descriptions of the product's data, or private project paths in tracked files. Keep them in the untracked local files (see `docs/local-overrides.md`).
- Run scripts act on the real home: always pass `--exclude=scripts` on scratch applies (`--destination /tmp/...`).
