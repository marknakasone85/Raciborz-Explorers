extends "res://scripts/puzzle.gd"
## Moving house with Pan Romek (asked: moving things): a room so full that nothing can be lifted over anything else. Everything slides only along its own length; get the red wardrobe out through the door and into the van.
## The rooms come from tools/van_boards.py: all of them can be done.
const N := 6
const CELL := 88.0
const Rooms := preload("res://scripts/data/van.gd")
var pieces: Array = []                     # [across, long, line, where on it]
var shown: Array = []                      # where each is drawn (sliding there)
var hand := -1
var moves := 0
var best := 0
var _done_t := -1.0
var _start: Array = []


func fresh() -> void:
	id = "romek"
	var q: Array = Rooms.ROOMS[level - 1][rng.randi() % Rooms.ROOMS[level - 1].size()]
	best = q[0]
	_start = q[1]
	again()


func again() -> void:
	pieces = _start.duplicate(true)
	shown = pieces.map(func(q: Array) -> float: return float(q[3]))
	hand = -1
	moves = 0
	_done_t = -1.0
	task = ["Slide the furniture out of the way, and the red wardrobe out of the door!", "Przesuwaj meble, żeby czerwona szafa wyjechała przez drzwi!"]


func _at() -> Vector2:
	return Vector2(44, 44)


func _taken(but: int) -> Dictionary:
	var out := {}
	for i in pieces.size():
		if i != but:
			for c: Vector2i in cells(i):
				out[c] = i
	return out


func cells(i: int) -> Array:
	var q: Array = pieces[i]
	return range(int(q[1])).map(func(j: int) -> Vector2i: return Vector2i(q[3] + j, q[2]) if q[0] else Vector2i(q[2], q[3] + j))


## As far as it goes towards `to` (the place of its first square)
func slide(i: int, to: int) -> bool:
	var q: Array = pieces[i]
	var t := _taken(i)
	var p := int(q[3])
	while p != to:
		var d := signi(to - p)
		var e := p - 1 if d < 0 else p + int(q[1])
		if e < 0 or e >= N or t.has(Vector2i(e, q[2]) if q[0] else Vector2i(q[2], e)):
			break
		p += d
	if p == int(q[3]):
		return false
	q[3] = p
	moves += 1
	Sfx.near("thunk", -14.0)
	if i == 0 and p == N - 2:
		_done_t = 1.1
		Sfx.near("coin")
	return true


func click(p: Vector2, _right: bool) -> void:
	if _done_t >= 0.0:
		return
	var c := Vector2i(((p - _at()) / CELL).floor())
	if c.x < 0 or c.y < 0 or c.x >= N or c.y >= N:
		return
	var t := _taken(-1)
	if t.has(c):
		hand = t[c]
		Sfx.near("tick")
	elif hand >= 0:
		_towards(c)


func _towards(c: Vector2i) -> void:
	var q: Array = pieces[hand]
	if (c.y if q[0] else c.x) != int(q[2]):
		return
	var k := c.x if q[0] else c.y
	slide(hand, k if k < int(q[3]) else k - int(q[1]) + 1)


func _input(e: InputEvent) -> void:
	if over or _done_t >= 0.0 or not e is InputEventKey or not e.pressed:
		return
	var d: Vector2i = {KEY_A: Vector2i(-1, 0), KEY_LEFT: Vector2i(-1, 0), KEY_D: Vector2i(1, 0), KEY_RIGHT: Vector2i(1, 0), KEY_W: Vector2i(0, -1), KEY_UP: Vector2i(0, -1), KEY_S: Vector2i(0, 1), KEY_DOWN: Vector2i(0, 1)}.get(e.physical_keycode, Vector2i())
	if d != Vector2i() and hand >= 0:
		get_viewport().set_input_as_handled()
		var k := d.x if pieces[hand][0] else d.y
		if k != 0:
			slide(hand, int(pieces[hand][3]) + k)


func step(dt: float) -> void:
	for i in pieces.size():
		shown[i] = move_toward(shown[i], float(pieces[i][3]), dt * 14.0)
	if hand >= 0 and _done_t < 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not Settings.has_arg("test"):          # (hold the button, and it comes along with the mouse)
		var c := Vector2i(((get_local_mouse_position() - board.position - _at()) / CELL).floor())
		if c.x >= 0 and c.y >= 0 and c.x < N and c.y < N and not c in cells(hand):
			var q: Array = pieces[hand]
			var k := c.x if q[0] else c.y
			slide(hand, k if k < int(q[3]) else k - int(q[1]) + 1)
	if _done_t >= 0.0:
		_done_t -= dt
		shown[0] = N - 2 + (1.1 - _done_t) * 4.0
		if _done_t < 0.0:
			var facts := [["Movers measure the door before they lift anything. Pan Romek once took a whole window out for a piano.", "Fachowcy najpierw mierzą drzwi, a dopiero potem noszą. Pan Romek wyjął kiedyś całe okno, żeby wnieść pianino."],
				["Heavy things slide easily with a blanket under their feet, and the floor isn't scratched.", "Ciężkie meble łatwo się przesuwa, gdy podłoży się pod nie koc. I podłoga jest cała."], ["Into the van the heaviest things go first, right against the front wall.", "Do samochodu najcięższe rzeczy wkłada się pierwsze, pod samą przednią ścianę."]]
			win(["Out! In %d moves" % moves, "Wyjechała! Liczba ruchów: %d" % moves], [facts[level - 1][0] + (" (The shortest way: %d.)" % best if moves > best else " And nobody can do it in fewer moves!"), facts[level - 1][1] + (" (Najkrótsza droga to %d.)" % best if moves > best else " A krócej się nie da!")])


## The next move on the shortest way: looks through all the ways things can stand
func next_move() -> Array:
	var from := pieces.map(func(q: Array) -> int: return int(q[3]))
	var seen := {from: null}
	var todo: Array = [from]
	var k := 0
	while k < todo.size():
		var s: Array = todo[k]
		k += 1
		if s[0] == N - 2:
			while seen[s] != null and seen[s] != from:
				s = seen[s]
			for i in s.size():
				if s[i] != from[i]:
					return [i, s[i]]
			return []
		var occ := {}
		for i in pieces.size():
			for j in int(pieces[i][1]):
				occ[(s[i] + j) * 8 + int(pieces[i][2]) if pieces[i][0] else int(pieces[i][2]) * 8 + s[i] + j] = true
		for i in pieces.size():
			for d: int in [-1, 1]:
				var p: int = s[i]
				while true:
					var e: int = p - 1 if d < 0 else p + int(pieces[i][1])
					if e < 0 or e >= N or occ.has(e * 8 + int(pieces[i][2]) if pieces[i][0] else int(pieces[i][2]) * 8 + e):
						break
					p += d
					var n := s.duplicate()
					n[i] = p
					if not seen.has(n):
						seen[n] = s
						todo.append(n)
	return []


func tip() -> void:
	if _done_t >= 0.0:
		return
	var q := next_move()
	if not q.is_empty():
		hand = q[0]
		slide(q[0], q[1])


func paint(r: Rect2) -> void:
	var o := r.position + _at()
	var w := N * CELL
	for i in 9:                                                       # floorboards, the walls, the door
		draw_rect(Rect2(o.x, o.y + i * w / 9.0, w, w / 9.0 - 2.0), Color("d9b98a").darkened(0.035 * float(i % 3)))
	draw_rect(Rect2(o - Vector2(14, 14), Vector2(w + 28, w + 28)), Color("8a6a43"), false, 14.0)
	draw_rect(Rect2(o.x + w - 1, o.y + 2 * CELL, 18, CELL), Color("d9b98a"))
	for e: float in [2.0 * CELL - 6, 3.0 * CELL - 2]:
		draw_rect(Rect2(o.x + w - 2, o.y + e, 20, 8), Color("5a3d22"))
	_van(r.position + Vector2(w + 82, 2 * CELL + 44))
	for i in pieces.size():
		_piece(i, o)
	label(r.position + Vector2(w + 218, 470), Words.two("Moves: %d" % moves, "Ruchy: %d" % moves), 28)
	label(r.position + Vector2(w + 218, 515), Words.two("Click a thing, then slide it", "Kliknij mebel i przesuń go"), 19, Color(UI.INK, 0.7), 330)
	label(r.position + Vector2(w + 218, 545), Words.two("with the mouse or the arrows", "myszką albo strzałkami"), 19, Color(UI.INK, 0.7), 330)


func _van(p: Vector2) -> void:                                        # the back of the van, its doors open
	draw_style_box(UI.style(Color("2f6fb0"), 16, 0.0, UI.INK, 4), Rect2(p + Vector2(10, -110), Vector2(290, 250)))
	draw_rect(Rect2(p + Vector2(32, -84), Vector2(246, 190)), Color("33302c"))
	draw_rect(Rect2(p + Vector2(32, 60), Vector2(246, 46)), Color("6b5a45"))
	for e: float in [10.0, 262.0]:
		draw_style_box(UI.style(Color("1c1c1f"), 8, 0.0), Rect2(p + Vector2(e, 132), Vector2(38, 34)))
		draw_circle(p + Vector2(e + 19, 118), 9, UI.RED)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-26, 44), p + Vector2(34, 60), p + Vector2(34, 104), p + Vector2(-26, 92)]), Color("a07a4c"))
	label(p + Vector2(155, -136), "PRZEPROWADZKI", 25, Color("2f6fb0"))


const LOOK := [[Color("6d8f5a"), "sofa"], [Color("b98a55"), "shelf"], [Color("dfe5e8"), "fridge"], [Color("7a5a9a"), "chair"], [Color("c9a66b"), "table"], [Color("5b86a8"), "bed"], [Color("8a5a34"), "piano"]]
func _piece(i: int, o: Vector2) -> void:
	var q: Array = pieces[i]
	var l := float(q[1]) * CELL
	var a := o + (Vector2(shown[i], q[2]) if q[0] else Vector2(q[2], shown[i])) * CELL
	var rr := Rect2(a + Vector2(5, 5), Vector2(l - 10, CELL - 10) if q[0] else Vector2(CELL - 10, l - 10))
	var what: Array = [UI.RED, "wardrobe"] if i == 0 else LOOK[(i * 3 + int(q[1])) % LOOK.size()]
	draw_style_box(UI.style(Color(0, 0, 0, 0.20), 12, 0.0), Rect2(rr.position + Vector2(4, 6), rr.size))
	draw_style_box(UI.style(what[0], 12, 0.0, UI.GOLD if hand == i else UI.INK, 6 if hand == i else 3), rr)
	var turn := 0.0 if q[0] else PI * 0.5
	var mid := rr.get_center()
	draw_set_transform(mid, turn)
	var h := Vector2(l - 10, CELL - 10) * 0.5
	var dark: Color = (what[0] as Color).darkened(0.22)
	match what[1]:
		"wardrobe":
			draw_line(Vector2(0, -h.y + 6), Vector2(0, h.y - 6), dark, 4.0)
			for e: float in [-1.0, 1.0]:
				draw_rect(Rect2(Vector2(e * h.x * 0.5 - h.x * 0.36, -h.y + 12), Vector2(h.x * 0.72, h.y * 2 - 24)), dark, false, 3.0)
				draw_circle(Vector2(e * 11, 0), 5, UI.GOLD)
		"sofa":
			draw_style_box(UI.style(dark, 8, 0.0), Rect2(Vector2(-h.x + 6, -h.y + 5), Vector2(h.x * 2 - 12, 20)))
			for e in int(q[1]):
				draw_style_box(UI.style((what[0] as Color).lightened(0.12), 10, 0.0), Rect2(Vector2(-h.x + 8 + e * (h.x * 2 - 14) / q[1], -h.y + 29), Vector2((h.x * 2 - 26) / q[1], h.y * 2 - 37)))
		"shelf":
			for e in 9 + 4 * (int(q[1]) - 2):
				draw_rect(Rect2(Vector2(-h.x + 12 + e * 16.5, -h.y + 14 + 5 * (e % 3)), Vector2(13, h.y * 2 - 26 - 5 * (e % 3))), Color.from_hsv(fposmod(e * 0.29 + i * 0.1, 1.0), 0.45, 0.72))
		"fridge":
			draw_line(Vector2(-h.x * 0.25, -h.y + 5), Vector2(-h.x * 0.25, h.y - 5), dark, 3.0)
			for e: float in [-0.35, -0.12]:
				draw_line(Vector2(h.x * e, -14), Vector2(h.x * e, 14), Color("7d868c"), 5.0)
		"chair":
			for e in int(q[1]):
				draw_style_box(UI.style((what[0] as Color).lightened(0.18), 14, 0.0, dark, 4), Rect2(Vector2(-h.x + 14 + e * CELL, -26), Vector2(54, 54)))
		"table":
			draw_style_box(UI.style((what[0] as Color).lightened(0.10), 26, 0.0, dark, 4), Rect2(-h + Vector2(12, 12), h * 2 - Vector2(24, 24)))
			draw_circle(Vector2.ZERO, 13, Color("4b78b8"))
			draw_circle(Vector2(0, -2), 7, UI.RED)
		"bed":
			draw_style_box(UI.style(Color("f4f1e8"), 10, 0.0), Rect2(Vector2(-h.x + 8, -h.y + 10), Vector2(38, h.y * 2 - 20)))
			draw_style_box(UI.style((what[0] as Color).lightened(0.12), 10, 0.0, dark, 3), Rect2(Vector2(-h.x + 54, -h.y + 8), Vector2(h.x * 2 - 62, h.y * 2 - 16)))
		"piano":
			draw_rect(Rect2(Vector2(-h.x + 10, h.y - 30), Vector2(h.x * 2 - 20, 22)), Color("f6f3ea"))
			for e in int((h.x * 2 - 24) / 14):
				draw_rect(Rect2(Vector2(-h.x + 20 + e * 14, h.y - 30), Vector2(7, 13)), Color("1c1c1f"))
	draw_set_transform(Vector2.ZERO)
