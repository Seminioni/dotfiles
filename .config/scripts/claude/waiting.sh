#!/bin/bash

~/.config/scripts/claude/sync.sh
status=$(tmux list-sessions -F '#{@claude_state} #{session_name}' | awk '
	BEGIN { r["y/n"] = 1; r["?"] = 2; r["✻"] = 3; r["✓"] = 4 }
	$1 in r { print r[$1], $2 }' | sort -n | awk '
	BEGIN { i[1] = "y/n"; i[2] = " ? "; i[3] = " ✻ "; i[4] = " ✓ " }
	{ print i[$1] " " $2 }')

selected=$({
	[[ $status ]] && echo "$status"
	tmux list-sessions -F '#S' | sed -n 's/^_claude_//p' | grep -vxF -f <(awk '{ print $NF }' <<<"$status") | sed 's/^/    /'
} | fzf --no-sort --info=hidden --layout=reverse --no-separator --no-scrollbar \
	--prompt='› ' --pointer=' ' --marker=' ' --gutter=' ' --highlight-line \
	--color='fg:#d97757,bg:-1,fg+:#141414,bg+:#d97757,hl:#e5c890,hl+:#141414,gutter:-1,prompt:#d97757,pointer:#141414' \
	--preview 'tmux capture-pane -ept "=_claude_"{-1}":" 2>/dev/null | grep "[^[:space:]]" | tail -n "$FZF_PREVIEW_LINES"' \
	--preview-window 'down,70%,border-top')

[[ $selected ]] || exit 0

session=${selected##* }
client=$(tmux display -p '#{client_name}')
tmux switch-client -t "=$session"
tmux run-shell -b "sleep 0.1; tmux display-popup -c '$client' -w 80% -h 85% -b heavy -S fg=#d97757 -E ~/.config/scripts/popup.sh open claude '$session'"
