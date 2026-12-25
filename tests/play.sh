#!/bin/zsh
# A child plays all there is (no window), everything side by side: about a minute. Every part must say ALL GOOD.
cd "$(dirname "$0")/.."
D="$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"
rm -f "$D"/profile_t_play*.json(N)
F="ok  |BAD|RESULT|ERROR|stuck|gd:"
run() { tests/game.pl 58 --headless --fixed-fps 60 --path . -- "$@" 2>&1 | grep -v 'RID alloc' | grep -E "$F" }
(run --test=play --profile=t_play > /tmp/play_1; run --test=play --profile=t_play --again >> /tmp/play_1) &
for p in music chess bread2 bread3 bike; do run --test=play2 --profile=t_play2_$p --part=$p > /tmp/play_$p & done
wait
for p in 1 music chess bread2 bread3 bike; do echo "== $p"; grep -vE "${1:-^nothing}" /tmp/play_$p; done
tests/play3.sh "" "$1"
