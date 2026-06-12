#!/bin/zsh
set -euo pipefail

repo_dir="${1:-/Users/andrelobo/Documents/InteliGrupo/ponderadas/terraform-aws-get-started}"
state_file="$repo_dir/.capture_window_id"

window_id=""
if [[ -f "$state_file" ]]; then
  window_id="$(cat "$state_file")"
fi

osascript <<APPLESCRIPT
tell application "Terminal"
  repeat with w in windows
    try
      set win_name to name of w
      if ("$window_id" is not "" and (id of w as string) is "$window_id") or win_name contains "terraform-ponderada-capture" then
        close w saving no
      end if
    end try
  end repeat
end tell
APPLESCRIPT

rm -f "$state_file"
