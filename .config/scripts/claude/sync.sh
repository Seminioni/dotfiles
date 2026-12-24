#!/bin/bash
# Publish Claude state from $TMPDIR/claude-waiting as tmux options:
#   @claude_state    (session) best state of the Claude sessions in that tmux session's project
#   @claude_projects (global)  status line list, e.g. "peachy y/n | infrastructure ✓"

tmux list-sessions >/dev/null 2>&1 || exit 0
# hooks fire concurrently; an unserialized older run can finish last and publish stale state
[[ $CLAUDE_SYNC_LOCKED ]] || exec env CLAUDE_SYNC_LOCKED=1 lockf -k "${TMPDIR:-/tmp}/claude-sync.lock" "$0" "$@"

states=$(for f in "${TMPDIR:-/tmp}"/claude-waiting/*; do
	[[ -f $f ]] || continue
	IFS=$'\t' read -r state cwd transcript _ <"$f" || continue
	case $state in
	(✗*) r=1 ;;
	(\?*) r=2 ;;
	(working) r=3 ;;
	(✓*) r=4 ;;
	(*) continue ;;
	esac
	# a prompt the conversation has already moved past is stale
	if ((r <= 2)) && [[ $transcript -nt $f ]]; then
		rm -f "$f"
		continue
	fi
	echo "$r $(basename "${cwd%%/.claude/*}" | tr . _)"
done | sort -n | awk 'BEGIN { i[1] = "y/n"; i[2] = "?"; i[3] = "✻"; i[4] = "✓" } !seen[$2]++ { print i[$1], $2 }')

list=
while read -r s; do
	st=$(awk -v s="$s" '$2 == s { print $1; exit }' <<<"$states")
	if [[ $st ]]; then
		tmux set -t "=$s:" @claude_state "$st"
		[[ $st == y/n || $st == '?' ]] && c='#[fg=#d97757 bold]' || c='#[fg=#727169]'
		[[ $st == ✻ ]] && icon='#{A/2:·,✢,✳,✶,✻,✽}' || icon=$st # Claude's own spinner frames
		list+="${list:+#[fg=#727169] | }$c$s $icon#[default]"
	else
		tmux set -u -t "=$s:" @claude_state 2>/dev/null
	fi
done < <(tmux list-sessions -F '#{session_name}')
tmux set -g @claude_projects "$list"
tmux list-clients -F '#{client_name}' | while read -r c; do tmux refresh-client -S -t "$c"; done
