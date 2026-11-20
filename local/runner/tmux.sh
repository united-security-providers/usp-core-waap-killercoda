#!/bin/bash

# SPDX-FileCopyrightText: 2026 United Security Providers AG, Switzerland
#
# SPDX-License-Identifier: GPL-3.0-only

# killercoda-like terminal layout: step text (left pane) next to the shell (right pane)
#
# usage: tmux.sh            open (or re-attach to) the "kc" session
#        tmux.sh text <n>   text pane: show step <n> in less, re-rendered on quit (e.g. after a resize)

set -uo pipefail

KC_EMULATOR="${KC_EMULATOR:-/opt/kc/emulator.sh}"
SESSION=kc

if [ "${1:-}" = text ]; then
  n=$2
  title=$("$KC_EMULATOR" title "$n")
  tmux select-pane -t "${TMUX_PANE}" -T "$title"
  while true; do
    { printf '\e[1m%s\e[0m\n' "$title"
      KC_TEXT_WIDTH=$(($(tput cols) - 2)) "$KC_EMULATOR" text "$n"; } \
      | less -R --mouse -P 'q\: reload, mouse/Ctrl-b o\: switch pane'
  done
fi

if ! command -v tmux > /dev/null; then
  echo ">>> tmux not available (runner image outdated? run 'local/kc build'), using a plain shell" >&2
  exec bash --rcfile /opt/kc/kcrc -i
fi
tmux has-session -t "$SESSION" 2> /dev/null && exec tmux attach -t "$SESSION"
exec tmux -f /opt/kc/tmux.conf new-session -s "$SESSION" "$0 text $(cat ~/.kc/current-step 2> /dev/null || echo 0)" \; \
  split-window -h -l 55% "bash --rcfile /opt/kc/kcrc -i; tmux kill-session -t $SESSION" \; \
  select-pane -T terminal
