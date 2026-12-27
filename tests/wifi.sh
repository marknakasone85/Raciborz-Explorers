#!/bin/zsh
# Several copies of the game on this computer, playing together (no windows, about a minute). Must say ALL GOOD.
#   1. a friend finds the town in the list, sees the host, shares their day, waves, rides, plays ping-pong, leaves, comes back  2. four at once  3. a wrong code is turned away  4. the first again on a bad Wi-Fi (6% lost, 90 ms late)
cd "$(dirname "$0")/.."
OUT="${TMPDIR:-/tmp}/explorers-wifi"; mkdir -p "$OUT"; rm -f "$OUT"/*.log(N)
B=$((27000 + (RANDOM % 80) * 20))
run() { local log="$OUT/w_$1.log"; shift; perl -e 'alarm 130; exec @ARGV' godot --headless --max-fps 60 --path . -- --test=together_test "$@" > "$log" 2>&1; }
one() {
  run 1host --host --port=$B --disc-port=$((B+1)) --query-port=$((B+2)) --profile=t_host --name=Boss & local h=$!
  sleep 4
  run 1friend --join=find --port=$B --disc-port=$((B+1)) --query-port=$((B+2)) --profile=t_pal --name=Pal
  wait $h
  run 1host2 --host --again --port=$B --disc-port=$((B+1)) --query-port=$((B+2)) --profile=t_host --name=Boss & h=$!
  sleep 4
  run 1again --join=127.0.0.1 --again --port=$B --profile=t_pal --name=Pal
  wait $h
}
four() {
  run 4host --host --port=$((B+5)) --friends=3 --profile=t_host4 --name=Boss & local h=$!
  sleep 4
  for i in 1 2 3; do run 4friend$i --join=127.0.0.1 --port=$((B+5)) --friends=3 --profile=t_f$i --name=F$i & done
  wait
}
code() {
  run 0host --host --code=1234 --port=$((B+9)) --profile=t_hostc --name=Boss &
  sleep 4
  run 0wrong --join=127.0.0.1 --code=9999 --port=$((B+9)) --profile=t_wrong --name=Guess &
  for i in {1..80}; do grep -q "Wrong code\|TOWN ready" "$OUT/w_0wrong.log" 2>/dev/null && break; sleep 0.5; done; sleep 1; pkill -f -- "--port=$((B+9)) "; wait 2>/dev/null
}
bad() {
  python3 -I tests/badwifi.py $((B+13)) $((B+12)) ${LOSS:-6} ${LATE:-90} 0 0 135 > "$OUT/proxy.log" 2>&1 & local p=$!
  run 1badhost --host --port=$((B+12)) --profile=t_hostb --name=Boss & local h=$!
  sleep 4
  run 1badfriend --join=127.0.0.1 --port=$((B+13)) --profile=t_palb --name=Pal
  wait $h; kill $p 2>/dev/null          # (the bad link lives longer than they may: at 90 s a long match outlived it, 27 December 2026)
}
if [[ -n $1 ]]; then $1; else one & four & code & bad & wait; fi
rm -f "$HOME/Library/Application Support/Godot/app_userdata/Racibórz Explorers"/profile_t_*.json(N)
grep -hE "^(BAD |RESULT|FOUND|SCORE)|SCRIPT ERROR|Parse Error|ERROR: out" "$OUT"/w_[14]*.log
[[ -n $1 ]] && { grep -hE "^ok" "$OUT"/w_*.log; exit; }
grep -q "Wrong code" "$OUT/w_0wrong.log" && ! grep -q "TOWN ready" "$OUT/w_0wrong.log" && echo "ok   a wrong code is turned away" || { echo "BAD  the wrong code"; exit 1; }
good=$(grep -hE "^RESULT .*: 0 BAD" "$OUT"/w_[14]*.log | wc -l)
[[ $good -eq 10 ]] && ! grep -qE "SCRIPT ERROR" "$OUT"/w_*.log && echo "ALL GOOD" || { echo "SOMETHING IS WRONG ($good of 10 finished clean)"; exit 1; }
