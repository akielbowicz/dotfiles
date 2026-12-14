# Desktop client styles — sourced from ~/.tmux.conf; tmux-theme re-sources
# this when switching back from the phone (michael) theme.
set -g mode-style "bg=colour24,fg=colour255"

set -g status-position bottom
set -g status-justify left
set -g status-left-length 40
set -g status-right-length 100

set -g status-style "bg=colour235,fg=colour248"
set -g status-left "#[bg=colour24,fg=colour255,bold] #S #[bg=colour238,fg=colour255] #{session_windows}W #[bg=colour235] "
set -g status-right "#{?#{!=:#{client_key_table},root},#[fg=colour196 bold][#{client_key_table}] #[fg=colour240]|,}#[fg=colour244]#{=40:pane_current_path} #[fg=colour240]|#[fg=colour248] #{pane_current_command} #[fg=colour240]|#[fg=colour214] #{window_panes}P #[fg=colour240]|#[fg=colour255] %H:%M"

# Window tabs — show directory basename instead of shell name
set -g automatic-rename on
set -g automatic-rename-format "#{b:pane_current_path}"
set -g window-status-format "#[fg=colour244] #I:#{b:pane_current_path}#{?window_activity_flag, *,} "
set -g window-status-current-format "#[bg=colour24,fg=colour255,bold] #I:#{b:pane_current_path}#{?window_zoomed_flag, Z,} "
set -g window-status-separator ""
set -g window-status-activity-style "fg=colour214"

set -g display-panes-time 2000
set -g pane-border-style "fg=colour238"
set -g pane-active-border-style "fg=colour24"
set -g message-style "bg=colour24,fg=colour255"
