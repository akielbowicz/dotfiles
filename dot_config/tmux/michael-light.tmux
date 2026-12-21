# michael (light) — generated, do not edit
# Usage: tmux source-file <this file>
set -g status-style "bg=#EBEBEB,fg=#505050"
set -g status-left "#[bg=#070707,fg=#F5F5F5,bold] #S #[bg=#8D8D8D,fg=#F5F5F5] #{session_windows}W #[bg=#EBEBEB] "
set -g status-left-length 40
set -g status-right-length 40
# prefix indicator: inverted badge with the active key table (prefix, resize, ...)
set -g status-right "#{?#{!=:#{client_key_table},root},#[bg=#070707,fg=#F5F5F5,bold] #{client_key_table} #[bg=#EBEBEB],} #[fg=#707070]%H:%M "
set -g window-status-format "#[fg=#707070]#I:#W#[fg=#EBEBEB] "
set -g window-status-current-format "#[fg=#070707,bold]#I:#W#{?window_zoomed_flag,#[bg=#070707,fg=#F5F5F5] Z,}#[bg=#EBEBEB,fg=#EBEBEB] "
set -g window-status-separator ""
set -g mode-style "bg=#2E2E2E,fg=#F5F5F5"
set -g pane-border-style "fg=#8D8D8D"
set -g pane-active-border-style "fg=#070707"
set -g message-style "bg=#EBEBEB,fg=#070707"
set -g message-command-style "bg=#EBEBEB,fg=#070707"
set -g copy-mode-match-style "bg=#2E2E2E,fg=#F5F5F5"
