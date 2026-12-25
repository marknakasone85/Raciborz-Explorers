#!/bin/zsh
# Watch the robot play the pools, in a window, at normal speed (asked): tests/watch.sh [parts]; TEST=play5 for the science centre, the dam and the dinner. It doesn't take the mouse. Close the window to go on to the next part.
cd "$(dirname "$0")/.."
for p in ${=1:-visit slides swim surf pads}; do
  E=(); [[ $p == (dam|ride|bison|lake|ranch|*_e) ]] && E=(--map=east)
  tests/game.pl 400 --path . --resolution 1440x810 -- --test=${TEST:-play4} $E --watch --profile=t_watch --part=${p%_e} 2>&1 | grep -E "ok  |BAD|RESULT|stuck|ERROR: out" > /tmp/watch_$p
done
