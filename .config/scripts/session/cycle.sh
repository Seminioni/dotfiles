#!/bin/bash

current="$(tmux display -p '#S')"
sessions="$(tmux ls -F '#S' | grep -v '^_')"

if [ "$1" = prev ]; then
	sessions="$(echo "$sessions" | tail -r)"
fi

next="$(echo "$sessions" | grep -A1 -x -F "$current" | tail -n +2)"
[ -z "$next" ] && next="$(echo "$sessions" | head -1)"

tmux switch-client -t "=$next"
