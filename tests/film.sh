#!/bin/zsh
# Films the game, square (1920x1920), with its own sounds but without its music: tests/film.sh <folder> <name> "shot,shot" [--map=east]   -> <folder>/<name>.avi and .log (which shot is where)
#   tests/film.sh peek "shot,shot" [--map=east]   one still of each instead -> shots/sheet_film.jpg         the shots: tests/film.gd
cd "$(dirname "$0")/.."
if [[ $1 == peek ]]; then
  rm -f shots/film_*.jpg(N)
  tests/game.pl 200 --path . --resolution 1280x720 --position 3200,2200 -- --test=${WHO:-film} --peek --film=$2 ${@:3} --profile=t_film_$$ 2>&1 | grep -E "SCRIPT|gd:|RESULT|ERROR: out"
  /opt/anaconda3/bin/python3 -I - <<'P'
import glob
from PIL import Image, ImageDraw
l=sorted(glob.glob('shots/film_*.jpg')); s=Image.new('RGB',(3*533,300*((len(l)+2)//3)))
for i,f in enumerate(l):
    x=Image.open(f).resize((533,300)); ImageDraw.Draw(x).text((8,6),f[11:-4],fill='yellow'); s.paste(x,((i%3)*533,(i//3)*300))
s.save('shots/sheet_film.jpg',quality=86); print(len(l))
P
else
  # Godot films in the size that's written in project.godot: so from a copy of the game (made anew each time; on this Mac's disk a copy costs nothing) with SIZE in it
  [[ $1 == /* ]] || { echo "the folder with its whole path, please"; exit 1; }
  rm -f "$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers/profile_t_${WHO:-film}_$2.json"(N)
  mkdir -p "$1"; F="${TMPDIR:-/tmp}/explorers_film_$2"; rm -rf "${F:?}"; mkdir -p "$F"
  for x in $(git ls-files | cut -d/ -f1 | sort -u) .godot; do [[ -e $x ]] && cp -Rc "$x" "$F/"; done
  for x in $(git ls-files -o --exclude-standard); do mkdir -p "$F/${x:h}"; cp -c "$x" "$F/$x"; done
  S=${SIZE:-1920x1920}; sed -i '' "s/^window\/size\/viewport_width=.*/window\/size\/viewport_width=${S%x*}/; s/^window\/size\/viewport_height=.*/window\/size\/viewport_height=${S#*x}/" "$F/project.godot"
  printf '\n[editor]\n\nmovie_writer/mjpeg_quality=0.94\nmovie_writer/video_quality=0.94\n' >> "$F/project.godot"
  godot --path "$F" --resolution $S --position 3200,2200 --fixed-fps 30 --write-movie "$1/$2.avi" -- --test=${WHO:-film} --sound --film=$3 ${@:4} --profile=t_${WHO:-film}_$2 > "$1/$2.log" 2>&1
  grep -E "FILM|SCRIPT|RESULT" "$1/$2.log"; rm -rf "${F:?}"
fi
