#!/bin/zsh
# The playground and the puppets, all parts side by side (a minute and a bit): tests/play10.sh [parts]
cd "$(dirname "$0")/.."
p=(${@:-klasy tag rides turnips reach}); p=(${=p})
for q in $p; do tests/game.pl 200 --headless --fixed-fps 60 --path . -- --test=play10 --profile=t_10_$q --part=$q > /tmp/explorers_10_$q.txt 2>&1 & done; wait
for q in $p; do echo "== $q"; grep -E "^ok|BAD|SCRIPT|RESULT|out of time|at: .*res:" /tmp/explorers_10_$q.txt | grep -v RID | head -40; done
