#!/bin/bash
# popup.sh open <term|claude|git> [src-session]
# popup.sh swap <term|claude|git> <popup-session> <popup-client>

action=$1
kind=$2

if [[ $action == swap ]]; then
	src=${3#_*_}
else
	src=${3:-$(tmux display -p '#S')}
fi

session=_${kind}_${src}
dir=$(tmux display -p -t "=$src:" '#{session_path}')

if ! tmux has -t "=$session" 2>/dev/null; then
	case $kind in
	term) tmux new-session -d -s "$session" -c "$dir" ;;
	git) tmux new-session -d -s "$session" -c "$dir" lazygit ;;
	claude) tmux new-session -d -s "$session" -c "$dir" claude agents ;;
	esac
	tmux set -t "=$session:" key-table popup
	tmux set -t "=$session:" prefix None
	tmux set -t "=$session:" status off
	if [[ $kind == claude ]]; then
		tmux set -t "=$session:" status on
		tmux set -t "=$session:" status-position top
		tmux set -t "=$session:" status-style bg=default
		tmux set -t "=$session:" status-left ''
		tmux set -t "=$session:" status-right '#[fg=#d97757,bold]M-w to close '
		tmux set -t "=$session:" window-status-format ''
		tmux set -t "=$session:" window-status-current-format ''
	fi
fi

if [[ $kind == claude ]]; then
	for f in "${TMPDIR:-/tmp}"/claude-waiting/*; do
		IFS=$'\t' read -r state cwd _ 2>/dev/null <"$f" || continue
		[[ $state == ✓* && $(basename "${cwd%%/.claude/*}" | tr . _) == "$src" ]] && rm -f "$f"
	done
	~/.config/scripts/claude/sync.sh
fi

if [[ $action == open ]]; then
	exec tmux attach -t "=$session" >/dev/null
fi

client=$4
if [[ $3 == "$session" ]]; then
	exec tmux detach-client -t "$client"
fi

case $kind in
term) colour='#6e94b2' ;;
claude) colour='#d97757' ;;
git) colour='#7fa563' ;;
esac

outer=$(tmux list-clients -t "=$src:" -F '#{client_name}' | head -1)
tmux switch-client -c "$client" -t "=$session"
tmux switch-client -c "$client" -T popup
[[ $outer ]] && tmux display-popup -c "$outer" -S "fg=$colour"
