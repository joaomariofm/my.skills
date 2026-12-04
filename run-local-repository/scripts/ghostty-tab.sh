#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage:
  ghostty-tab.sh list
  ghostty-tab.sh start --label <label> --cwd <dir> --log <file> -- <command...>
  ghostty-tab.sh stop <tab-id>

list   One line per tab: window-id, tab-id, selected, tty, cwd, title.
start  Opens a named tab in the caller's Ghostty window without taking focus,
       runs the command there and appends its output to the log file.
       Prints the new tab id.
stop   Sends Ctrl-C to the tab's terminal, then closes the tab.
EOF
  exit 2
}

[ "$(uname)" = "Darwin" ] || { echo "Ghostty scripting needs macOS." >&2; exit 1; }
[ -d /Applications/Ghostty.app ] || { echo "Ghostty.app not found." >&2; exit 1; }

caller_tty() {
  local pid="${CLAUDE_PID:-$PPID}" tty
  while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    tty="$(ps -o tty= -p "$pid" | tr -d ' ')"
    if [ -n "$tty" ] && [ "$tty" != "??" ]; then
      echo "/dev/$tty"
      return
    fi
    pid="$(ps -o ppid= -p "$pid" | tr -d ' ')"
  done
}

cmd_list() {
  osascript <<'OSA'
set sep to character id 9
tell application "Ghostty"
  set out to ""
  repeat with w in windows
    repeat with t in tabs of w
      set term to focused terminal of t
      set out to out & (id of w) & sep & (id of t) & sep & (selected of t) & sep & (tty of term) & sep & (working directory of term) & sep & (name of t) & linefeed
    end repeat
  end repeat
  return out
end tell
OSA
}

cmd_start() {
  local label="" cwd="" log=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --label) label="$2"; shift 2 ;;
      --cwd) cwd="$2"; shift 2 ;;
      --log) log="$2"; shift 2 ;;
      --) shift; break ;;
      *) usage ;;
    esac
  done
  [ -n "$label" ] && [ -n "$cwd" ] && [ -n "$log" ] && [ $# -gt 0 ] || usage
  [ -d "$cwd" ] || { echo "No such directory: $cwd" >&2; exit 1; }
  mkdir -p "$(dirname "$log")"
  local command="$*"
  local header
  header="== $(date '+%Y-%m-%d %H:%M:%S') $label | $cwd | $(git -C "$cwd" rev-parse --short HEAD 2>/dev/null || echo no-git) | $command"
  printf '%s\n' "$header" >>"$log"
  local input
  input="{ $command ; } 2>&1 | tee -a $(printf '%q' "$log")"
  osascript - "$label" "$cwd" "$input" "$(caller_tty)" <<'OSA'
on run argv
  set theLabel to item 1 of argv
  set theDir to item 2 of argv
  set theInput to item 3 of argv
  set callerTty to item 4 of argv
  tell application "Ghostty"
    set targetWindow to missing value
    if callerTty is not "" then
      repeat with w in windows
        repeat with t in tabs of w
          if (tty of focused terminal of t) is callerTty then
            set targetWindow to contents of w
          end if
        end repeat
      end repeat
    end if
    if targetWindow is missing value then set targetWindow to front window
    set previousTab to selected tab of targetWindow
    set cfg to new surface configuration
    set initial working directory of cfg to theDir
    set initial input of cfg to theInput & linefeed
    set newTab to new tab in targetWindow with configuration cfg
    set name override of newTab to theLabel
    select tab previousTab
    return id of newTab
  end tell
end run
OSA
}

cmd_stop() {
  local tab_id="${1:-}"
  [ -n "$tab_id" ] || usage
  osascript - "$tab_id" <<'OSA'
on run argv
  set tabId to item 1 of argv
  tell application "Ghostty"
    repeat with w in windows
      repeat with t in tabs of w
        if (id of t) is tabId then
          send key "c" modifiers "control" to focused terminal of t
          delay 1
          close tab t
          return "closed " & tabId
        end if
      end repeat
    end repeat
  end tell
  error "Tab not found: " & tabId
end run
OSA
}

case "${1:-}" in
  list) cmd_list ;;
  start) shift; cmd_start "$@" ;;
  stop) shift; cmd_stop "$@" ;;
  *) usage ;;
esac
