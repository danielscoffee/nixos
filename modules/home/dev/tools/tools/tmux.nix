{ pkgs, ... }:
{
  programs.tmux = {
    enable = true;
    mouse = true;
    keyMode = "vi";
    prefix = "M-s";

    plugins = with pkgs.tmuxPlugins; [ resurrect ];

    extraConfig = ''
      set -g extended-keys on
      set -g extended-keys-format csi-u
      # Let apps copy to the outer terminal's clipboard with OSC 52; the
      # sandboxed agents cannot reach the tmux socket to do it otherwise.
      set -g set-clipboard on

      set-option -g status-position top
      # Rosé Pine (matches dshell).
      set -g status-style "bg=#191724,fg=#e0def4"
      set -g window-status-current-style "bg=#ebbcba,fg=#191724"
      set -g pane-border-style "fg=#26233a"
      set -g pane-active-border-style "fg=#ebbcba"
      set -g message-style "bg=#26233a,fg=#e0def4"
      set -g mode-style "bg=#403d52,fg=#e0def4"

      unbind C-b
      setw -g mode-keys vi

      bind M-c attach-session -c "#{pane_current_path}"

      bind-key "T" run-shell "sesh connect \"$(
        sesh list --icons | fzf-tmux -p 80%,70% \
          --no-sort --ansi --border-label ' sesh ' --prompt '⚡  ' \
          --header '  ^a all ^t tmux ^g configs ^x zoxide ^d tmux kill ^f find' \
          --bind 'tab:down,btab:up' \
          --bind 'ctrl-a:change-prompt(⚡  )+reload(sesh list --icons)' \
          --bind 'ctrl-t:change-prompt(🪟  )+reload(sesh list -t --icons)' \
          --bind 'ctrl-g:change-prompt(⚙️  )+reload(sesh list -c --icons)' \
          --bind 'ctrl-x:change-prompt(📁  )+reload(sesh list -z --icons)' \
          --bind 'ctrl-f:change-prompt(🔎  )+reload(fd -H -d 2 -t d -E .Trash . ~)' \
          --bind 'ctrl-d:execute(tmux kill-session -t {2..})+change-prompt(⚡  )+reload(sesh list --icons)' \
          --preview-window 'right:55%' \
          --preview 'sesh preview {}'
      )\""
    '';
  };

  home.packages = with pkgs; [ sesh ];
}
