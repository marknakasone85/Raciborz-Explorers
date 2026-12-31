#!/bin/zsh
# The playground from seven places inside it -> shots/sheet_yard.jpg (places counted along the playground: playground.gd w())
cd "$(dirname "$0")/.."
tests/pics.sh yard "$(python3 -I - <<'P'
import math
c,t=math.cos(.576),math.sin(.576)
def W(u,v,h,turn,tilt): return "%.1f,%.1f,%.1f,%.0f,%.0f"%(-252.5+u*c-v*t,674.5+u*t+v*c,h,turn,tilt)
print(";".join([W(0,1,24,0,-89),W(-13.6,3.6,1.5,258-0,-7),W(3.7,-6.6,1.5,130,-6),W(12.6,4.6,1.5,45,-5),W(5.4,-14,2.2,150,-8),W(-1,6.9,1.6,330,-5),W(4.0,3.4,1.5,300,-3),W(-9.3,-6.2,1.5,215,-8)]))
P
)" ${@}
