#!/bin/bash

eval "$(/opt/homebrew/bin/brew shellenv)"
export PATH="$HOME/.local/bin:$PATH"
tmux=/opt/homebrew/bin/tmux

last="$("$tmux" ls -F '#{session_last_attached} #{session_name}' 2>/dev/null | grep -v ' _' | sort -rn | head -1 | cut -d' ' -f2-)"

if [ -n "$last" ]; then
	exec "$tmux" attach -t "=$last"
fi

exec "$tmux" new-session -A -s main
