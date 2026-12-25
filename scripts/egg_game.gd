extends "res://scripts/puzzle.gd"
## Easter eggs: first copy the egg on the left. Then one of which only the left half is painted: finish it like a mirror. Third: a mirror from left to right and from top to bottom. Click a colour, then the squares.
const COLS := ["f4efe0", "c8202c", "2468a8", "e8b020", "3a8a48", "7a4a9a"]
const NX := 6
const NY := 6
var want: Array = []
var have: Array = []
var shown: Array = []
var ink := 1
var egg := 0
var _done_t := -1.0


func fresh() -> void:
	id = "feast:easter"
	egg = 0
	_new()


func again() -> void:
	have = want.map(func(_c: int) -> int: return 0)
	for i in shown.size():
		if shown[i] and egg > 0:
			have[i] = want[i]


func _new() -> void:
	want.clear()
	shown.clear()
	_done_t = -1.0
	var q: Array = []
	for i in 9:
		q.append(rng.randi() % (4 if egg == 0 else 6))
	for y in NY:
		for x in NX:
			var mx := mini(x, NX - 1 - x)
			var my := mini(y, NY - 1 - y) if egg == 2 or egg == 0 else y
			var c: int = q[my * 3 + mx] if egg != 1 else (absi(hash([q[y % 9], mx, y])) % 6)
			want.append(c)
			shown.append(true if egg == 0 else (x < NX / 2 if egg == 1 else x < NX / 2 and y < NY / 2))
	if want.all(func(c: int) -> bool: return c == want[0]):
		want[7] = 1
	again()
	task = [["Copy the egg on the left. Choose a colour, then click.", "Skopiuj jajko z lewej. Wybierz kolor i klikaj."], ["Only one half is painted. Finish it like in a mirror!", "Pomalowana jest tylko połowa. Dokończ jak w lustrze!"], ["Only a quarter! Mirror it to the right, and then down.", "Tylko ćwiartka! Odbij ją w prawo, a potem w dół."]][egg]


func _in(x: int, y: int) -> bool:                                    # is this square on the egg?
	var p := Vector2((x + 0.5) / NX * 2.0 - 1.0, (y + 0.5) / NY * 2.0 - 1.0)
	return Vector2(p.x / (0.98 if p.y > 0 else 0.90), p.y).length() < 1.04


func _cell(x: int, y: int) -> Rect2:
	return Rect2(Vector2(560 + x * 58, 70 + y * 70), Vector2(56, 68))


func click(p: Vector2, _right: bool) -> void:
	for i in COLS.size():
		if Vector2(70 + i * 72, 540).distance_to(p) < 34.0:
			ink = i
			Sfx.near("tick")
			return
	if _done_t >= 0.0:
		return
	for y in NY:
		for x in NX:
			if _in(x, y) and _cell(x, y).has_point(p) and not (egg > 0 and shown[y * NX + x]):
				have[y * NX + x] = ink
				Sfx.near("tick", -6.0)
				if right_():
					_done_t = 1.2
					Sfx.near("coin")
				return


func right_() -> bool:
	for y in NY:
		for x in NX:
			if _in(x, y) and have[y * NX + x] != want[y * NX + x]:
				return false
	return true


func tip() -> void:
	for y in NY:
		for x in NX:
			var i := y * NX + x
			if _in(x, y) and have[i] != want[i]:
				have[i] = want[i]
				if right_():
					_done_t = 0.8
				return


func step(dt: float) -> void:
	if _done_t >= 0.0:
		_done_t -= dt
		if _done_t < 0.0:
			egg += 1
			if egg < 3:
				_new()
			else:
				win(["Three beautiful eggs!", "Trzy piękne pisanki!"], ["Eggs scratched with a knife are called kroszonki in Silesia. A pattern that looks the same in the mirror is symmetrical, like a butterfly, or your face.", "Na Śląsku wzory wydrapuje się nożykiem i mówi na nie kroszonki. Wzór, który w lustrze wygląda tak samo, jest symetryczny, tak jak motyl albo twoja twarz."])


func _egg(o: Vector2, l: Array, all: bool) -> void:
	var pts := PackedVector2Array()
	for i in 60:
		var a := TAU * i / 60.0
		var y := sin(a)
		pts.append(o + Vector2(174, 210) + Vector2(cos(a) * (186 if y > 0 else 186 * (1.0 - 0.16 * y * y)), y * 232))
	draw_colored_polygon(pts, Color("e9dfc4"))
	for y in NY:
		for x in NX:
			if _in(x, y):
				var i := y * NX + x
				var c: Color = Color(COLS[l[i]]) if all or shown[i] or l == have else Color("e9dfc4")
				draw_style_box(UI.style(c, 12, 0.0, Color(0, 0, 0, 0.18), 1), Rect2(o + Vector2(x * 58, y * 70), Vector2(56, 68)))
	pts.append(pts[0])
	draw_polyline(pts, Color("8a6a3a"), 5.0, true)


func paint(r: Rect2) -> void:
	var o := r.position
	draw_rect(Rect2(o + Vector2(12, 12), Vector2(wide - 24, high - 24)), Color("dcebc8"))
	if egg == 0:
		_egg(o + Vector2(80, 70), want, true)
	else:
		label(o + Vector2(250, 250), "|" if egg == 1 else "+", 200, Color(1, 1, 1, 0.8), 300)
		label(o + Vector2(250, 420), Words.two("mirror", "lustro"), 30, UI.INK, 300)
	_egg(o + Vector2(560, 70), have, true)
	if egg > 0:
		draw_line(o + Vector2(733, 40), o + Vector2(733, 520), Color(1, 1, 1, 0.9), 4.0)
		if egg == 2:
			draw_line(o + Vector2(540, 279), o + Vector2(930, 279), Color(1, 1, 1, 0.9), 4.0)
	for i in COLS.size():
		draw_circle(o + Vector2(70 + i * 72, 540), 32 if i == ink else 27, UI.INK)
		draw_circle(o + Vector2(70 + i * 72, 540), 27 if i == ink else 24, Color(COLS[i]))
	label(o + Vector2(wide - 110, 40), "%d / 3" % (egg + 1), 24, UI.INK, 160)
