extends "res://scripts/puzzle.gd"
## Loading the harvest wagon: sacks, crates and pumpkins of odd shapes must all fit, without a gap. Click a thing, then where its corner goes; click it on the wagon to take it off again. Made by cutting up a full wagon, so it always works.
const COL := ["d9a441", "c8542c", "7a9a3a", "9a6b3c", "b83a4a", "4a7a9a", "8a5a9a", "d07a2a"]
var W := 6
var H := 4
var pieces: Array = []                     # [cells: [Vector2i]..., where they belong, where it is now or (-1, -1)]
var hand := -1
var _done_t := -1.0


func fresh() -> void:
	id = "feast:harvest"
	W = [0, 5, 6, 7][level]
	H = [0, 4, 4, 5][level]
	hand = -1
	_done_t = -1.0
	while true:
		if _cut():
			break
	mix(pieces)
	task = ["Click a sack, then a square on the wagon. Everything has to fit!", "Kliknij worek, a potem pole na wozie. Wszystko musi się zmieścić!"]


func _cut() -> bool:                                                 # a full wagon cut into pieces of three to five
	pieces.clear()
	var free := {}
	for x in W:
		for y in H:
			free[Vector2i(x, y)] = true
	while not free.is_empty():
		var c: Vector2i = free.keys().reduce(func(a: Vector2i, b: Vector2i) -> Vector2i: return a if a.y * 100 + a.x < b.y * 100 + b.x else b)
		var cells: Array = [c]
		free.erase(c)
		var n := rng.randi_range(3, 5)
		while cells.size() < n:
			var next: Array = []
			for q: Vector2i in cells:
				for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
					if free.has(q + d) and not q + d in next:
						next.append(q + d)
			if next.is_empty():
				break
			var k: Vector2i = next[rng.randi() % next.size()]
			cells.append(k)
			free.erase(k)
		if cells.size() < 3:
			return false
		var lo := Vector2i(99, 99)
		for q: Vector2i in cells:
			lo = Vector2i(mini(lo.x, q.x), mini(lo.y, q.y))
		pieces.append([cells.map(func(q: Vector2i) -> Vector2i: return q - lo), lo, Vector2i(-1, -1)])
	return pieces.size() <= 8


func cell() -> float:
	return 74.0 if level < 3 else 64.0


func at_() -> Vector2:
	return Vector2(40, 90)


func _pile(i: int) -> Vector2:                                       # where it lies beside the wagon
	return Vector2(530 + (i % 3) * 142, 60 + (i / 3) * 176)


func fits(i: int, p: Vector2i) -> bool:
	var taken := {}
	for j in pieces.size():
		if j != i and pieces[j][2].x >= 0:
			for q: Vector2i in pieces[j][0]:
				taken[q + pieces[j][2]] = true
	return (pieces[i][0] as Array).all(func(q: Vector2i) -> bool:
		var c := q + p
		return c.x >= 0 and c.y >= 0 and c.x < W and c.y < H and not taken.has(c))


func click(p: Vector2, _right: bool) -> void:
	if _done_t >= 0.0:
		return
	var c := Vector2i(((p - at_()) / cell()).floor())
	if c.x >= 0 and c.y >= 0 and c.x < W and c.y < H and p.x > at_().x and p.y > at_().y:
		if hand >= 0:
			for off: Vector2i in pieces[hand][0]:                        # (whichever of its squares you meant)
				if fits(hand, c - off):
					put_(hand, c - off)
					return
			Sfx.near("thunk")
			return
		for i in pieces.size():
			if pieces[i][2].x >= 0 and (pieces[i][0] as Array).any(func(q: Vector2i) -> bool: return q + pieces[i][2] == c):
				pieces[i][2] = Vector2i(-1, -1)
				hand = i
				Sfx.near("tick")
				return
		return
	for i in pieces.size():
		if pieces[i][2].x < 0 and Rect2(_pile(i), Vector2(134, 168)).has_point(p):
			hand = i if hand != i else -1
			Sfx.near("tick")


func put_(i: int, p: Vector2i) -> void:
	pieces[i][2] = p
	hand = -1
	Sfx.near("thunk", -8.0)
	if pieces.all(func(q: Array) -> bool: return q[2].x >= 0):
		_done_t = 1.0
		Sfx.near("coin")


func tip() -> void:                                                   # one goes where it belongs, whatever's in the way comes off
	for i in pieces.size():
		if pieces[i][2] != pieces[i][1]:
			for j in pieces.size():
				if j != i and pieces[j][2].x >= 0 and (pieces[j][0] as Array).any(func(q: Vector2i) -> bool: return q + pieces[j][2] - pieces[i][1] in pieces[i][0]):
					pieces[j][2] = Vector2i(-1, -1)
			put_(i, pieces[i][1])
			return


func step(dt: float) -> void:
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			win(["Not a gap left!", "Ani jednej dziury!"], ["Packing without gaps is a real science: ships, lorries and even the seeds in a sunflower do it. The sunflower's best at it.", "Pakowanie bez dziur to prawdziwa nauka: robią to statki, ciężarówki, a nawet pestki w słoneczniku. Słonecznik jest w tym najlepszy."])


func _piece(o: Vector2, i: int, s: float, up := false) -> void:
	for q: Vector2i in pieces[i][0]:
		var r := Rect2(o + Vector2(q) * s, Vector2(s, s))
		draw_rect(r, Color(COL[i % COL.size()]).lightened(0.15 if up else 0.0))
		draw_circle(r.get_center(), s * 0.24, Color(COL[i % COL.size()]).lightened(0.22))
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
			if not q + d in pieces[i][0]:
				var c := r.get_center() + Vector2(d) * s * 0.5
				var t := Vector2(-d.y, d.x) * s * 0.5
				draw_line(c - t, c + t, UI.INK, 4.0)


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("cfe0b4"))
	var a := o + at_()
	var s := cell()
	draw_rect(Rect2(a - Vector2(14, 14), Vector2(W, H) * s + Vector2(28, 28)), Color("7a5230"))
	for x: float in [0.2, 0.8]:
		var c := a + Vector2(W * s * x, H * s + 70)
		draw_circle(c, 56, Color("4a3018"))
		draw_circle(c, 42, Color("cfe0b4"))
		for i in 8:
			draw_line(c, c + Vector2.from_angle(TAU * i / 8.0) * 50, Color("4a3018"), 7.0)
	for x in W:
		for y in H:
			draw_rect(Rect2(a + Vector2(x, y) * s + Vector2.ONE, Vector2(s - 2, s - 2)), Color("e8d4a8"))
	for i in pieces.size():
		if pieces[i][2].x >= 0:
			_piece(a + Vector2(pieces[i][2]) * s, i, s)
		else:
			var b := Rect2(o + _pile(i), Vector2(134, 168))
			draw_style_box(UI.style(Color("fff6df") if i != hand else Color("ffe08a"), 14, 0.0, UI.RED if i == hand else Color(0, 0, 0, 0.25), 4 if i == hand else 2), b)
			_piece(b.position + Vector2(12, 14), i, 28.0, i == hand)
