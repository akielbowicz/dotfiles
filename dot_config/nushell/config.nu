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
# michael per-client theme — tmux-theme swaps this file's contents:
# phone = michael-dark (grayscale), desktop = stock nushell colors
source ~/.config/nushell/color-theme.nu

# Live LS_COLORS sync: tmux-theme writes ~/.cache/nushell-ls-colors
# (gray string for phone, empty for desktop). A pre_prompt hook re-reads
# it so EXISTING shells flip at the next prompt; env vars propagate from
# hooks, color_config does not (nu isolates config mutations in closures).
let ls_colors_cache = ($env.HOME | path join '.cache' 'nushell-ls-colors')
if ($ls_colors_cache | path exists) {
    let lc = (open --raw $ls_colors_cache | str trim)
    if ($lc | is-empty) {
        if ('LS_COLORS' in $env) { hide-env LS_COLORS }
    } else { $env.LS_COLORS = $lc }
}
$env.config.hooks.pre_prompt = (
    $env.config.hooks.pre_prompt? | default [] | append {||
        let p = ($env.HOME | path join '.cache' 'nushell-ls-colors')
        if ($p | path exists) {
            let lc = (open --raw $p | str trim)
            if ($lc | is-empty) {
                if ('LS_COLORS' in $env) { hide-env LS_COLORS }
            } else { $env.LS_COLORS = $lc }
        }
    }
)
