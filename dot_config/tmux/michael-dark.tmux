# michael (dark) — generated, do not edit
# Usage: tmux source-file <this file>
set -g status-style "bg=#161616,fg=#9B9B9B"
set -g status-left "#[bg=#F5F5F5,fg=#070707,bold] #S #[bg=#5D5D5D,fg=#070707] #{session_windows}W #[bg=#161616] "
set -g status-left-length 40
set -g status-right-length 40
# prefix indicator: inverted badge with the active key table (prefix, resize, ...)
set -g status-right "#{?#{!=:#{client_key_table},root},#[bg=#F5F5F5,fg=#070707,bold] #{client_key_table} #[bg=#161616],} #[fg=#7A7A7A]%H:%M "
set -g window-status-format "#[fg=#7A7A7A]#I:#W#[fg=#161616] "
set -g window-status-current-format "#[fg=#F5F5F5,bold]#I:#W#{?window_zoomed_flag,#[bg=#F5F5F5,fg=#070707] Z,}#[bg=#161616,fg=#161616] "
set -g window-status-separator ""
set -g mode-style "bg=#C4C4C4,fg=#070707"
set -g pane-border-style "fg=#5D5D5D"
set -g pane-active-border-style "fg=#F5F5F5"
set -g message-style "bg=#161616,fg=#F5F5F5"
set -g message-command-style "bg=#161616,fg=#F5F5F5"
set -g copy-mode-match-style "bg=#C4C4C4,fg=#070707"
