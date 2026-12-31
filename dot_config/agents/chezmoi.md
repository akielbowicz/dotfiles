# Dotfiles & Configuration Management

Configurations are managed with **chezmoi**.

| | |
|---|---|
| Source repo | `~/para/areas/dev/gh/ak/dotfiles` |
| Symlink | `~/para/resources/dotfiles` |

## Common commands

```bash
chezmoi add <path>     # track a new file
chezmoi edit <path>    # edit source and apply
chezmoi apply          # apply source to home
chezmoi diff           # preview changes
chezmoi managed        # list tracked files
```

## Tracked files

| Source | Target |
|--------|--------|
| `AGENTS.md` | `~/AGENTS.md` |
| `private_dot_claude/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `private_dot_claude/private_settings.json` | `~/.claude/settings.json` |
| `private_dot_claude/statusline-command.sh` | `~/.claude/statusline-command.sh` |
| `dot_config/nushell/` | `~/.config/nushell/` |
| `dot_config/agents/` | `~/.config/agents/` |
| `dot_config/atuin/config.toml` | `~/.config/atuin/config.toml` |
| `dot_config/helix/config.toml` | `~/.config/helix/config.toml` |
| `dot_config/starship.toml` | `~/.config/starship.toml` |
| `dot_gitconfig.tmpl` | `~/.gitconfig` |
| `dot_gitignore` | `~/.gitignore` |
| `dot_gitattributes_global` | `~/.gitattributes_global` |
| `dot_tmux.conf.tmpl` | `~/.tmux.conf` |
| `dot_omp/private_agent/private_config.yml` | `~/.omp/agent/config.yml` |
| `dot_omp/private_agent/symlink_AGENTS.md.tmpl` | `~/.omp/agent/AGENTS.md` → `~/AGENTS.md` (omp skips `~/AGENTS.md` inside repos) |
| `dot_omp/private_agent/RULES.md` | `~/.omp/agent/RULES.md` (hard rules; the only global rules omp subagents receive) |
| `dot_pi/agent/symlink_APPEND_SYSTEM.md.tmpl` | `~/.pi/agent/APPEND_SYSTEM.md` → `~/.omp/agent/RULES.md` (same rules for pi) |
| `Brewfile` | `~/Brewfile` |
| `run_once_install-packages.sh.tmpl` | runs `brew bundle` on first apply |

## Not tracked (stays on machine only)

| Path | Reason |
|------|--------|
| `~/.config/git/private` | url rewrites + `includeIf` — would leak account names |
| `~/.config/git/profiles/` | per-account name/email |
| `~/.config/chezmoi/chezmoi.toml` | contains `[data]` with git identities |
