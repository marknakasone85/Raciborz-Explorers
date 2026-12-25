#!/bin/zsh
# Pictures from anywhere, put together on a sheet: tests/pics.sh NAME "x,z,height,turn,tilt;..." [--map=east] [--hud] -> shots/sheet_NAME.jpg
cd "$(dirname "$0")/.."
n=0; at=""
for q in ${(s:;:)2}; do (( n++ )); at+="${at:+;}$1$n,$q"; done
tests/game.pl 60 --path . --resolution 1280x720 --position 3200,2200 -- --test=pics --at="$at" ${@:3} 2>&1 | grep -E 'RESULT|SCRIPT|BAD'
f=(); for i in {1..$n}; do f+=(shots/look_$1$i.jpg); done
/opt/anaconda3/bin/python3 -I - 2 900 shots/sheet_$1.jpg $f <<'P'
import sys
from PIL import Image
c,w,out=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]
ims=[Image.open(f) for f in sys.argv[4:]]
h=int(w*ims[0].height/ims[0].width)
s=Image.new('RGB',(c*w,((len(ims)+c-1)//c)*h))
for i,m in enumerate(ims): s.paste(m.resize((w,h)),((i%c)*w,(i//c)*h))
s.save(out,quality=88)
P
