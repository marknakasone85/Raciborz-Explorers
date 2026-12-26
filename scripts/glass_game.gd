extends "res://scripts/puzzle.gd"
## A stained-glass window in pieces (sights.gd: Pani Weronika, before the castle's chapel): click a piece, then where it goes. The drawing on the left shows what it was. 1: the sun over the Oder, twelve pieces, lying the right way round. 2: a rose window, twenty; some lie upside down: turn them with the right button, or R.
## 3: the castle at night, thirty. The pictures are painted in code; the pieces are cut out of them, all a little different. When it's whole, the sun comes through.

const COLS := [0, 3, 4, 5]
const ROWS_ := [0, 4, 5, 6]
const WIN := Rect2(330, 24, 380, 556)            # the window on the board
const SMALL := Rect2(40, 96, 224, 328)           # the drawing
const TRAY := Rect2(748, 20, 296, 566)
var tex: ImageTexture
var cells: Array = []                            # {poly (0..1 of the window), mid, set}
var tray: Array = []                             # [which cell, turned (0 or 2 half turns), where on the board]
var hand := -1                                   # which of the tray's
var fails := 0
var shine := -1.0
var _mouse := Vector2.ZERO
var _bad := -1
var _bad_t := 0.0


func _ready() -> void:
	wide = 1060.0
	high = 610.0
	super()


func fresh() -> void:
	id = "weronika"
	hand = -1
	shine = -1.0
	tex = ImageTexture.create_from_image(_picture(level))
	var n: int = COLS[level]
	var m: int = ROWS_[level]
	var pts: Array = []                                                  # corners, pushed about a little; those on the edge stay on it
	for y in m + 1:
		for x in n + 1:
			var p := Vector2(float(x) / n, float(y) / m)
			if x > 0 and x < n:
				p.x += rng.randf_range(-0.20, 0.20) / n
			if y > 0 and y < m:
				p.y += rng.randf_range(-0.20, 0.20) / m
			pts.append(p)
	cells.clear()
	for y in m:
		for x in n:
			var poly := PackedVector2Array([pts[y * (n + 1) + x], pts[y * (n + 1) + x + 1], pts[(y + 1) * (n + 1) + x + 1], pts[(y + 1) * (n + 1) + x]])
			var cut := Geometry2D.intersect_polygons(poly, _arch())
			if cut.is_empty():
				continue
			var best: PackedVector2Array = cut[0]
			var c := Vector2.ZERO
			for p in best:
				c += p / best.size()
			if absf(_area(best)) < 0.006:                                  # (a splinter in the corner: it stays in the lead)
				cells.append({"poly": best, "mid": c, "set": true})
			else:
				cells.append({"poly": best, "mid": c, "set": false})
	tray.clear()
	var loose := range(cells.size()).filter(func(i: int) -> bool: return not cells[i]["set"])
	loose = mix(loose)
	var across := 3
	var down := ceili(loose.size() / 3.0)
	for i in loose.size():
		var at_ := TRAY.position + Vector2((i % across + 0.5) * TRAY.size.x / across, (i / across + 0.5) * TRAY.size.y / down)
		tray.append([loose[i], 2 if level > 1 and rng.randf() < (0.35 if level == 2 else 0.5) else 0, at_])
	task = [["", ""], ["Click a piece on the right, then where it belongs in the window.", "Kliknij szkiełko po prawej, a potem jego miejsce w oknie."], ["Some pieces lie upside down. Turn them: right button, or R.", "Niektóre szkiełka leżą do góry nogami. Obrócisz je prawym przyciskiem albo klawiszem R."], ["Thirty pieces of a night. Look for the lines that go on from one to the next!", "Trzydzieści kawałków nocy. Szukaj linii, które biegną z jednego na drugi!"]][level]


static func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		s += p[i].cross(p[(i + 1) % p.size()])
	return s * 0.5


## A pointed window, in 0..1
static func _arch() -> PackedVector2Array:
	var out := PackedVector2Array([Vector2(0, 1), Vector2(0, 0.34)])
	for i in range(1, 13):                                                # each side is part of a circle round the other side's foot
		var a := PI + acos(0.5) * i / 12.0
		out.append(Vector2(1.0 + cos(a), 0.34 + sin(a) * 0.34 / 0.866))
	for i in range(11, -1, -1):
		var a := PI + acos(0.5) * i / 12.0
		out.append(Vector2(-cos(a), 0.34 + sin(a) * 0.34 / 0.866))
	out.append(Vector2(1, 1))
	return out


# ------------------------------------------------------------------ the pictures
static func _picture(n: int) -> Image:
	const W := 190
	const H := 278
	var im := Image.create(W, H, true, Image.FORMAT_RGB8)
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.035
	for y in H:
		for x in W:
			var u := (x + 0.5) / W
			var v := (y + 0.5) / H
			var c: Color = [Color.BLACK, _sun(u, v), _rose(u, v), _night(u, v)][n]
			var k := 0.88 + 0.22 * noise.get_noise_2d(x, y) + 0.05 * noise.get_noise_2d(x * 4.0, y * 4.0)          # (old glass is never even)
			im.set_pixel(x, y, Color(c.r * k, c.g * k, c.b * k))
	im.generate_mipmaps()
	return im


static func _sun(u: float, v: float) -> Color:
	var d := Vector2((u - 0.5) * 0.683, v - 0.36)
	var r := d.length()
	if r < 0.115:
		return Color(1.0, 0.86, 0.22)
	var river := 0.80 + 0.035 * sin(u * 7.0)
	if v > river:                                                         # the Oder
		return Color(0.12, 0.42, 0.78) if sin((v - 0.02 * sin(u * 16.0)) * 80.0) > -0.3 else Color(0.32, 0.68, 0.92)
	if v > 0.66 + 0.06 * sin(u * 4.2 + 0.6):
		return Color(0.18, 0.56, 0.26) if v > 0.735 + 0.03 * sin(u * 6.0) else Color(0.48, 0.74, 0.24)
	if r < 0.30 and fposmod(atan2(d.y, d.x) / TAU * 12.0, 1.0) < 0.5:
		return Color(0.98, 0.56, 0.16)
	return Color(0.42, 0.76, 0.94) if r < 0.42 else Color(0.24, 0.50, 0.84)


static func _rose(u: float, v: float) -> Color:
	var d := Vector2((u - 0.5) * 0.683, v - 0.52)
	var r := d.length()
	var a := fposmod(atan2(d.y, d.x) / TAU, 1.0)
	if r < 0.055:
		return Color(1.0, 0.84, 0.24)
	if r < 0.30:
		var petal := absf(fposmod(a * 8.0, 1.0) - 0.5) * 2.0               # 1 in the middle of a petal
		if r < 0.08 + 0.20 * sqrt(maxf(0.0, petal)):
			var i := int(a * 8.0 + 0.5) % 8
			return [Color(0.86, 0.14, 0.18), Color(0.98, 0.52, 0.14), Color(0.62, 0.18, 0.58), Color(0.16, 0.44, 0.82)][i % 4] if r > 0.15 else [Color(0.98, 0.46, 0.44), Color(1.0, 0.76, 0.36), Color(0.84, 0.48, 0.80), Color(0.46, 0.74, 0.96)][i % 4]
		return Color(0.12, 0.42, 0.30)
	if r < 0.335:
		return Color(0.95, 0.74, 0.20)
	if v > 0.84:
		return Color(0.60, 0.12, 0.20) if fposmod(u * 6.0 + floorf(v * 12.0) * 0.5, 1.0) < 0.5 else Color(0.90, 0.68, 0.24)
	return Color(0.10, 0.22, 0.56) if fposmod((u + v) * 9.0, 1.0) < 0.5 else Color(0.18, 0.36, 0.72)


static func _night(u: float, v: float) -> Color:
	var m := Vector2((u - 0.70) * 0.683, v - 0.26)
	if m.length() < 0.075 and (m + Vector2(0.034, 0.012)).length() > 0.064:
		return Color(1.0, 0.93, 0.62)
	for q: Vector2 in [Vector2(0.30, 0.30), Vector2(0.50, 0.17), Vector2(0.46, 0.38), Vector2(0.17, 0.42), Vector2(0.87, 0.42)]:
		var s := Vector2((u - q.x) * 0.683, v - q.y)
		if absf(s.x) + absf(s.y) < 0.022 or absf(s.x) * absf(s.y) < 0.00005 and s.length() < 0.04:
			return Color(1.0, 0.90, 0.40)
	if v > 0.88:
		return Color(0.10, 0.20, 0.44) if sin((v + 0.01 * sin(u * 20.0)) * 95.0) > 0.0 else Color(0.70, 0.60, 0.30) if absf(u - 0.5) < 0.12 else Color(0.16, 0.34, 0.62)
	for q: Array in [[0.10, 0.34, 0.56, 0.44], [0.66, 0.90, 0.60, 0.48]]:           # two towers with red roofs
		if u > q[0] and u < q[1]:
			var mid_: float = (q[0] + q[1]) * 0.5
			if v > q[2]:
				if absf(u - mid_) < 0.030 and fposmod(v * 8.0, 1.0) < 0.42:
					return Color(1.0, 0.80, 0.26)
				return Color(0.74, 0.34, 0.20) if fposmod(v * 30.0 + floorf(u * 14.0) * 0.5, 1.0) < 0.78 else Color(0.54, 0.22, 0.14)
			if v > q[3] - 0.02 and absf(u - mid_) < (v - q[3] + 0.02) * 0.95:
				return Color(0.62, 0.12, 0.16)
	if v > 0.70:
		if absf(u - 0.5) < 0.055 and v > 0.78:
			return Color(0.98, 0.70, 0.22)
		return Color(0.88, 0.66, 0.42) if fposmod(v * 24.0 + floorf(u * 12.0) * 0.5, 1.0) < 0.8 else Color(0.66, 0.46, 0.28)
	return Color(0.09, 0.12, 0.38).lerp(Color(0.32, 0.20, 0.52), clampf(v * 1.25, 0.0, 1.0)) if fposmod(v * 7.0 + 0.4 * sin(u * 5.0), 1.0) < 0.5 else Color(0.13, 0.17, 0.46).lerp(Color(0.44, 0.26, 0.58), clampf(v * 1.25, 0.0, 1.0))


# ------------------------------------------------------------------ the hands
func _spot(i: int, from: Vector2, size_: Vector2) -> PackedVector2Array:          # a piece about its own middle
	var out := PackedVector2Array()
	for p: Vector2 in cells[i]["poly"]:
		out.append(from + (p - (cells[i]["mid"] as Vector2)) * size_)
	return out


func click(p: Vector2, right_: bool) -> void:
	if shine >= 0.0:
		return
	if right_:
		_turn(p)
		return
	if hand >= 0 and WIN.grow(16).has_point(p):
		var u := (p - WIN.position) / WIN.size
		var best := -1
		for i in cells.size():
			if Geometry2D.is_point_in_polygon(u, cells[i]["poly"]):
				best = i
		if best >= 0 and not cells[best]["set"]:
			place(hand, best)
			return
	for i in tray.size():
		if Geometry2D.is_point_in_polygon(p, _loose(i, 1.15)):
			hand = -1 if hand == i else i
			Sfx.near("tick")
			return
	hand = -1


func _loose(i: int, k := 1.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	var q: Array = tray[i]
	var small := _fit()
	for p: Vector2 in cells[q[0]]["poly"]:
		out.append((q[2] as Vector2) + ((p - (cells[q[0]]["mid"] as Vector2)) * WIN.size * small * k).rotated(PI * 0.5 * float(q[1])))
	return out


func _fit() -> float:                                                     # as big as in the window, if there's room in the box
	return [1.0, 0.72, 0.86, 0.88][level]


func _turn(p: Vector2) -> void:
	for i in tray.size():
		if Geometry2D.is_point_in_polygon(p, _loose(i, 1.15)) or i == hand and p == Vector2.INF:
			tray[i][1] = (int(tray[i][1]) + 2) % 4
			Sfx.near("tick")
			return
	if hand >= 0:
		tray[hand][1] = (int(tray[hand][1]) + 2) % 4
		Sfx.near("tick")


func place(i: int, cell: int) -> void:
	var q: Array = tray[i]
	if q[0] == cell and int(q[1]) == 0:
		cells[cell]["set"] = true
		tray.remove_at(i)
		hand = -1
		Sfx.near("glint")
		if tray.is_empty():
			shine = 0.0
			Sfx.near("bell", -6.0)
			task = ["Look: the sun's coming through!", "Popatrz: słońce świeci przez szkło!"]
	else:
		_bad = cell
		_bad_t = 0.7
		fails += 1
		Sfx.near("thunk", -6.0)
		if q[0] == cell:
			task = ["The right place, but it's upside down: right button, or R.", "Dobre miejsce, ale do góry nogami: prawy przycisk albo R."]


func _input(e: InputEvent) -> void:
	if not over and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_R:
		get_viewport().set_input_as_handled()
		_turn(Vector2.INF)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_mouse = e.position - board.position
	super(e)


func tip() -> void:                                                       # one goes in by itself
	if tray.is_empty():
		return
	var i := hand if hand >= 0 else 0
	tray[i][1] = 0
	place(i, tray[i][0])


func step(dt: float) -> void:
	_bad_t -= dt
	if shine >= 0.0:
		shine += dt
		if shine > 2.6:
			win(["The window's whole again!", "Okno znów jest całe!"], [["", ""], ["The colour isn't painted on: it's in the glass. A little copper makes it green, a little cobalt makes it blue.", "Kolor nie jest namalowany: siedzi w samym szkle. Odrobina miedzi daje zieleń, a odrobina kobaltu błękit."],
				["The strips between the pieces are lead. It's soft, so you can bend it round any shape you like.", "Paski między szkiełkami są z ołowiu. Jest miękki, więc da się go wygiąć wokół każdego kształtu."], ["The castle's chapel is more than 700 years old. People call it the Silesian Sainte-Chapelle, after the one in Paris that's nearly all window.", "Kaplica zamkowa ma ponad 700 lat. Mówią o niej „śląska Sainte-Chapelle”, bo w Paryżu stoi taka, która prawie cała jest z okien."]][level])


# ------------------------------------------------------------------ painting
func _glass(poly: PackedVector2Array, i: int, light: float) -> void:
	if Geometry2D.triangulate_polygon(poly).is_empty():
		return
	var c := Color(light, light, light)
	draw_polygon(poly, PackedColorArray([c]), cells[i]["poly"], tex)


func _lead(poly: PackedVector2Array, thick: float, col := Color(0.16, 0.17, 0.19)) -> void:
	var p := poly.duplicate()
	p.append(p[0])
	draw_polyline(p, col, thick, true)


func paint(r: Rect2) -> void:
	var a := r.position
	var move := func(p: PackedVector2Array) -> PackedVector2Array: return PackedVector2Array(Array(p).map(func(q: Vector2) -> Vector2: return a + q))
	draw_rect(Rect2(a + Vector2(10, 10), Vector2(wide - 20, high - 20)), Color("d8cdb8"))
	var arch := _arch()
	# the drawing
	label(a + Vector2(SMALL.get_center().x, 62), Words.two("The drawing", "Rysunek"), 23, UI.INK, 260)
	draw_style_box(UI.style(Color("fbf6e8"), 8, 0.0, Color("b9a67e"), 3), Rect2(a + SMALL.position - Vector2(14, 14), SMALL.size + Vector2(28, 28)))
	var small := PackedVector2Array()
	for p in arch:
		small.append(a + SMALL.position + p * SMALL.size)
	draw_polygon(small, PackedColorArray([Color.WHITE]), arch, tex)
	for c: Dictionary in cells:
		var q := PackedVector2Array()
		for p: Vector2 in c["poly"]:
			q.append(a + SMALL.position + p * SMALL.size)
		_lead(q, 1.5, Color(0.2, 0.2, 0.22, 0.55))
	# the window
	var stone := PackedVector2Array()
	for p in arch:
		stone.append(a + WIN.position + (p - Vector2(0.5, 0.55)) * (WIN.size + Vector2(34, 34)) + WIN.size * Vector2(0.5, 0.55))
	draw_colored_polygon(stone, Color("9c8f7c"))
	var glow := 0.0 if shine < 0.0 else smoothstep(0.0, 1.4, shine)
	for i in cells.size():
		var q := PackedVector2Array()
		for p: Vector2 in cells[i]["poly"]:
			q.append(a + WIN.position + p * WIN.size)
		if cells[i]["set"]:
			_glass(q, i, 0.92 + 0.45 * glow)
		else:
			draw_colored_polygon(q, Color("f0e8d6") if not (_bad == i and _bad_t > 0.0) else Color("e8a79c"))
	for i in cells.size():
		var q := PackedVector2Array()
		for p: Vector2 in cells[i]["poly"]:
			q.append(a + WIN.position + p * WIN.size)
		_lead(q, 5.0)
	if glow > 0.0:                                                         # the sun through it
		for i in 5:
			var x := a.x + WIN.position.x + WIN.size.x * (0.1 + 0.2 * i)
			draw_colored_polygon(PackedVector2Array([Vector2(x, a.y + 60), Vector2(x + 60, a.y + 60), Vector2(x + 60 - 150, a.y + high - 14), Vector2(x - 210, a.y + high - 14)]), Color(1.0, 0.92, 0.62, 0.13 * glow))
	# the box
	draw_style_box(UI.style(Color("b98f5e"), 14, 0.0, Color("7d5a34"), 5), Rect2(a + TRAY.position - Vector2(8, 4), TRAY.size + Vector2(12, 8)))
	for i in tray.size():
		if i != hand:
			_piece(i, move.call(_loose(i)))
	if hand >= 0 and hand < tray.size():
		var over_ := Rect2(Vector2.ZERO, Vector2(wide, high)).has_point(_mouse) and _mouse != Vector2.ZERO
		var at_: Vector2 = _mouse if over_ else tray[hand][2]
		var q := PackedVector2Array()
		for p: Vector2 in cells[tray[hand][0]]["poly"]:
			q.append(a + at_ + ((p - (cells[tray[hand][0]]["mid"] as Vector2)) * WIN.size).rotated(PI * 0.5 * float(tray[hand][1])))
		_piece(hand, q)
		_lead(q, 5.0, UI.GOLD)


func _piece(i: int, q: PackedVector2Array) -> void:
	var down := PackedVector2Array(Array(q).map(func(p: Vector2) -> Vector2: return p + Vector2(4, 6)))
	if not Geometry2D.triangulate_polygon(down).is_empty():
		draw_colored_polygon(down, Color(0.2, 0.12, 0.05, 0.35))
	_glass(q, tray[i][0], 1.0)
	_lead(q, 2.5)
