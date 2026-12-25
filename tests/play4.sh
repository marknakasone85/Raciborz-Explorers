#!/bin/zsh
# Step four, the pools, with the real keys, every part side by side. All must say ALL GOOD.
cd "$(dirname "$0")/.."
D="$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"
rm -f "$D"/profile_t_play4_*.json(N)
run() { tests/game.pl 110 --headless --fixed-fps 60 --path . -- --test=play4 --profile=t_play4_$1 --part=$1 2>&1 | grep -v 'RID alloc' | grep -E "ok  |BAD|RESULT|ERROR|stuck|splash|not in|gd:" > /tmp/play4_$1 }
P=(${=1:-slides swim surf pads edges visit how})
for p in $P; do run $p & done
wait
for p in $P; do echo "== $p"; grep -vE "${2:-^nothing}" /tmp/play4_$p; done
