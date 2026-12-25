#!/bin/zsh
# Step six: the museum, the observatory, the bison farm, the restaurant, fishing, the ranch; side by side (N=8). All must say ALL GOOD.
cd "$(dirname "$0")/.."
D="$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"
rm -f "${D:?}"/profile_t_play6_*.json(N)
run() { tests/game.pl 115 --headless --fixed-fps 60 --path . -- --test=play6 --profile=t_play6_$1 --part=$1 ${@:2} 2>&1 | grep -v 'RID alloc' | grep -E "ok  |BAD|RESULT|ERROR|stuck|gd:" > /tmp/play6_$1 }
P=(${=1:-solve quakes restaurant museum geo bison fishy market cats lake street friends ranch}); i=0
for p in $P; do
  case $p in bison|lake|ranch) run $p --map=east & ;; *) run $p & ;; esac
  (( ++i % ${N:-4} == 0 )) && wait
done
wait
for p in $P; do echo "== $p"; grep -vE "${2:-^nothing}" /tmp/play6_$p | awk '!seen[$0]++' | head -${MOST:-40}; done
