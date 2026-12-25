#!/bin/zsh
# Step five, the science centre and the reservoir, a few parts at a time (N=4). All must say ALL GOOD.
cd "$(dirname "$0")/.."
D="$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"
rm -f "$D"/profile_t_play5_*.json(N)
run() { tests/game.pl 115 --headless --fixed-fps 60 --path . -- --test=play5 --profile=t_play5_$1 --part=$1 ${@:2} 2>&1 | grep -v 'RID alloc' | grep -E "ok  |BAD|RESULT|ERROR|stuck|gd:" > /tmp/play5_$1 }
P=(${=1:-sowa made lights flood birds party makao dam ride}); i=0
for p in $P; do
  case $p in dam|ride) run $p --map=east & ;; *) run $p & ;; esac
  (( ++i % ${N:-4} == 0 )) && wait
done
wait
for p in $P; do echo "== $p"; grep -vE "${2:-^nothing}" /tmp/play5_$p | awk '!seen[$0]++' | head -${MOST:-40}; done
