if status is-interactive
    # Commands to run in interactive sessions can go here
end

function __hist_prev_cmd
    echo $history[1]
end
abbr -a '!!' --position anywhere -f __hist_prev_cmd

function __hist_prev_args
    string replace -r '^\S+\s*' '' -- "$history[1]"
end
abbr -a '!*' --position anywhere -f __hist_prev_args

function __cd_repeat_dot
    echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
end
abbr -a __cd_up -r '^\.\.+$' -f __cd_repeat_dot

function git-auth
    eval (ssh-agent -c)
    ssh-add ~/.ssh/id_gitauth
end
abbr -a pyso 'git-auth; source (git rev-parse --show-toplevel)/.venv/bin/activate.fish'

abbr -a la 'eza --icons --group-directories-first -a'
abbr -a ll 'eza --icons --group-directories-first -alh'
abbr -a ls 'eza --icons --group-directories-first -lh'

abbr -a vi 'nvim'
abbr -a vim 'nvim'

set -g fish_greeting
set -g fish_key_bindings fish_vi_key_bindings

set -gx EDITOR nvim
set -gx VISUAL nvim

fzf --fish | source
zoxide init fish | source
