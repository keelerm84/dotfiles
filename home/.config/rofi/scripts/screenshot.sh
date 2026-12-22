#!/usr/bin/env bash
# Screenshot menu: pick what to capture and where it goes.
set -euo pipefail

dir="$HOME/Pictures/screenshots"
file="$dir/$(date +%Y-%m-%d-%H%M%S).png"
mkdir -p "$dir"

options=(
  "Region → clipboard"
  "Window → clipboard"
  "Whole screen → clipboard"
  "Region → file"
  "Region → annotate in swappy"
  "Whole screen in 5 seconds → clipboard"
)

choice=$(printf '%s\n' "${options[@]}" |
  rofi -dmenu -i -p shot -no-custom -no-show-icons -theme-str 'listview { lines: 6; }') || exit 0

# Let rofi's window close before grabbing the screen.
sleep 0.2

# Visible windows on every output, in slurp's "x,y wxh" form.
windows() {
  swaymsg -t get_tree | python3 -c '
import json, sys
def walk(n):
    if n.get("pid") and n.get("visible"):
        r = n["rect"]; print("%d,%d %dx%d" % (r["x"], r["y"], r["width"], r["height"]))
    for c in n.get("nodes", []) + n.get("floating_nodes", []):
        walk(c)
walk(json.load(sys.stdin))'
}

focused_output() {
  swaymsg -t get_outputs | python3 -c '
import json, sys
print(next(o["name"] for o in json.load(sys.stdin) if o["focused"]))'
}

case "$choice" in
  "Region → clipboard")       grim -g "$(slurp)" - | wl-copy ;;
  "Window → clipboard")       grim -g "$(windows | slurp -r)" - | wl-copy ;;
  "Whole screen → clipboard") grim -o "$(focused_output)" - | wl-copy ;;
  "Region → file")
    grim -g "$(slurp)" "$file"
    notify-send -i "$file" "Screenshot saved" "${file/#$HOME/\~}" ;;
  "Region → annotate in swappy") grim -g "$(slurp)" - | swappy -f - ;;
  "Whole screen in 5 seconds → clipboard")
    notify-send -t 2000 "Screenshot in 5 seconds"
    sleep 5
    grim -o "$(focused_output)" - | wl-copy ;;
esac
