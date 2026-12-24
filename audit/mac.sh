#!/bin/bash
# Audit walk (evidence only): the real Mac app on the hosted runner, with menu bar.
set -u
OUT="$RUNNER_TEMP/shots"; mkdir -p "$OUT"
APP="$RUNNER_TEMP/ddmac/Build/Products/Debug/docs.app"
ui() { osascript -e "tell application \"System Events\" to $1" 2>&1; }
dark() { ui "tell appearance preferences to set dark mode to $1"; sleep 2; }
start() { pkill -x docs; sleep 1; open -n "$APP" --args -ApplePersistenceIgnoreState YES; sleep 5; ui 'set frontmost of process "docs" to true'; sleep 1; }
shot() { sleep 1; screencapture -x "$OUT/mac-$1.png"; echo "shot $1"; }
enter() { [ -n "$1" ] && ui "keystroke \"$1\""; sleep 1; ui 'key code 36'; sleep 1; }
focus() { ui 'key code 48' >/dev/null; sleep 1; }
for mode in light dark; do
  [ $mode = dark ] && dark true || dark false
  start; shot $mode-1-start
  focus; shot $mode-2-after-tab
  start; focus; enter ""; shot $mode-3-error-empty
  start; focus; enter "http://hub.example.org"; shot $mode-4-error-http
  start; focus; enter "hub.example.org"; shot $mode-6-ok
done
dark false; start
{
  echo "menu bar: $(ui 'get name of every menu bar item of menu bar 1 of process "docs"')"
  for m in Ablage File Bearbeiten Edit Darstellung View Fenster Window Hilfe Help docs; do
    echo "menu $m: $(ui "get name of every menu item of menu 1 of menu bar item \"$m\" of menu bar 1 of process \"docs\"")"
  done
  echo "window at start: $(ui 'get {position, size} of window 1 of process "docs"')"
  ui 'set size of window 1 of process "docs" to {200, 150}' >/dev/null; sleep 1
  echo "window after shrinking to 200x150: $(ui 'get size of window 1 of process "docs"')"
  shot light-narrow
  ui 'keystroke "n" using command down' >/dev/null; sleep 2
  echo "windows after cmd-n: $(ui 'count windows of process "docs"')"
  shot light-second-window
} > "$OUT/mac-menus.txt"
cat "$OUT/mac-menus.txt"
pkill -x docs
exit 0
