#!/bin/zsh
# Walks the golden trail to every place in the town (no window), in small pieces, a few at a time, so that a busy Mac doesn't run out of time; EAST=1: the eastern map instead. RANGE="0 5": only some pieces of 15
cd "$(dirname "$0")/.."
M=${EAST:+east}; M=${M:-centre}; N=15
R=(${=RANGE:-0 14})
rm -f /tmp/roads_${M}_*(N)
for i in {$R[1]..$R[2]}; do
  (tests/game.pl 100 --headless --fixed-fps 60 --path . -- --test=roads --map=$M --part=$i/$N > /tmp/roads_${M}_$i 2>&1) &
  (( (i - R[1]) % 5 == 4 )) && wait
done
wait
cat /tmp/roads_${M}_* | grep -E "${1:-BAD|SNAG|stuck at|ERROR: out|gd:}" | grep -v 'RID'
echo "$M: $(cat /tmp/roads_${M}_* | grep -c '^ok') walks, $(grep -l 'RESULT ALL GOOD' /tmp/roads_${M}_* | wc -l | tr -d ' ') of $(( R[2] - R[1] + 1 )) pieces ALL GOOD"
