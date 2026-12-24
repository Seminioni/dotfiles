#!/bin/bash

selected=$(fd . "$HOME/documents" --type=dir --max-depth=2 --min-depth=2 --full-path |
	sed "s|^$HOME/documents/||" |
	fzf --layout=reverse --margin=45%,30%,0,30% --info=hidden --no-separator --no-scrollbar \
		--prompt='› ' --pointer=' ' --gutter=' ' --highlight-line \
		--color='fg:#cdcdcd,bg:-1,fg+:#141414,bg+:#e6c384,hl:#e6c384,hl+:#141414,gutter:-1,prompt:#e6c384,pointer:#141414')
[[ $selected ]] && selected="$HOME/documents/$selected"

[[ ! $selected ]] && exit 0

selected_name=$(basename "$selected" | tr . _)
echo "$selected_name"
echo "$selected"
if ! tmux has-session -t "$selected_name"; then
	echo "no session"
	tmux new-session -ds "$selected_name" -c "$selected"
	tmux select-window -t "$selected_name:1"
fi
tmux switch-client -t "$selected_name"

if tmux has-session -t 0; then
	tmux kill-session -t 0
fi
