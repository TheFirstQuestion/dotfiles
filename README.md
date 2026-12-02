<h1 align="center">Dotfiles</h1>
<div id="top"></div>

<!--
# Steven G. Opferman | steven.g.opferman@gmail.com
# My personal template for README.md files, because I'm lazy :P
# Adapted from:
#   https://github.com/othneildrew/Best-README-Template/
#   https://github.com/kylelobo/The-Documentation-Compendium/
-->

<!--
<p align="center">
  <a href="" rel="noopener">
 <img width=200px height=200px src="https://i.imgur.com/6wj0hh6.jpg" alt="Project logo"></a>
</p>
-->

<!--
The cute little icon things.

<div align="center">

[![Status](https://img.shields.io/badge/status-active-success.svg)]()
[![GitHub Issues](https://img.shields.io/github/issues/kylelobo/The-Documentation-Compendium.svg)](https://github.com/kylelobo/The-Documentation-Compendium/issues)
[![GitHub Pull Requests](https://img.shields.io/github/issues-pr/kylelobo/The-Documentation-Compendium.svg)](https://github.com/kylelobo/The-Documentation-Compendium/pulls)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](/LICENSE)

</div>
-->

<p align="center">
Settings for everything:
by me, for me.
</p>

## Table of Contents

- [About](#about)
- [Usage](#usage)
- [Getting Started](#getting_started)
- [How it works](#how_it_works)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Acknowledgements](#acknowledgements)

## About <a name="about"></a>

I have specific settings and tweaks for my tools that I like. They also (maybe) help me to be productive and consistent. They're here so that:

- I can keep them in sync across lots of different machines.
- I can refer back to a working version if something breaks.
- If I change my mind, I can undo an edit.
- Others can see what works for me, and figure out what works for them.

<p align="right">(<a href="#top">back to top</a>)</p>

## Usage <a name="usage"></a>

### Terminal Upgrades

- powerlevel10k theme, with cool colors and icons
- autosuggestions for commands
- syntax highlighting
- auto `ls` and `git status` (super convenient!!!)
- ssh shortcuts for my frequent servers
  - `ssh pi`
  - other machine-specific hosts live in the untracked `~/.ssh/config.local`
- move around the filesystem in one keystroke
  - `z <part of folder name>`
- paste stuff into the terminal without accidentally running anything
- show and hide hidden files on macOS

### Templates

- GitHub README.md (like this one!)
  - `template README`
- `.gitignore` that works for lots of situations
  - `template gitignore`

### Local Custom Linting

- personal lint rules that show up as VSCode diagnostics in any repo,
  without affecting coworkers — see [`semgrep/README.md`](semgrep/README.md)

### Scripts

- update all of the everything
  - `run_script update`
- print a message (used by `run_script` to report when a script starts and finishes)
  - `log <message>`
- play a beep (helpful to chain after long-ish running commands)
  - `<do something>; notify`
- initialize my personal folder structure
  - `run_script init-archive`
- pull the latest dotfiles and apply them
  - `dotapply`
  - `dotapply --headless` is for Claude, which cannot answer prompts: it skips the pull and runs `chezmoi apply --error-on-conflict`

### Atom Upgrades

Atom is retired; these configs now live in `archive/atom/`.

- helpful snippets and syntax highlighting (especially for comments)
- settings for plugins

<!-- _For more examples, please refer to the [Documentation](https://example.com)_ -->

### Other Scripts I Use

These are from my old Linux desktop setup, whose configs now live in `archive/`.

- [autorandr](https://github.com/phillipberndt/autorandr/) automatically selects a display configuration based on connected devices
- [tzupdate](https://github.com/cdown/tzupdate) is a fully automated utility to set the system time using geolocation
- [rofi-calc](https://github.com/svenstaro/rofi-calc) does live calculations in rofi

<p align="right">(<a href="#top">back to top</a>)</p>

## Getting Started <a name="getting_started"></a>

These instructions will get you a copy of the project up and running.

### Installation

Supported: macOS only. Linux and Windows branches in `install.sh` are stubs.

1. Clone the repo to `~/dotfiles` (it must live there; chezmoi's source directory is set to it):

    ```sh
    git clone https://github.com/TheFirstQuestion/dotfiles.git ~/dotfiles
    ```

2. Install the prerequisites by hand: [Visual Studio Code](https://code.visualstudio.com/) and [iTerm2](https://iterm2.com/), both in `/Applications`.

3. Run the installer in a real terminal (it asks for your password). It installs Homebrew, the GitHub CLI, Node, chezmoi, the Powerlevel10k font and the VS Code extensions, creates the `~/Archive` folders, then runs `chezmoi init --apply`. chezmoi asks once for this machine's `group` (`work/Dimer_Health` or `personal`) and `machine` (`wMac01` or `sMac02`). To answer without a prompt, run the last step yourself: `chezmoi init --apply --source ~/dotfiles --promptString group=personal,machine=sMac02`.

    ```sh
    ~/dotfiles/install.sh
    ```

4. Sign in to GitHub once, and let it set up git's credentials so pushes work:

    ```sh
    gh auth login
    ```

5. Create the untracked local files this machine needs (see [Local files](#local_files)).

6. In the future, pull and apply with `dotapply`.

## How it works <a name="how_it_works"></a>

The dotfiles are managed by [chezmoi](https://www.chezmoi.io/). chezmoi writes real files, not symlinks, so the workflow is: edit the repo, then apply. Edit with `chezmoi edit <target>` or directly under `home/` and `layers/`, then run `dotapply` (or `chezmoi diff` first, and `chezmoi apply -n` for a dry run). `chezmoi re-add` only works for files that are not templates.

### Layout

- `.chezmoiroot` points chezmoi at `home/`, the source tree. Files there are named after their target paths (`dot_zshrc.tmpl` becomes `~/.zshrc`).
- `layers/` holds config fragments that are merged. Order, later wins: `shared`, then the OS layer (`macos`), then the group (`work/Dimer_Health` or `personal`), then the machine (`<group>/<machine>`). Fragments exist for Claude `settings.json` and `CLAUDE.md`, VS Code `settings.json`, the git identity, and zsh `env.zsh`. JSON fragments are strict JSON and are merged by `home/.chezmoitemplates/merge-json` (objects deep-merge, arrays concatenate and de-duplicate, scalars take the most specific layer). In JSON fragments, `__HOME__` stands for the home directory.
- `home/.chezmoiignore` decides which whole files apply where (OS, group, machine).
- `home/.chezmoiexternal.toml` declares oh-my-zsh, Powerlevel10k and the zsh plugins. They track the default branch and refresh weekly; force an update with `chezmoi apply --refresh-externals`.
- Not applied, read from the checkout: `assets/`, `archive/` (retired tools), `templates/`, `semgrep/`, `iterm/`, `vscode/extensions.txt`.

### Applied code and `DOTFILE_REPO_PATH`

Shell functions and scripts are applied to `~/.local/share/dotfiles/functions/` and `~/.local/share/dotfiles/scripts/`, and the shell sources or runs those copies. `DOTFILE_REPO_PATH` is the checkout (`~/dotfiles`); use it only for repo-only content (`template` reads `$DOTFILE_REPO_PATH/templates/`). The `~/.zshrc` template exports it before anything is sourced, so `init-env-vars.sh` cannot run on its own, and the scripts expect a shell that loaded `~/.zshrc`.

### Drift

If a live file differs from what chezmoi last wrote, a plain `chezmoi apply` shows a diff and asks before overwriting; fold worthwhile live edits back into the repo. Never use `--force` for routine applies. Claude cannot answer those prompts, so it applies with `dotapply --headless`.

### Local files <a name="local_files"></a>

Secrets and machine-specific values live in untracked files you edit by hand. chezmoi never writes them; see [`docs/local-overrides.md`](docs/local-overrides.md). `~/.zshrc.local` (mode 600) is sourced after the layer fragments, so it wins. The variable names each group expects there (names only, never values; a missing variable only breaks the tool that reads it):

- `work/Dimer_Health`: `ATLASSIAN_API_EMAIL`, `ATLASSIAN_API_TOKEN`, `TICKET_BASE_URL`, `AWS_PROFILE`, `ANTHROPIC_MODEL`, `ANTHROPIC_DEFAULT_OPUS_MODEL`, `ANTHROPIC_DEFAULT_SONNET_MODEL`, `ANTHROPIC_DEFAULT_HAIKU_MODEL`, `CLAUDE_CODE_SUBAGENT_MODEL`
- `personal`: none

On a work machine, also create `~/.config/dotfiles/claude.local.json`, an untracked Claude settings fragment read last by the merge. It holds the full `autoMode.environment` text and the machine's `permissions.additionalDirectories` (`~/.claude/scripts/add-allowed-directory.sh` appends to it). Also install OpenSpec (<https://openspec.dev/docs/installation>) and run `openspec update`: its skills are generated into `~/.agents/skills/` and linked into `~/.claude/skills/` by the tool itself, so they are deliberately not tracked in this repo.

### Migrating from the old Dotbot setup

The migration is staged so nothing is lost. The old design is kept at branch `v1` and tag `v1_last`; no rollback is planned.

1. Build on a branch in a separate worktree (`~/dotfiles-chezmoi`), leaving `~/dotfiles` on `main` so the live links keep working. Merge `main` into the branch before each work session.
2. Reconcile drift first: back up the live `~/.claude/settings.json`, diff it against the repo copy, and move live-only content into the right place (`autoMode` into `~/.config/dotfiles/claude.local.json`, `env` into the work fragment, the iTerm hooks into `layers/macos/`).
3. Verify without touching home: `chezmoi apply --dry-run`, then a real apply into a scratch directory with `--destination /tmp/fakehome --persistent-state <temp file> --exclude=scripts --config <scratch config>`, and compare the generated Claude `settings.json` with the live one using `jq -S`. Always pass `--exclude=scripts` on scratch applies, because scripts act on the real home.
4. The one-time script `home/.chezmoiscripts/run_once_before_10-migrate-from-dotbot.sh.tmpl` runs before the first apply on each Mac. On `wMac01` it first turns the `~/.claude` link to the external drive into a real directory (run with no Claude session open). It writes a manifest of the old links, removes every old link that points into the repo, and backs up any real file it replaces into `~/.dotfiles-migration-backup/<timestamp>/`.
5. Test it first on `sMac02` (push the branch and check it out in that Mac's `~/dotfiles`), then cut over `wMac01`.
6. Cutover: first save the four untracked learnings files (`quiz-learnings.md`, `boss-patterns.md`, `senior-pr-learnings.md`, `debug-learnings.md`, under `~/dotfiles/claude/skills/*/`) into `~/.dotfiles-migration-backup/learnings/`, because the merge deletes the two that `main` tracked. Then merge the branch, update `~/dotfiles` in place, remove the worktree, and run `./install.sh`; the migration script restores any learnings file that is missing. On `wMac01`, finish with `openspec update` to re-create the `openspec-*` links in the new real `~/.claude/skills/` (the old links in `~/dotfiles/claude/skills/` are left behind; their sources in `~/.agents/skills/` are untouched).
7. After verifying the apply, delete the migration backup and the old external Claude directory by hand. Neither the script nor the apply deletes them.

<p align="right">(<a href="#top">back to top</a>)</p>

## Roadmap <a name="roadmap"></a>

- [ ] `checkin` command that runs on startup
- [ ] `backup` script to sync files with my external hard drive
- [ ] cron jobs to schedule certain scripts (i.e. `update`)
- [ ] look into [xxh](https://github.com/xxh/xxh)
- [ ] different configurations for desktop vs. server
- [ ] install all dependencies
  - [ ] Atom plugins
- [ ] Better integration with Winston?

<!--
See the [open issues](https://github.com/github_username/repo_name/issues) for a full list of proposed features (and known issues).
-->

<p align="right">(<a href="#top">back to top</a>)</p>

## Contributing <a name="contributing"></a>

Collaboration is what makes the world such an amazing place to learn, inspire, and create. **Any contributions or suggestions you make are greatly appreciated!**

Feel free to do any of the following:

- send me an [email](mailto:steven.g.opferman@gmail.com)
- open an issue with the tag "enhancement"
- fork the repo and create a pull request

<p align="right">(<a href="#top">back to top</a>)</p>

## Acknowledgements <a name="acknowledgements"></a>

- The rationale for managing dotfiles this way is explained wonderfully here: <https://www.anishathalye.com/2014/08/03/managing-your-dotfiles/>
- Dotfiles are applied with chezmoi: <https://www.chezmoi.io/>. This repo used Dotbot (<https://github.com/anishathalye/dotbot>) until the migration.

<p align="right">(<a href="#top">back to top</a>)</p>
