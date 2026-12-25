extends RefCounted
## Real chess (all the rules: castling, en passant, promotion, check, mate, stalemate), and Pan Bolek, who's terrible at it on purpose. No scene, no pictures: chess_game.gd shows it. tests/chess.gd counts its moves
## against the numbers everybody's program gets.
## A square is 0 to 63, a1 = 0, h1 = 7, a8 = 56. A piece: 1 pawn, 2 knight, 3 bishop, 4 rook, 5 queen, 6 king; below nought it's black. The child is white.

const WORTH := [0, 1, 3, 3, 5, 9, 100]
var b := PackedInt32Array()
var turn := 1
var castle := [true, true, true, true]        # white short, white long, black short, black long
var passing := -1                              # the square behind a pawn that's just gone two


func _init() -> void:
	b.resize(64)
	for i in 8:
		b[i] = [4, 2, 3, 5, 6, 3, 2, 4][i]
		b[8 + i] = 1
		b[48 + i] = -1
		b[56 + i] = -b[i]


func copy() -> RefCounted:
	var o: RefCounted = (get_script() as GDScript).new()
	o.b = b.duplicate()
	o.turn = turn
	o.castle = castle.duplicate()
	o.passing = passing
	return o


## A position written the usual way (for the test)
func set_fen(f: String) -> void:
	b.fill(0)
	var p := f.split(" ")
	var r := 7
	var c := 0
	for ch in p[0]:
		if ch == "/":
			r -= 1
			c = 0
		elif ch.is_valid_int():
			c += int(ch)
		else:
			b[r * 8 + c] = (" PNBRQK".find(ch.to_upper())) * (1 if ch == ch.to_upper() else -1)
			c += 1
	turn = 1 if p[1] == "w" else -1
	castle = ["K" in p[2], "Q" in p[2], "k" in p[2], "q" in p[2]]
	passing = -1 if p[3] == "-" else (int(p[3][1]) - 1) * 8 + "abcdefgh".find(p[3][0])


const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
const LEAPS := [Vector2i(1, 2), Vector2i(2, 1), Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(1, -2), Vector2i(2, -1), Vector2i(-1, -2), Vector2i(-2, -1)]


## Can `side` take on this square?
func hits(s: int, side: int) -> bool:
	var c := s % 8
	var r := s / 8
	for l: Vector2i in LEAPS:
		var x := c + l.x
		var y := r + l.y
		if x >= 0 and x < 8 and y >= 0 and y < 8 and b[y * 8 + x] == 2 * side:
			return true
	for i in 8:
		var d: Vector2i = DIRS[i]
		var x := c + d.x
		var y := r + d.y
		var n := 1
		while x >= 0 and x < 8 and y >= 0 and y < 8:
			var q := b[y * 8 + x] * side
			if q != 0:
				if q == 5 or (q == 4 and i < 4) or (q == 3 and i >= 4) or (q == 6 and n == 1) or (q == 1 and n == 1 and d.x != 0 and d.y == -side):
					return true
				break
			x += d.x
			y += d.y
			n += 1
	return false


func king(side: int) -> int:
	return b.find(6 * side)


func checked(side: int) -> bool:
	return hits(king(side), -side)


## Every move `turn` may make: [from, to] or [from, to, what the pawn becomes]
func moves(only := -1) -> Array:
	var out: Array = []
	for m: Array in _all(only):
		var o := copy()
		o.play(m)
		if not o.checked(turn):
			out.append(m)
	return out


func _all(only: int) -> Array:
	var out: Array = []
	for s in 64:
		var p := b[s] * turn
		if p <= 0 or (only >= 0 and s != only):
			continue
		var c := s % 8
		var r := s / 8
		match p:
			1:
				var on := s + 8 * turn
				var far := r == (6 if turn == 1 else 1)
				if b[on] == 0:
					_pawn(out, s, on, far)
					if r == (1 if turn == 1 else 6) and b[on + 8 * turn] == 0:
						out.append([s, on + 8 * turn])
				for dx: int in [-1, 1]:
					if c + dx >= 0 and c + dx < 8 and (b[on + dx] * turn < 0 or on + dx == passing):
						_pawn(out, s, on + dx, far)
			2:
				for l: Vector2i in LEAPS:
					_step(out, s, c + l.x, r + l.y)
			6:
				for d: Vector2i in DIRS:
					_step(out, s, c + d.x, r + d.y)
				var k := 0 if turn == 1 else 2
				if s == (4 if turn == 1 else 60) and not hits(s, -turn):
					if castle[k] and b[s + 1] == 0 and b[s + 2] == 0 and b[s + 3] == 4 * turn and not hits(s + 1, -turn) and not hits(s + 2, -turn):
						out.append([s, s + 2])
					if castle[k + 1] and b[s - 1] == 0 and b[s - 2] == 0 and b[s - 3] == 0 and b[s - 4] == 4 * turn and not hits(s - 1, -turn) and not hits(s - 2, -turn):
						out.append([s, s - 2])
			_:
				for i in range(0 if p != 3 else 4, 8 if p != 4 else 4):
					var x: int = c + DIRS[i].x
					var y: int = r + DIRS[i].y
					while _step(out, s, x, y):
						x += DIRS[i].x
						y += DIRS[i].y
	return out


func _pawn(out: Array, s: int, to: int, last: bool) -> void:
	if last:
		for q: int in [5, 4, 3, 2]:
			out.append([s, to, q])
	else:
		out.append([s, to])


## True if it may go on beyond this square
func _step(out: Array, s: int, x: int, y: int) -> bool:
	if x < 0 or x > 7 or y < 0 or y > 7 or b[y * 8 + x] * turn > 0:
		return false
	out.append([s, y * 8 + x])
	return b[y * 8 + x] == 0


## Makes the move; says what was taken (0 for nothing)
func play(m: Array) -> int:
	var p := b[m[0]]
	var took := b[m[1]]
	b[m[0]] = 0
	b[m[1]] = p if m.size() < 3 else int(m[2]) * turn
	if absi(p) == 1 and m[1] == passing:
		took = b[m[1] - 8 * turn]
		b[m[1] - 8 * turn] = 0
	if absi(p) == 6 and absi(m[1] - m[0]) == 2:
		var short: bool = m[1] > m[0]
		b[m[1] + (1 if short else -2)] = 0
		b[m[1] + (-1 if short else 1)] = 4 * turn
	for q: Array in [[7, 0], [0, 1], [63, 2], [56, 3]]:
		if m[0] == q[0] or m[1] == q[0]:
			castle[q[1]] = false
	if absi(p) == 6:
		castle[0 if turn == 1 else 2] = false
		castle[1 if turn == 1 else 3] = false
	passing = (int(m[0]) + int(m[1])) / 2 if absi(p) == 1 and absi(m[1] - m[0]) == 16 else -1
	turn = -turn
	return took


## "": go on; "mate": whoever's turn it is has lost; "draw"
func over() -> String:
	if not moves().is_empty():
		var men := 0
		for q in b:
			men += int(q != 0 and absi(q) != 6) * (10 if absi(q) in [1, 4, 5] else 1)
		return "draw" if men < 2 else ""
	return "mate" if checked(turn) else "draw"


func worth(side: int) -> int:
	var n := 0
	for q in b:
		if q * side > 0 and absi(q) != 6:
			n += WORTH[absi(q)]
	return n


## The best thing `turn` could take now, less what it would cost: the worth of the biggest present on the board
func present() -> int:
	var best := 0
	for m: Array in moves():
		var t := absi(b[m[1]])
		if t > 0:
			var gain: int = WORTH[t]
			var o := copy()
			o.play(m)
			if o.hits(m[1], -turn):
				gain -= WORTH[absi(b[m[0]])]
			best = maxi(best, gain)
	return best


## What Pan Bolek does (he's black). level 0: gives his pieces away; 1: often; 2: now and then, and otherwise takes what he can. He never mates: "that would be rude".
## Returns [move, how big a present it is]
func bolek(level: int, g: RandomNumberGenerator) -> Array:
	var all: Array = []
	for m: Array in moves():
		var o := copy()
		o.play(m)
		if o.over() == "mate":
			continue
		var took: int = WORTH[absi(b[m[1]])] if b[m[1]] != 0 else 0
		all.append([m, o.present(), took])
	if all.is_empty():
		all = moves().map(func(m: Array) -> Array: return [m, 0, 0])
	var silly: bool = g.randf() < [0.62, 0.38, 0.20][level]
	if silly:
		var gifts: Array = all.filter(func(q: Array) -> bool: return q[1] >= 1 and q[2] == 0)
		if not gifts.is_empty():
			gifts.sort_custom(func(x: Array, y: Array) -> bool: return x[1] > y[1])
			var q: Array = gifts[mini(g.randi() % 3, gifts.size() - 1)]
			return [q[0], q[1]]
	var greedy: bool = g.randf() < [0.10, 0.45, 0.95][level]
	if greedy:
		all.sort_custom(func(x: Array, y: Array) -> bool: return x[2] - x[1] > y[2] - y[1])
		var q: Array = all[0] if all[0][2] - all[0][1] > 0 else all[g.randi() % mini(4, all.size())]
		return [q[0], q[1]]
	var calm: Array = all.filter(func(q: Array) -> bool: return q[2] == 0)
	var q: Array = (calm if not calm.is_empty() else all)[g.randi() % (calm.size() if not calm.is_empty() else all.size())]
	return [q[0], q[1]]


## A good move for whoever asks for help: mate if there is one, else the best present, else something safe towards the middle
func hint() -> Array:
	var best: Array = []
	var top := -1e9
	for m: Array in moves():
		var o := copy()
		var took: int = o.play(m)
		var v: float = 3.0 * WORTH[absi(took)] - 3.0 * o.present()
		var end: String = o.over()
		if end == "mate":
			return m
		if end == "draw":
			v -= 50.0
		if o.checked(o.turn):
			v += 0.6
		var c := Vector2(m[1] % 8 - 3.5, m[1] / 8 - 3.5).length() - Vector2(m[0] % 8 - 3.5, m[0] / 8 - 3.5).length()
		v -= c * (0.12 if absi(b[m[0]]) != 6 else -0.05)
		if absi(b[m[0]]) == 1:
			v += 0.08 * (m[1] / 8)
		var k: int = o.king(-turn)                          # (towards the end: closer to his king)
		v -= 0.03 * Vector2(m[1] % 8 - k % 8, m[1] / 8 - k / 8).length()
		if v > top:
			top = v
			best = m
	return best
