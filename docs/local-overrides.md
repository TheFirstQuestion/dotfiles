# Local overrides

Each file below is machine-only and not tracked in git. chezmoi never writes them. If one is missing, nothing breaks.

| Local file | Shared file | Which wins on conflict |
| ------------ | ------------- | ------------------------ |
| `~/.ssh/config.local` | `~/.ssh/config` (from `home/private_dot_ssh/private_config.tmpl`, `Include` at top) | Local wins |
| `~/.zshrc.local` | `~/.zshrc` (from `home/dot_zshrc.tmpl`, `source` under the "Machine-specific environment variables" comment, after the layer `zsh/env.zsh` fragments) | Last definition wins: local overrides everything above the `source` line, anything below it overrides local |
| `~/.gitconfig.local` | `~/.gitconfig` (from `home/dot_gitconfig.tmpl`, `[include]` at end) | Local wins |
| `~/.claude/settings.local.json` | `~/.claude/settings.json` | Local wins for scalar settings; arrays such as permissions are merged. Not a documented Claude Code settings file; machine-local directories now go in `~/.config/dotfiles/claude.local.json` (next row) |
| `~/.config/dotfiles/claude.local.json` | `~/.claude/settings.json`, generated from the `claude/settings.json` fragment of each layer (`layers/shared`, `layers/macos`, the group, the machine) | The local fragment is merged last: objects deep-merge, arrays are concatenated and de-duplicated, scalars take the local value. Holds `autoMode.environment` and `permissions.additionalDirectories` |
