#!/usr/bin/env bash

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=helpers.sh
source "$CURRENT_DIR/helpers.sh"

_parse_forward_status() {
  local mutagen_cmd
  mutagen_cmd=$(get_mutagen_cmd)
  local output
  output=$("$mutagen_cmd" forward list 2>/dev/null) || return

  if [[ -z "$output" ]] || [[ "$output" == *"No forwarding sessions"* ]]; then
    return
  fi

  local connected=0 errored=0 total=0

  while IFS= read -r line; do
    case "$line" in
      "Status: Connected"*)
        ((connected++)); ((total++)) ;;
      "Status: "*)
        ((errored++)); ((total++)) ;;
    esac
  done <<< "$output"

  if ((total == 0)); then
    return
  fi

  local icon_forward icon_error
  icon_forward=$(get_tmux_option "@mutagen_status_icon_forward" "⇄")
  icon_error=$(get_tmux_option "@mutagen_status_icon_error" "✗")

  local color_synced color_error color_reset
  color_synced=$(get_tmux_option "@mutagen_status_color_synced" "#[fg=green]")
  color_error=$(get_tmux_option "@mutagen_status_color_error" "#[fg=red]")
  color_reset="#[default]"

  local show_count
  show_count=$(get_tmux_option "@mutagen_status_show_count" "yes")

  local icon color
  if ((errored > 0)); then
    icon="$icon_error"; color="$color_error"
  else
    icon="$icon_forward"; color="$color_synced"
  fi

  local result="${color}${icon}"
  if [[ "$show_count" == "yes" ]] && ((total > 1)); then
    result+=" ${total}"
  fi
  result+="${color_reset}"

  printf '%s' "$result"
}

get_cached_or_run "forward" _parse_forward_status
