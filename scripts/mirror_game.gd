extends "res://scripts/puzzle.gd"
## Mirrors and light, in the science centre: a click turns a mirror, and the beam has to end at the lamp of its colour. One beam, then two, then two with walls and mirrors that only confuse you.

const D := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const SIZE := [Vector2i(), Vector2i(7, 5), Vector2i(9, 6), Vector2i(11, 7)]
const COL := [Color(1.0, 0.28, 0.24), Color(0.30, 0.78, 1.0)]
var n := Vector2i(7, 5)
var mirrors := {}                         # where -> 0 "/" or 1 "\"
var right_ := {}                          # and how it has to stand
var walls := {}
var beams: Array = []                     # [from, which way, lamp]
var paths: Array = []                     # what each does now: [cells..., reached]
var cell := 80.0
var o := Vector2()
var spin := {}
var _done_t := -1.0


func fresh() -> void:
	id = "ex:mirrors"
	task = [["", ""], ["Click the mirrors so that the red beam reaches the red lamp.", "Klikaj lusterka, żeby czerwony promień trafił w czerwoną lampkę."], ["Two beams: each to the lamp of its own colour.", "Dwa promienie: każdy do lampki w swoim kolorze."], ["Two beams, walls in between, and some mirrors you don't need!", "Dwa promienie, ściany po drodze i kilka lusterek, które nie są potrzebne!"]][level]
	n = SIZE[level]
	cell = minf((wide - 60.0) / n.x, (high - 50.0) / n.y)
	o = (Vector2(wide, high) - Vector2(n) * cell) * 0.5
	_done_t = -1.0
	for k in 6000:
		if _make():
			break
	_shine()


func _in(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < n.x and c.y < n.y


## Which way a beam goes after a mirror
static func _bounce(d: int, m: int) -> int:
	return [1, 0, 3, 2][d] if m == 0 else [3, 2, 1, 0][d]


func _make() -> bool:
	mirrors.clear()
	right_.clear()
	walls.clear()
	beams.clear()
	spin.clear()
	var used := {}
	for b in 1 if level == 1 else 2:
		var c := Vector2i(0, rng.randi_range(0, n.y - 1))
		var d := 1
		if used.has(c):
			return false
		var first := c
		used[c] = true
		var need: int = [0, 3, 3, 4 + int(b == 0)][level]
		var turns := 0
		while true:
			var run := rng.randi_range(1, 3)
			for i in run:
				c += D[d]
				if not _in(c) or used.has(c):
					return false
				used[c] = true
			if turns >= need:
				beams.append([first, 1, c])
				break
			var m := rng.randi() % 2
			right_[c] = m
			mirrors[c] = m
			d = _bounce(d, m)
			turns += 1
	if level == 3:
		for k in 5:                                                 # some that don't matter, and some walls
			var c := Vector2i(rng.randi_range(1, n.x - 1), rng.randi_range(0, n.y - 1))
			if not used.has(c):
				used[c] = true
				mirrors[c] = rng.randi() % 2
		for k in 7:
			var c := Vector2i(rng.randi_range(1, n.x - 1), rng.randi_range(0, n.y - 1))
			if not used.has(c):
				used[c] = true
				walls[c] = true
	var wrong := 0
	for c: Vector2i in right_:
		if rng.randf() < 0.72:
			mirrors[c] = 1 - right_[c]
			wrong += 1
	_shine()
	return wrong > 1 and not _solved()


func _shine() -> void:
	paths.clear()
	for b: Array in beams:
		var c: Vector2i = b[0]
		var d: int = b[1]
		var p: Array = [c]
		var hit := false
		for k in 120:
			c += D[d]
			if not _in(c) or walls.has(c):
				p.append([c, "out"])
				break
			p.append(c)
			if c == b[2]:
				hit = true
				break
			if beams.any(func(q: Array) -> bool: return q[2] == c or q[0] == c):
				break
			if mirrors.has(c):
				d = _bounce(d, mirrors[c])
		paths.append([p, hit])


func _solved() -> bool:
	return paths.all(func(p: Array) -> bool: return p[1])


func click(p: Vector2, _right: bool) -> void:
	var c := Vector2i(((p - o) / cell).floor())
	if _done_t < 0.0 and mirrors.has(c):
		turn(c)


func turn(c: Vector2i) -> void:
	mirrors[c] = 1 - mirrors[c]
	spin[c] = PI * 0.5
	Sfx.near("tick")
	_shine()
	if _solved():
		_done_t = 1.0
		Sfx.near("coin")


func tip() -> void:
	for b: Array in paths:                                          # the first wrong one on the way
		for q: Variant in b[0]:
			if q is Vector2i and right_.has(q) and mirrors[q] != right_[q]:
				turn(q)
				return
	for c: Vector2i in right_:
		if mirrors[c] != right_[c]:
			turn(c)
			return


func step(dt: float) -> void:
	for c: Vector2i in spin:
		spin[c] = move_toward(spin[c], 0.0, dt * 9.0)
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			win(["Straight on target!", "Prosto w cel!"], [["", ""], ["A mirror sends light away at the same angle at which it came.", "Lustro odbija światło pod takim samym kątem, pod jakim na nie padło."], ["Light goes round the whole Earth more than seven times in one second.", "W jedną sekundę światło mogłoby okrążyć Ziemię ponad siedem razy."], ["A periscope has two mirrors: sailors in a submarine look out over the water with it.", "Peryskop ma dwa lustra: marynarze w okręcie podwodnym oglądają przez niego morze."]][level])


func paint(r: Rect2) -> void:
	var a := r.position + o
	var mid := func(c: Vector2i) -> Vector2: return a + (Vector2(c) + Vector2.ONE * 0.5) * cell
	for y in n.y:
		for x in n.x:
			draw_style_box(UI.style(Color("1c2338") if (x + y) % 2 == 0 else Color("222a42"), 6, 0.0), Rect2(a + Vector2(x, y) * cell, Vector2.ONE * cell).grow(-1.5))
	for c: Vector2i in walls:
		draw_style_box(UI.style(Color("9a5a3c"), 8, 0.0, Color("6e3c26"), 4), Rect2(a + Vector2(c) * cell, Vector2.ONE * cell).grow(-5.0))
	for i in beams.size():
		var pts := PackedVector2Array()
		for q: Variant in paths[i][0]:
			if q is Vector2i:
				pts.append(mid.call(q))
			else:
				pts.append((pts[-1] + mid.call(q[0])) * 0.5)
		if pts.size() > 1:
			draw_polyline(pts, Color(COL[i], 0.22), 18.0, true)
			draw_polyline(pts, Color(COL[i], 0.60), 8.0, true)
			draw_polyline(pts, Color(1, 1, 1, 0.9), 3.0, true)
		var s: Vector2 = mid.call(beams[i][0])                         # where it comes from
		draw_style_box(UI.style(COL[i].darkened(0.3), 8, 0.0, Color(0.8, 0.8, 0.85), 3), Rect2(s - Vector2(cell * 0.36, cell * 0.24), Vector2(cell * 0.62, cell * 0.48)))
		var l: Vector2 = mid.call(beams[i][2])                         # and its lamp
		if paths[i][1]:
			draw_circle(l, cell * (0.62 + 0.04 * sin(t * 8.0)), Color(COL[i], 0.35))
		draw_circle(l, cell * 0.32, COL[i] if paths[i][1] else COL[i].darkened(0.55))
		draw_arc(l, cell * 0.34, 0, TAU, 40, Color(0.85, 0.86, 0.9), 4.0, true)
	for c: Vector2i in mirrors:
		var m: Vector2 = mid.call(c)
		var g: float = (-PI * 0.25 if mirrors[c] == 0 else PI * 0.25) + float(spin.get(c, 0.0))
		var v := Vector2.from_angle(g) * cell * 0.40
		draw_circle(m, cell * 0.44, Color(1, 1, 1, 0.07))
		draw_line(m - v, m + v, Color("5b6a80"), 13.0, true)
		draw_line(m - v, m + v, Color("d9f0ff"), 6.0, true)
