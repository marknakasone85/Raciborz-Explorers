#!/bin/zsh
# The same places as always, for comparing before and after: tests/look9.sh NAME [--season=winter ...] -> shots/sheet_NAME.jpg
cd "$(dirname "$0")/.."
tests/pics.sh $1 "0,20,1.7,200,4;-20,-10,1.7,90,6;40,60,1.7,45,5;120,150,1.7,0,6;-150,120,1.7,120,5;-300,300,1.7,30,5" ${@:2}
