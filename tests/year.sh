#!/bin/zsh
# The whole year: every feast played from the morning to the end, side by side (N=4). All must say ALL GOOD.
cd "$(dirname "$0")/.."
D="$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"
rm -f "${D:?}"/profile_t_year_*.json(N)
run() { tests/game.pl 115 --headless --fixed-fps 60 --path . -- --test=playyear --profile=t_year_$1 --part=${1%_e} ${@:2} 2>&1 | grep -v 'RID alloc' | grep -E "ok  |BAD|RESULT|ERROR|stuck|gd:" > /tmp/year_$1 }
P=(${=1:-calendar puzzles money bench grandma doughnuts marzanna easter horses horses_e ice_e flag mother children midsummer herbs harvest saints freedom wax miners nicholas eve newyear parade}); i=0
for p in $P; do
  case $p in *_e) run $p --map=east & ;; *) run $p & ;; esac
  (( ++i % ${N:-4} == 0 )) && wait
done
wait
for p in $P; do echo "== $p"; grep -vE "${2:-^nothing}" /tmp/year_$p | awk '!seen[$0]++' | head -${MOST:-30}; done
