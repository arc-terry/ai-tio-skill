#!/usr/bin/env bash
set -euo pipefail

printf '%s\n' "$*" >> "${TIO_FAKE_HERDR_LOG:?}"
case "${1:-}:${2:-}" in
  pane:current)
    printf '%s\n' '{"result":{"pane":{"pane_id":"w1:p1","cwd":"/tmp"}}}'
    ;;
  pane:layout)
    printf '%s\n' '{"result":{"layout":{"area":{"width":160}}}}'
    ;;
  pane:split)
    printf '%s\n' '{"result":{"pane":{"pane_id":"w1:p9"}}}'
    ;;
  pane:process-info)
    [[ ${3:-} == --pane && ${4:-} == w1:p9 ]] || exit 64
    if [[ ${TIO_FAKE_HERDR_UNSAFE:-0} == 1 ]]; then
      printf '%s\n' '{"result":{"process_info":{"pane_id":"w1:p9","shell_pid":10,"foreground_processes":[{"pid":11,"name":"editor"}]}}}'
    else
      printf '%s\n' '{"result":{"process_info":{"pane_id":"w1:p9","shell_pid":10,"foreground_processes":[{"pid":10,"name":"bash"}]}}}'
    fi
    ;;
  pane:rename|pane:run) : ;;
  *) exit 2 ;;
esac
