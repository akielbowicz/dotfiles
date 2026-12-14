# config.nu - Nushell configuration
# Mirrors Bluefin's fish/bling.fish setup

# =============================================================================
# Aliases (from bling.fish)
# =============================================================================

# eza aliases (ls replacement)
alias ll = eza -l --icons=auto --group-directories-first
alias l. = eza -d .*
# alias ls = eza
alias l1 = eza -1

# ugrep aliases (grep replacement)
alias grep = ug
alias egrep = ug -E
alias fgrep = ug -F
alias xzgrep = ug -z
alias xzegrep = ug -zE
alias xzfgrep = ug -zF

# bat for cat
alias cat = bat --style=plain --pager=never

# Custom aliases (from your config.fish)
alias jg = just --global-justfile

# =============================================================================
# Tool Initializations
# =============================================================================

# Zoxide (smarter cd)
source ~/.zoxide.nu

# Atuin (shell history)
source ~/.cache/nushell/atuin.nu

# atuin init nu names both of its keybindings "atuin", which nushell flags as
# shared_keybindings_name. Rename later duplicates so this survives atuin
# regenerating the cache file.
$env.config.keybindings = (
    $env.config.keybindings
    | enumerate
    | each {|e|
        let seen = ($e.index > 0 and ($env.config.keybindings
            | first $e.index
            | any {|k| $k.name == $e.item.name}))
        if $seen {
            $e.item | update name {|r| $"($r.name)-($e.index)" }
        } else {
            $e.item
        }
    })

# Starship is auto-loaded from vendor/autoload

# =============================================================================
# rbenv (Ruby version manager)
# =============================================================================
# Note: rbenv doesn't have native nushell support
# Add shims to PATH in env.nu instead

# =============================================================================
# Settings
# =============================================================================

$env.config.show_banner = false

source "~/.cache/nushell/carapace.nu"

# Ptyxis tab color based on git repository
source "~/.config/nushell/ptyxis_tab_color.nu"

# =============================================================================
# GitHub CLI auto-auth per directory (account mappings in private.nu)
# =============================================================================

source "~/.config/nushell/private.nu"
# michael per-client theme — tmux-theme writes ~/.cache/nushell-theme.json
# ({color_config: {...}, ls_colors: "..."}; desktop = empty stub).
# A pre_prompt hook applies it live in every running shell at each prompt.
$env.MICHAEL_STOCK_COLOR_CONFIG = $env.config.color_config
$env.config.hooks.pre_prompt = (
    $env.config.hooks.pre_prompt? | default [] | append {||
        let t = (if ('~/.cache/nushell-theme.json' | path exists) {
            open '~/.cache/nushell-theme.json'
        } else { { color_config: {}, ls_colors: '' } })
        $env.config.color_config = ($env.MICHAEL_STOCK_COLOR_CONFIG | merge ($t.color_config? | default {}))
        let lc = ($t | get ls_colors? | default null)
        if ($lc != null) {
            if ($lc | is-empty) { hide-env LS_COLORS } else { $env.LS_COLORS = $lc }
        }
    }
)
