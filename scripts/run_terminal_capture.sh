#!/bin/zsh
set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: $0 <repo_dir> <screenshot_path> <command...>" >&2
  exit 1
fi

repo_dir="$1"
shift
screenshot_path="$1"
shift
command_string="$*"
state_file="$repo_dir/.capture_window_id"

tmp_script="$(mktemp -t terraform-ponderada-capture)"
cat > "$tmp_script" <<'EOF'
#!/bin/zsh
set -euo pipefail
cd "__REPO_DIR__"
eval "$(/usr/bin/python3 - <<'PY'
import csv
import shlex
from pathlib import Path

csv_path = Path('/Users/andrelobo/Downloads/codex-enderecamento-deployer_accessKeys.csv')
with csv_path.open(newline='') as f:
    row = next(csv.DictReader(f))
key = row.get('Access key ID') or row.get('\ufeffAccess key ID')
secret = row['Secret access key']
print(f'export AWS_ACCESS_KEY_ID={shlex.quote(key)}')
print(f'export AWS_SECRET_ACCESS_KEY={shlex.quote(secret)}')
print('unset AWS_SESSION_TOKEN')
print('export AWS_PAGER=\"\"')
print('export AWS_DEFAULT_REGION=us-west-2')
PY
)"
printf '\033c'
__COMMAND__
echo
echo "[captura concluida]"
EOF

/usr/bin/perl -0pi -e "s#__REPO_DIR__#${repo_dir//\#/\\#}#g" "$tmp_script"
/usr/bin/perl -0pi -e "s#__COMMAND__#${command_string//\#/\\#}#g" "$tmp_script"
chmod +x "$tmp_script"

window_id=""
if [[ -f "$state_file" ]]; then
  window_id="$(cat "$state_file")"
fi

if [[ -n "$window_id" ]]; then
  window_id="$(osascript <<APPLESCRIPT
tell application "Terminal"
  repeat with w in windows
    if (id of w as string) is "$window_id" then
      return id of w as string
    end if
  end repeat
  return ""
end tell
APPLESCRIPT
)"
fi

if [[ -z "$window_id" ]]; then
  window_id="$(osascript <<APPLESCRIPT
tell application "Terminal"
  activate
  do script ""
  set bounds of front window to {60, 80, 1140, 980}
  do script "printf '\\\\e]0;terraform-ponderada-capture\\\\a'" in selected tab of front window
  return id of front window as string
end tell
APPLESCRIPT
)"
  printf '%s' "$window_id" > "$state_file"
fi

osascript <<APPLESCRIPT
tell application "Terminal"
  repeat with w in windows
    if (id of w as string) is "$window_id" then
      activate
      do script "zsh $tmp_script" in selected tab of w
      set bounds of w to {60, 80, 1140, 980}
      exit repeat
    end if
  end repeat
end tell
APPLESCRIPT

osascript <<APPLESCRIPT
tell application "Terminal"
  repeat with w in windows
    if (id of w as string) is "$window_id" then
      repeat while busy of selected tab of w is true
        delay 0.5
      end repeat
      exit repeat
    end if
  end repeat
end tell
APPLESCRIPT

osascript <<APPLESCRIPT
tell application "Terminal"
  repeat with w in windows
    if (id of w as string) is "$window_id" then
      set {left_edge, top_edge, right_edge, bottom_edge} to bounds of w
      set capture_width to right_edge - left_edge
      set capture_height to bottom_edge - top_edge
      set capture_rect to (left_edge as string) & "," & (top_edge as string) & "," & (capture_width as string) & "," & (capture_height as string)
      do shell script "mkdir -p " & quoted form of POSIX path of (do shell script "dirname " & quoted form of "$screenshot_path")
      do shell script "screencapture -R" & capture_rect & " " & quoted form of "$screenshot_path"
      exit repeat
    end if
  end repeat
end tell
APPLESCRIPT

rm -f "$tmp_script"
