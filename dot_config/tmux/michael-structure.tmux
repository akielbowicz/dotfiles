# michael status structure — generated, do not edit
# Layout only: formats, lengths, separator. Colors come from the @m_*
# palette (michael-dark/light); values are '##'-escaped so tmux format
# expansion (#{E:@m_*}) yields '#XXXXXX'.
set -g status-left "#[bg=#{E:@m_ink},fg=#{E:@m_bg},bold] #S #[bg=#{E:@m_faint},fg=#{E:@m_bg}] #{session_windows}W #[bg=#{E:@m_alt}] "
set -g status-left-length 40
set -g status-right-length 40
set -g status-right "#[bg=#{E:@m_ink},fg=#{E:@m_bg},bold]#{?#{!=:#{client_key_table},root}, #{client_key_table} ,}#[bg=#{E:@m_alt}] #[fg=#{E:@m_muted}]%H:%M "
set -g window-status-format "#[fg=#{E:@m_muted}]#I:#W#[bg=#{E:@m_alt},fg=#{E:@m_alt}] "
set -g window-status-current-format "#[fg=#{E:@m_ink},bold]#I:#W#[bg=#{E:@m_ink},fg=#{E:@m_bg}]#{?window_zoomed_flag, Z,}#[bg=#{E:@m_alt},fg=#{E:@m_alt}] "
set -g window-status-separator ""
