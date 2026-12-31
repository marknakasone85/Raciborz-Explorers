#!/bin/zsh
# Everything, five at a time without a pause in between (N=5; more is only slower: every copy keeps a processor busy): one line for each, and what's wrong.  tests/all.sh [part of a name]   All must say ALL GOOD.
cd "$(dirname "$0")/.."
D="$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"
rm -f "${D:?}"/profile_t_*.json(N)
O=/tmp/explorers_all; mkdir -p $O
while [[ -f $O/busy ]] && kill -0 "$(<$O/busy)" 2>/dev/null; do sleep 1; done          # (one round at a time: they share their notes)
echo $$ > $O/busy; trap "rm -f $O/busy" EXIT
rm -f $O/*.txt(N) $O/_*.out(N)
{
  for m in centre east north south; do echo "load_$m|--test=tour --at=a,-6,44,0 --map=$m"; done
  for p in zoo mushrooms maze; do echo "3_$p|--test=play3 --part=$p --map=east"; done
  for p in photo strays hedgehogs bus; do echo "3_$p|--test=play3 --part=$p"; done
  echo "hair|--test=hair"
  for p in slides swim surf pads visit how; do echo "4_$p|--test=play4 --part=$p"; done; for p in big lanes rec; do echo "4_edges_$p|--test=play4 --part=edges --of=$p"; done
  for p in sowa made lights birds party makao; do echo "5_$p|--test=play5 --part=$p"; done; for i in 1 2 3; do echo "5_flood$i|--test=play5 --part=flood --of=$i"; done
  for p in dam ride; do echo "5_$p|--test=play5 --part=$p --map=east"; done
  for p in solve quakes restaurant museum geo fishy market cats street friends; do echo "6_$p|--test=play6 --part=$p"; done
  for p in bison lake ranch; do echo "6_$p|--test=play6 --part=$p --map=east"; done
  for p in calendar puzzles money bench grandma doughnuts marzanna easter horses flag mother children midsummer herbs harvest saints freedom wax miners nicholas eve newyear parade; do echo "y_$p|--test=playyear --part=$p"; done
  for p in horses ice; do echo "y_${p}_e|--test=playyear --part=$p --map=east"; done
  for p in boards pong dough catch_ clothes cold market swaps makers drive give_way; do echo "8_$p|--test=play8 --part=$p"; done
  for p in facts notes words dance quiz homes signs plot aloft; do echo "9_$p|--test=play9 --part=$p"; done
  for p in klasy tag rides turnips reach; do echo "10_$p|--test=play10 --part=$p"; done
  for p in hide oak train slack handcar tower lines; do echo "13_$p|--test=play13 --map=north --part=$p"; done; echo "13_trip|--test=play13 --part=trip"; echo "away_n|--test=away --map=north"
  for p in tower bricks rub ring; do echo "14_$p|--test=play14 --part=$p"; done; for p in dama dama2 dama3 clock climb lost places; do echo "14_$p|--test=play14 --map=south --part=$p"; done; echo "14_trip|--test=play14 --part=trip"; echo "away_s|--test=away --map=south"; echo "14_across|--test=runside --map=east --part=across"
  for p in days map places; do echo "16_$p|--test=play16 --part=$p"; done; for i in 0 1 2 3; do echo "16_wishes$i|--test=play16 --part=wishes --of=$i"; done; echo "16_points|--test=play16 --part=points"
  for p in winter dive water tube puddles; do echo "15_$p|--test=play15 --part=$p"; done
  for p in crane glass bridge finds ways; do echo "12_$p|--test=play12 --part=$p"; done
  for p in begin end empty home; do echo "11_$p|--test=story --story --part=$p"; done
  echo "9_signs_e|--test=play9 --part=signs --map=east"
  for p in music chess bike bread2 bread3; do echo "2_$p|--test=play2 --part=$p"; done
  echo "first|--test=play"
  echo "spots|--test=spots"; echo "away|--test=away"; echo "away_e|--test=away --map=east"; echo "busaway|--test=busaway"
  for m in centre east north south; do for t in beside ideas; do echo "${t}_$m|--test=$t --map=$m"; done; done; for m in centre east; do for t in sense; do echo "${t}_$m|--test=$t --map=$m"; done; done
  if [[ -n $ROADS ]]; then          # (ROADS=1: on foot from the Rynek to everybody and everything there is; ten minutes more)
    for i in {0..15}; do echo "r_$i|--test=roads --part=$i/16"; done; for i in {0..4}; do echo "r_e_$i|--test=roads --map=east --part=$i/5"; done; for i in 0 1 2; do echo "r_n_$i|--test=roads --map=north --part=$i/3"; done; echo "r_s|--test=roads --map=south --part=0/1"
  fi
  for p in heniek maria zbyszek; do echo "w_$p|--test=roads --only=$p"; done; echo "w_obs|--test=roads --only=The_obs"
  for p in zenek grzegorz stop: The_ranch; do echo "w_e_$p|--test=roads --map=east --only=$p"; done
} | grep -E -- "${1:-.}" | grep -vE -- "${SKIP:-^NONE}" > $O/jobs.lst
one() {
  local n=${1%%|*} a=(${=1#*|}) o=/tmp/explorers_all
  a=(${a//_obs/ obs}); a=(${a//The_ranch/The ranch})
  local ff=(--fixed-fps 60); [[ $n == load_* ]] && ff=()
  tests/game.pl ${LIMIT:-$(sysctl -n vm.loadavg | awk '{print ($2 > 15) ? 580 : 280}')} --headless $ff --path . -- $a --profile=t_$n > $o/$n.txt 2>&1
  if [[ $n == first ]]; then tests/game.pl ${LIMIT:-$(sysctl -n vm.loadavg | awk '{print ($2 > 15) ? 580 : 280}')} --headless $ff --path . -- $a --again --profile=t_$n >> $o/$n.txt 2>&1; fi
  local bad=$(grep -vE 'RID|stuck 0 times' $o/$n.txt | grep -E "BAD|SCRIPT ERROR|out of time|PROBLEM|Parse|stuck" | sort -u | head -12)
  if [[ -z $bad ]] && grep -q "RESULT ALL GOOD" $o/$n.txt; then echo "good $n"; else echo "---- $n\n${bad:-no result: $(tail -2 $o/$n.txt)}"; fi
}
typeset -a run; run=(${(f)"$(<$O/jobs.lst)"})
many() { local n=${N:-5}; pgrep -f "^/Applications/.*(War Front|Racib|Explorers|Apocalypse|Siren)" > /dev/null && (( n > 2 )) && n=2; local o=$(( $(pgrep -x "Godot|godot" | wc -l) - $(pgrep -f "^godot .*profile=t_" | wc -l) )); (( o > 0 )) && (( n = n > 6 - o ? (6 - o > 1 ? 6 - o : 1) : n )); echo $n; }          # (somebody's playing on this computer: only two at once; other games being tested here, too: no more than six copies in all)
for j in $run; do
  while (( ${#jobstates[(R)running*]} >= $(many) )); do sleep 1; done
  one "$j" > $O/_${j%%|*}.out 2>&1 &
done
wait
cat $O/_*.out | grep -v '^good'; echo "$(cat $O/_*.out | grep -c '^good') of ${#run} good"
rm -f $O/_*.out(N)
