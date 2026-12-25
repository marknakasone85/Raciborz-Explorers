extends "res://scripts/puzzle.gd"
## A broken vase to put together again, in the museum (asked): click a piece, it's in your hand; click where it goes. Nine pieces, then sixteen, then twenty that may lie turned (the right button, or R, turns them).

const GRID := [Vector2i(), Vector2i(3, 3), Vector2i(4, 4), Vector2i(4, 5)]
const O := Vector2(255, 305)                # the middle of the vase on the board
var pieces: Array = []                    # [shapes: [polygon round its own middle, colour]..., where it belongs, where it is, quarter turns, in place]
var hand := -1
var mouse := Vector2.INF                  # a test's own
var _done_t := -1.0


static func outline() -> PackedVector2Array:
	var half: Array = [[62, -262], [70, -250], [46, -222], [40, -188], [78, -150], [132, -96], [156, -30], [150, 40], [118, 118], [76, 190], [58, 232], [84, 252], [84, 266]]
	var p := PackedVector2Array()
	for q: Array in half:
		p.append(Vector2(q[0], q[1]))
	half.reverse()
	for q: Array in half:
		p.append(Vector2(-q[0], q[1]))
	return p


## The painting on it: bands, a river, a row of lotus flowers
static func painting() -> Array:
	var out: Array = [[PackedVector2Array([Vector2(-200, -270), Vector2(200, -270), Vector2(200, 270), Vector2(-200, 270)]), Color("d9824a")]]
	for q: Array in [[-270, -240, "2f5f8f"], [-205, -190, "3a2a1c"], [-160, -146, "e8c25a"], [-146, -130, "2f5f8f"], [96, 110, "2f5f8f"], [110, 124, "e8c25a"], [160, 172, "3a2a1c"], [236, 270, "2f5f8f"]]:
		out.append([PackedVector2Array([Vector2(-200, q[0]), Vector2(200, q[0]), Vector2(200, q[1]), Vector2(-200, q[1])]), Color(q[2])])
	for i in 5:
		var x := -128.0 + i * 64.0
		for k: float in [-1.0, 0.0, 1.0]:
			out.append([PackedVector2Array([Vector2(x, 20), Vector2(x + k * 24 - 11, -40 + absf(k) * 14), Vector2(x + k * 34, -84 + absf(k) * 26), Vector2(x + k * 24 + 11, -40 + absf(k) * 14)]), Color("f4ead0") if k == 0.0 else Color("a8462c")])
		out.append([PackedVector2Array([Vector2(x - 4, 18), Vector2(x + 4, 18), Vector2(x + 4, 74), Vector2(x - 4, 74)]), Color("4d7a3a")])
	return out


func fresh() -> void:
	id = "mus:vase"
	task = ["Click a piece, then click where it belongs.", "Kliknij kawałek, a potem miejsce, do którego pasuje."] if level < 3 else ["Now the pieces may be turned: the right button, or R, turns them.", "Teraz kawałki mogą być obrócone: obracaj je prawym przyciskiem albo klawiszem R."]
	hand = -1
	_done_t = -1.0
	pieces.clear()
	var g: Vector2i = GRID[level]
	var box := Rect2(-170, -275, 340, 550)
	var knots: Array = []
	for y in g.y + 1:
		var row: Array = []
		for x in g.x + 1:
			var p := box.position + box.size * Vector2(float(x) / g.x, float(y) / g.y)
			if x > 0 and x < g.x and y > 0 and y < g.y:
				p += Vector2(rng.randf_range(-0.24, 0.24) * box.size.x / g.x, rng.randf_range(-0.22, 0.22) * box.size.y / g.y)
			row.append(p)
		knots.append(row)
	var all := outline()
	var paint_ := painting()
	for y in g.y:
		for x in g.x:
			var quad := PackedVector2Array([knots[y][x], (knots[y][x] + knots[y][x + 1]) * 0.5 + Vector2(0, rng.randf_range(-7, 7) * float(y > 0)), knots[y][x + 1], knots[y + 1][x + 1], knots[y + 1][x]])
			for part: PackedVector2Array in Geometry2D.intersect_polygons(quad, all):
				var area := 0.0
				var mid := Vector2.ZERO
				for i in part.size():
					var a := part[i]
					var b := part[(i + 1) % part.size()]
					area += a.cross(b) * 0.5
					mid += (a + b) * a.cross(b) / 6.0
				if absf(area) < 260.0:                              # (a splinter: nobody would find where it goes)
					continue
				mid /= area
				if Geometry2D.triangulate_polygon(part).is_empty():
					continue
				var shapes: Array = []
				for q: Array in paint_:
					for s: PackedVector2Array in Geometry2D.intersect_polygons(part, q[0]):
						if s.size() > 2 and _area(s) > 14.0 and not Geometry2D.triangulate_polygon(s).is_empty():          # (hairlines can't be drawn)
							shapes.append([Transform2D(0.0, -mid) * s, q[1]])
				shapes.append([Transform2D(0.0, -mid) * part, Color.TRANSPARENT])
				pieces.append([shapes, O + mid, Vector2.ZERO, 0 if level < 3 else rng.randi() % 4, false])
	mix(pieces)
	var cols := 4 if pieces.size() > 9 else 3
	for i in pieces.size():
		pieces[i][2] = Vector2(560 + (i % cols) * (370.0 / (cols - 1)), 80 + (i / cols) * ((high - 170.0) / maxf(1.0, ceilf(pieces.size() / float(cols)) - 1.0)))


static func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		a += p[i].cross(p[(i + 1) % p.size()]) * 0.5
	return absf(a)


func _where() -> Vector2:
	return mouse if mouse != Vector2.INF else get_local_mouse_position() - board.position


func click(p: Vector2, right: bool) -> void:
	if _done_t >= 0.0:
		return
	if right:
		turn()
		return
	if hand >= 0:
		var q: Array = pieces[hand]
		q[2] = p
		if p.distance_to(q[1]) < 34.0 and q[3] == 0:
			q[2] = q[1]
			q[4] = true
			Sfx.near("coin", -6.0)
			if pieces.all(func(k: Array) -> bool: return k[4]):
				_done_t = 1.2
		else:
			Sfx.near("thunk", -10.0)
		hand = -1
		return
	var best := 62.0
	for i in pieces.size():
		if not pieces[i][4] and pieces[i][2].distance_to(p) < best:
			best = pieces[i][2].distance_to(p)
			hand = i
	if hand >= 0:
		Sfx.near("tick")


func turn() -> void:
	if hand >= 0 and level == 3:
		pieces[hand][3] = (pieces[hand][3] + 1) % 4
		Sfx.near("tick")


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_R:
		get_viewport().set_input_as_handled()
		turn()


func tip() -> void:
	for q: Array in pieces:
		if not q[4]:
			q[2] = q[1]
			q[3] = 0
			q[4] = true
			hand = -1
			break
	if pieces.all(func(k: Array) -> bool: return k[4]):
		_done_t = 1.0


func step(dt: float) -> void:
	if hand >= 0:
		pieces[hand][2] = _where()
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			win(["As good as new!", "Jak nowa!"], [["", ""], ["People who put old things together again are called restorers. They work with tweezers, glue, and endless patience.", "Ludzie, którzy składają zabytki, to konserwatorzy. Pracują pęsetą, klejem i z wielką cierpliwością."], ["From the shape of one single piece an archaeologist can tell how big the whole pot was.", "Po kształcie jednego kawałka archeolog potrafi powiedzieć, jak duże było całe naczynie."], ["Pots break, but the pieces last for thousands of years. That's why museums are full of them.", "Naczynia się tłuką, ale skorupy przetrwają tysiące lat. Dlatego w muzeach jest ich tak dużo."]][level])


func paint(r: Rect2) -> void:
	var a := r.position
	draw_style_box(UI.style(Color("f7f0df"), 16, 0.0, Color("c9a35c"), 3), Rect2(a + Vector2(24, 20), Vector2(462, high - 40)))
	var out := outline()
	var line := PackedVector2Array()
	for p: Vector2 in out:
		line.append(a + O + p)
	draw_colored_polygon(line, Color(0.55, 0.42, 0.25, 0.16))
	line.append(line[0])
	draw_polyline(line, Color(0.45, 0.33, 0.2, 0.7), 3.0, true)
	for pass_ in 3:
		for i in pieces.size():
			var q: Array = pieces[i]
			if (0 if q[4] else (2 if i == hand else 1)) != pass_:
				continue
			var m := Transform2D(q[3] * PI * 0.5, a + q[2] + (Vector2(0, -6) if i == hand else Vector2.ZERO))
			if i == hand:
				var last: PackedVector2Array = m.translated(Vector2(6, 10)) * (q[0][-1][0] as PackedVector2Array)
				draw_colored_polygon(last, Color(0, 0, 0, 0.25))
			for s: Array in q[0]:
				var g: PackedVector2Array = m * (s[0] as PackedVector2Array)
				if s[1].a > 0.0:
					draw_colored_polygon(g, s[1])
				else:
					g.append(g[0])
					draw_polyline(g, Color(0.25, 0.14, 0.07, 0.55 if q[4] else 1.0), 1.5 if q[4] else 3.0, true)
	var n := pieces.filter(func(q: Array) -> bool: return q[4]).size()
	label(a + Vector2(90, high - 44), "%d / %d" % [n, pieces.size()], 28, UI.GREEN, 160)
