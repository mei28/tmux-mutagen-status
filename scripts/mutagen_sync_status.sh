#!/usr/bin/env bash

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=helpers.sh
source "$CURRENT_DIR/helpers.sh"

_parse_sync_status() {
  local mutagen_cmd
  mutagen_cmd=$(get_mutagen_cmd)
  local output
  output=$("$mutagen_cmd" sync list 2>/dev/null) || return

  if [[ -z "$output" ]] || [[ "$output" == *"No synchronization sessions"* ]]; then
    return
  fi

  local synced=0 syncing=0 paused=0 errored=0 total=0

  while IFS= read -r line; do
    case "$line" in
      "Status: Watching for changes"*)
        ((synced++)); ((total++)) ;;
      "Status: Scanning"*|"Status: Staging"*|"Status: Transitioning"*|"Status: Reconciling"*|"Status: Saving"*|"Status: Connecting"*)
        ((syncing++)); ((total++)) ;;
      "Status: Paused"*|"Status: [Paused]"*)
        ((paused++)); ((total++)) ;;
      "Status: Halted"*)
        ((errored++)); ((total++)) ;;
      "Status: "*)
        ((syncing++)); ((total++)) ;;
    esac
  done <<< "$output"

  if ((total == 0)); then
    return
  fi

  local icon_synced icon_syncing icon_paused icon_error
  icon_synced=$(get_tmux_option "@mutagen_status_icon_synced" "✓")
  icon_syncing=$(get_tmux_option "@mutagen_status_icon_syncing" "⟳")
  icon_paused=$(get_tmux_option "@mutagen_status_icon_paused" "⏸")
  icon_error=$(get_tmux_option "@mutagen_status_icon_error" "✗")

  local color_synced color_syncing color_paused color_error color_reset
  color_synced=$(get_tmux_option "@mutagen_status_color_synced" "#[fg=green]")
  color_syncing=$(get_tmux_option "@mutagen_status_color_syncing" "#[fg=yellow]")
  color_paused=$(get_tmux_option "@mutagen_status_color_paused" "#[fg=grey]")
  color_error=$(get_tmux_option "@mutagen_status_color_error" "#[fg=red]")
  color_reset="#[default]"

  local show_count show_detail
  show_count=$(get_tmux_option "@mutagen_status_show_count" "yes")
  show_detail=$(get_tmux_option "@mutagen_status_show_detail" "no")

  local result=""

  if [[ "$show_detail" == "yes" ]]; then
    ((synced > 0))  && result+="${color_synced}${icon_synced}${synced}${color_reset} "
    ((syncing > 0)) && result+="${color_syncing}${icon_syncing}${syncing}${color_reset} "
    ((paused > 0))  && result+="${color_paused}${icon_paused}${paused}${color_reset} "
    ((errored > 0)) && result+="${color_error}${icon_error}${errored}${color_reset} "
    result="${result% }"
  else
    local icon color
    if ((errored > 0)); then
      icon="$icon_error"; color="$color_error"
    elif ((syncing > 0)); then
      icon="$icon_syncing"; color="$color_syncing"
    elif ((paused > 0)); then
      icon="$icon_paused"; color="$color_paused"
    else
      icon="$icon_synced"; color="$color_synced"
    fi

    result="${color}${icon}"
    if [[ "$show_count" == "yes" ]] && ((total > 1)); then
      result+=" ${total}"
    fi
    result+="${color_reset}"
  fi

  printf '%s' "$result"
}

get_cached_or_run "sync" _parse_sync_status
