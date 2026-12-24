#!/bin/bash

dir="${TMPDIR:-/tmp}/claude-waiting"
[[ -t 0 ]] || input=$(cat)
sid=$(jq -r '.session_id // empty' <<<"$input" 2>/dev/null)

if [[ -n $sid ]]; then
	state=$1
	event=$(jq -r '.hook_event_name' <<<"$input")
	key=$(jq -c '.tool_input // empty' <<<"$input" | md5 -q)
	[[ -z $state && $event != SessionEnd ]] && state=working
	if [[ -z $state ]]; then
		rm -f "$dir/$sid"
	elif [[ $event == PostToolUse ]] && IFS=$'\t' read -r cur _ _ pending <"$dir/$sid" 2>/dev/null && [[ $cur == ✗* && $pending != "$key" ]]; then
		:
	else
		mkdir -p "$dir"
		jq -r --arg s "$state" --arg k "$key" --arg p "$CLAUDE_PROJECT_DIR" '[$s, (if $p != "" then $p else .cwd end), .transcript_path, $k] | @tsv' <<<"$input" >"$dir/$sid"
	fi
	(~/.config/scripts/claude/sync.sh >/dev/null 2>&1 &)
fi

[[ -n $TMUX_PANE ]] || exit 0
command -v tmux >/dev/null 2>&1 || exit 0

if [[ -z $1 ]]; then
	tmux set -p -u -t "$TMUX_PANE" @job 2>/dev/null
	exit 0
fi

visible=$(tmux display -p -t "$TMUX_PANE" '#{&&:#{window_active},#{session_attached}}' 2>/dev/null)
[[ $visible == 1 ]] && exit 0

tmux set -p -t "$TMUX_PANE" @job "$1" 2>/dev/null
exit 0
