#!/bin/zsh
# Does it all load? Both maps, no window, side by side: about 10 s.
cd "$(dirname "$0")/.."
for m in centre east; do
  tests/game.pl 25 --headless --path . -- --test=tour --at="a,-6,44,0" --map=$m > /tmp/explorers_$m.txt 2>&1 &
done
wait
for m in centre east; do echo "== $m"; grep -v "RID alloc" /tmp/explorers_$m.txt | grep -E "ERROR|BAD|RESULT|TOWN|gd:" | head -${1:-14}; done
