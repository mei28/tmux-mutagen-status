#!/usr/bin/env bash

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sync_output=$("$CURRENT_DIR/mutagen_sync_status.sh")
forward_output=$("$CURRENT_DIR/mutagen_forward_status.sh")

result=""
[[ -n "$sync_output" ]] && result+="$sync_output"
if [[ -n "$forward_output" ]]; then
  [[ -n "$result" ]] && result+=" "
  result+="$forward_output"
fi

printf '%s' "$result"
