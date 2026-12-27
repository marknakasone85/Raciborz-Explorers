#!/bin/zsh
# The heads, three at a time (about half a minute): tools/our_heads.sh /path/to/the/other/game/art/heads
cd "${0:h}/.."
G=${GODOT:-godot}
for set in "m1 m2 m3 m4 m5 o1 o2 o3 o4 g1 g2 a1" "g3 g4 b1 b2 b3 d1 d2 d3 y1 y2" "w1 w2 w3 w4 w5 w6 y3 y4 y5 y6"; do
	$G --headless --path . --script tools/our_heads.gd -- "$1" ${=set} 2>&1 | grep -E "corners|ERROR" &
done
wait
