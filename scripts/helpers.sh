#!/usr/bin/env bash

get_tmux_option() {
  local option="$1"
  local default_value="$2"
  local option_value
  option_value=$(tmux show-option -gqv "$option" 2>/dev/null) || true
  if [[ -z "$option_value" ]]; then
    echo "$default_value"
  else
    echo "$option_value"
  fi
}

set_tmux_option() {
  local option="$1"
  local value="$2"
  tmux set-option -gq "$option" "$value"
}

get_mutagen_cmd() {
  get_tmux_option "@mutagen_status_mutagen_cmd" "mutagen"
}

get_cache_seconds() {
  get_tmux_option "@mutagen_status_cache_seconds" "5"
}

_file_mtime() {
  if stat -f%m "$1" &>/dev/null; then
    stat -f%m "$1"
  else
    stat -c%Y "$1" 2>/dev/null || echo 0
  fi
}

get_cached_or_run() {
  local key="$1"
  shift
  local cache_dir
  cache_dir="/tmp/tmux-mutagen-status-$(id -u)"
  local cache_file="${cache_dir}/${key}"
  local ttl
  ttl=$(get_cache_seconds)

  mkdir -p "$cache_dir"

  if [[ -f "$cache_file" ]]; then
    local now mtime age
    now=$(date +%s)
    mtime=$(_file_mtime "$cache_file")
    age=$((now - mtime))
    if ((age < ttl)); then
      cat "$cache_file"
      return
    fi
  fi

  local result
  result=$("$@") || result=""
  printf '%s' "$result" > "$cache_file"
  printf '%s' "$result"
}
