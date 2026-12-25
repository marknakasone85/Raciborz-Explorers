extends "res://scripts/puzzle.gd"
## Buckets for the bison (asked: problem solving): measure out exactly so much water with buckets that have no marks. Click one bucket and then another: it's poured until the one's empty or the other's full.
## Level 2: buckets of 5 and 3, with a tap and a drain. Level 3: 8, 5 and 3, and not a drop more than what's in there: share it out in half.

const SETS := {2: [[[5, 3], [0, 0], 4], [[7, 4], [0, 0], 6]], 3: [[[8, 5, 3], [8, 0, 0], 4]]}
var size_: Array = []
var has_: Array = []
var goal := 4
var hand := -1
var moves := 0
var round_ := 0
var shown: Array = []
var _done_t := -1.0


func fresh() -> void:
	id = "grzegorz"
	level = maxi(2, level)
	round_ = 0
	_begin()


func again() -> void:
	_begin()


func _begin() -> void:
	var s: Array = SETS[level][round_]
	size_ = s[0]
	has_ = s[1].duplicate()
	shown = has_.map(func(v: int) -> float: return float(v))
	goal = s[2]
	hand = -1
	moves = 0
	_done_t = -1.0
	task = ["The calf needs exactly %d litres. Pour from bucket to bucket!" % goal, "Cielę potrzebuje dokładnie %d %s. Przelewaj z wiadra do wiadra!" % [goal, "litry" if goal < 5 else "litrów"]] if level == 2 else ["No tap here! Share the 8 litres in half: 4 and 4.", "Tu nie ma kranu! Podziel 8 litrów po równo: 4 i 4."]


func tap_too() -> bool:
	return level == 2


## from, to: a bucket, or -1 the tap (as from) and the drain (as to)
func pour(from: int, to: int) -> void:
	if from == to or _done_t >= 0.0:
		return
	if from < 0:
		has_[to] = size_[to]
	elif to < 0:
		has_[from] = 0
	else:
		var n := mini(has_[from], size_[to] - has_[to])
		has_[from] -= n
		has_[to] += n
	moves += 1
	Sfx.near("splash", -10.0)
	if (level == 2 and goal in has_) or (level == 3 and has_[0] == 4 and has_[1] == 4):
		_done_t = 1.3
		Sfx.near("coin")


func _spot(i: int) -> Vector2:
	var n := size_.size()
	return Vector2(wide * 0.5 + (i - (n - 1) * 0.5) * 230, 470)


func click(p: Vector2, _right: bool) -> void:
	if tap_too() and Vector2(110, 200).distance_to(p) < 80.0:
		hand = -2 if hand != -2 else -1
		Sfx.near("tick")
		return
	if tap_too() and Vector2(wide - 110, 470).distance_to(p) < 80.0:
		if hand >= 0:
			pour(hand, -1)
		hand = -1
		return
	for i in size_.size():
		if Rect2(_spot(i) - Vector2(95, 250), Vector2(190, 300)).has_point(p):
			if hand == -2:
				pour(-1, i)
				hand = -1
			elif hand >= 0 and hand != i:
				pour(hand, i)
				hand = -1
			else:
				hand = i if hand != i else -1
				Sfx.near("tick")
			return


## The shortest way from here: the next move, [from, to]
func way() -> Array:
	var todo: Array = [[has_.duplicate(), []]]
	var seen := {str(has_): true}
	while not todo.is_empty():
		var q: Array = todo.pop_front()
		var h: Array = q[0]
		if (level == 2 and goal in h) or (level == 3 and h[0] == 4 and h[1] == 4):
			return q[1]
		var n := h.size()
		for from in range(-1 if tap_too() else 0, n):
			for to in range(-1 if tap_too() else 0, n):
				if from == to:
					continue
				var k := h.duplicate()
				if from < 0:
					k[to] = size_[to]
				elif to < 0:
					k[from] = 0
				else:
					var m := mini(k[from], size_[to] - k[to])
					k[from] -= m
					k[to] += m
				if not seen.has(str(k)):
					seen[str(k)] = true
					todo.append([k, q[1] + [[from, to]]])
	return []


func tip() -> void:
	var w := way()
	if not w.is_empty() and _done_t < 0.0:
		pour(w[0][0], w[0][1])


func step(dt: float) -> void:
	for i in shown.size():
		shown[i] = move_toward(shown[i], float(has_[i]), dt * 6.0)
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			round_ += 1
			if round_ < (SETS[level] as Array).size():
				_begin()
			else:
				win(["To the last drop!", "Co do kropli!"], [["", ""], ["", ""], ["Mathematicians have liked puzzles with jugs for more than seven hundred years.", "Zagadki z dzbanami bawią matematyków od ponad siedmiuset lat."], ["A grown bison drinks dozens of litres a day. It's the heaviest land animal in Europe.", "Dorosły żubr wypija dziennie dziesiątki litrów wody. To najcięższe zwierzę lądowe Europy."]][level])


func paint(r: Rect2) -> void:
	var a := r.position
	draw_rect(Rect2(a + Vector2(14, 14), Vector2(wide - 28, 500)), Color("d6e8c4"))
	draw_rect(Rect2(a + Vector2(14, 474), Vector2(wide - 28, high - 488)), Color("9c7b4e"))
	if tap_too():
		var c := a + Vector2(110, 200)                                  # the tap
		draw_circle(c, 70, Color("ffe08a") if hand == -2 else Color("eef4e4"))
		draw_line(c + Vector2(-44, -12), c + Vector2(20, -12), Color("7a7f88"), 20.0)
		draw_line(c + Vector2(20, -20), c + Vector2(20, 22), Color("7a7f88"), 20.0)
		draw_line(c + Vector2(-32, -44), c + Vector2(12, -44), UI.RED, 11.0)
		draw_line(c + Vector2(-10, -44), c + Vector2(-10, -14), Color("7a7f88"), 8.0)
		draw_circle(c + Vector2(20, 34 + fposmod(t * 40.0, 22.0)), 6, Color("2f8fe0"))
		label(c + Vector2(0, 88), Words.two("Tap: fill", "Kran: nalej"), 21, UI.INK, 180)
		var d := a + Vector2(wide - 110, 470)
		draw_circle(d, 62, Color("6b5232"))
		draw_circle(d, 50, Color("3a2c1a"))
		for i in 3:
			draw_line(d + Vector2(-38, -20 + i * 20), d + Vector2(38, -20 + i * 20), Color("8b7a54"), 7.0)
		label(d + Vector2(0, 84), Words.two("Drain: empty", "Odpływ: wylej"), 21, Color.WHITE, 200)
	for i in size_.size():
		var o := a + _spot(i) + (Vector2(0, -16) if hand == i else Vector2.ZERO)
		var h: float = 60.0 + 20.0 * size_[i]
		var top := 74.0
		var bottom := 54.0
		var body := PackedVector2Array([o + Vector2(-top, -h), o + Vector2(top, -h), o + Vector2(bottom, 0), o + Vector2(-bottom, 0)])
		draw_arc(o + Vector2(0, -h), top, PI, TAU, 30, Color("5b6472"), 5.0, true)
		draw_colored_polygon(body, Color("c7ced6"))
		var k: float = shown[i] / float(size_[i])
		if k > 0.01:
			var y: float = -h * 0.94 * k
			var w: float = lerpf(bottom, top, k * 0.94) - 6.0
			draw_colored_polygon(PackedVector2Array([o + Vector2(-w, y), o + Vector2(w, y), o + Vector2(bottom - 6, -5), o + Vector2(-bottom + 6, -5)]), Color("2f8fe0"))
		body.append(body[0])
		draw_polyline(body, UI.GOLD if hand == i else UI.INK, 6.0 if hand == i else 3.0, true)
		label(o + Vector2(0, -h - 96), Words.two("holds %d" % size_[i], "mieści %d" % size_[i]), 22, UI.INK, 180)
		label(o + Vector2(0, -h * 0.5), "%d" % has_[i], 46, Color.WHITE if k > 0.45 else UI.INK, 100)
	label(a + Vector2(wide - 120, 40), Words.two("Moves: %d" % moves, "Ruchy: %d" % moves), 22, UI.INK, 200)
	label(a + Vector2(wide * 0.5, 44), "%d l" % goal if level == 2 else "4 l + 4 l", 40, UI.RED, 300)
