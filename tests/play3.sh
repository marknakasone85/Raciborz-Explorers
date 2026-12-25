#!/bin/zsh
# Step three, played with the real keys, every part side by side: about a minute. All must say ALL GOOD.
cd "$(dirname "$0")/.."
D="$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"
rm -f "$D"/profile_t_play3*.json(N)
run() { tests/game.pl 90 --headless --fixed-fps 60 --path . -- --test=play3 --profile=t_play3_$1 --part=$1 ${@:2} 2>&1 | grep -v 'RID alloc' | grep -E "ok  |BAD|RESULT|ERROR|stuck|gd:" > /tmp/play3_$1 }
P=(${=1:-zoo mushrooms maze photo strays hedgehogs bus})
for p in $P; do
  case $p in zoo|mushrooms|maze) run $p --map=east & ;; *) run $p & ;; esac
done
wait
for p in $P; do echo "== $p"; grep -vE "${2:-^nothing}" /tmp/play3_$p; done
