#!/usr/bin/env bash

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$CURRENT_DIR/scripts/helpers.sh"

mutagen_interpolation=(
  "\#{mutagen_status}"
  "\#{mutagen_sync_status}"
  "\#{mutagen_forward_status}"
)

mutagen_commands=(
  "#($CURRENT_DIR/scripts/mutagen_status.sh)"
  "#($CURRENT_DIR/scripts/mutagen_sync_status.sh)"
  "#($CURRENT_DIR/scripts/mutagen_forward_status.sh)"
)

do_interpolation() {
  local result="$1"
  for ((i=0; i<${#mutagen_commands[@]}; i++)); do
    result="${result//${mutagen_interpolation[$i]}/${mutagen_commands[$i]}}"
  done
  echo "$result"
}

update_tmux_option() {
  local option="$1"
  local value
  value="$(get_tmux_option "$option")"
  local new_value
  new_value="$(do_interpolation "$value")"
  set_tmux_option "$option" "$new_value"
}

update_tmux_option "status-right"
update_tmux_option "status-left"
