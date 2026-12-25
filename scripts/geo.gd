extends "res://scripts/hall.gd"
## The Silesian Geophysical Observatory (/root/Town/Geo; asked): yellow boards over a base of dark brick, three flat roofs one above the other, designed by Konrad Wachsmann, who built Einstein's summer house, too. It's been listening to the Earth
## since 1929. Built from photographs of the outside; the real one stands in ul. Chłopska, west of our map, so here it's on a field at the edge of it, by the science centre. Inside there really are Carl Mainka's old seismographs; how
## the room looks is made up. Pan Jerzy: reading earthquakes (quake_game.gd). The big screen shows how you make the floor shake: jump!

const C := Vector2(-984.0, 872.0)
const G := 10.75                               # the ground round it
const UP := 1.0
const HX := 7.4
const HZ := 4.9
const DOOR := 3.6
var _line: MeshInstance3D
var _trace := PackedFloat32Array()
var _shake := 0.0
var _was := Vector3.ZERO
var _air := 0.0
var _peak := 0.0
var _peak_t := 0.0
var _say: Label3D
var _drum: Array = []
var _bob: Node3D
var _vane: Node3D
var _t := 0.0
var _late := 0.0


static func prepare(t: Node3D) -> void:
	for j in range(int((C.y - 24.0 + t.half) / t.cell), int((C.y + 26.0 + t.half) / t.cell)):
		for i in range(int((C.x - 24.0 + t.half) / t.cell), int((C.x + 24.0 + t.half) / t.cell)):
			var q := Vector2(i * t.cell - t.half, j * t.cell - t.half) - C
			var d := q.distance_to(q.clamp(Vector2(-HX - 2.5, -HZ - 1.5), Vector2(HX + 2.5, HZ + 6.5)))
			if d < 8.0:
				var k: int = j * t.n + i
				t.hgt[k] = lerpf(G, t.hgt[k], smoothstep(0.0, 8.0, d))
	var im: Image = t._pics[0]
	var s: float = im.get_width() / (float(t.half) * 2.0)
	for q: Rect2 in [Rect2(-1040.0, 881.6, 61.0, 2.6), Rect2(C.x - HX - 0.5, C.y - HZ - 0.5, HX * 2.0 + 1.0, HZ * 2.0 + 1.0), Rect2(C.x + DOOR - 1.6, C.y + HZ, 3.2, 8.0)]:          # a path from the stop; no grass indoors
		for y in range(int((q.position.y + t.half) * s), int((q.end.y + t.half) * s) + 1):
			for x in range(int((q.position.x + t.half) * s), int((q.end.x + t.half) * s) + 1):
				im.set_pixel(x, y, Color(0, 1, 0, im.get_pixel(x, y).a))


func _step(q: Vector3) -> float:
	if absf(q.x - DOOR) > 1.5:
		return -999.0
	var z := q.z - HZ
	return F if z > -0.4 and z < 1.6 else (F - UP * (z - 1.6) / 2.0 if z >= 1.6 and z < 3.6 else -999.0)


func build() -> void:
	kind = "geo"
	F = G + UP
	position = Vector3(C.x, F, C.y)
	room = Rect2(-HX + 0.3, -HZ + 0.3, HX * 2.0 - 0.6, HZ * 2.0 - 0.6)
	high = 3.3
	door = Vector2(DOOR, HZ - 0.1)
	before = 5.2
	looks = {
		"look_old": [Vector2(-4.4, -1.6), ["The old seismographs", "Stare sejsmografy"], ["A heavy iron weight hangs here and stays still when the ground shakes. A needle on it drew what the Earth did, on paper blackened with smoke. Professor Carl Mainka built machines like these in Racibórz nearly a hundred years ago.",
			"Wisi tu ciężka żelazna bryła. Gdy ziemia drży, ona prawie stoi w miejscu, a igła rysuje drgania na okopconym papierze. Takie aparaty zbudował w Raciborzu profesor Carl Mainka prawie sto lat temu."]],
		"look_live": [Vector2(1.0, -3.0), ["The floor's listening", "Podłoga słucha"], ["Under this floor there's a sensor. Walk, run, jump: every step is on the screen! The real ones are so sensitive that they feel earthquakes in Japan.",
			"Pod tą podłogą jest czujnik. Idź, biegnij, skacz: każdy krok widać na ekranie! Prawdziwe czujniki są tak dokładne, że wyczuwają trzęsienia ziemi w Japonii."]],
		"look_globe": [Vector2(5.4, -2.2), ["A globe in pieces", "Globus z kawałków"], ["The Earth's crust is cracked into great plates that float about as fast as your fingernails grow. Where they rub against each other, the ground shakes. Poland lies far from the edges, so we're lucky.",
			"Skorupa Ziemi jest popękana na wielkie płyty. Suną mniej więcej tak szybko, jak rosną ci paznokcie. Tam, gdzie się o siebie ocierają, ziemia drży. Polska leży daleko od brzegów płyt, więc mamy szczęście."]]}
	_outside()
	_inside()
	close_up()
	for i in 10:
		for j in 7:
			blocks.append([C.x - HX - 0.6 + i * 1.78, C.y - HZ - 0.4 + j * 1.77, 0.5])
	for i in 3:                                                    # (round the shelter at the stop)
		blocks.append([-1042.2, 882.4 + i * 1.6, 0.6])
	for z: float in [6.0, 7.5]:
		for e: float in [-1.9, 1.9]:
			blocks.append([C.x + DOOR + e, C.y + z, 0.4])


func _windows(k: Kit, x: float, y: float, z: float, n: int, w: float, h: float, side: bool) -> void:          # so many panes in a row, in one pale frame; side: on the east or west wall
	var long := n * w + 0.16
	var grey := Color(0.80, 0.83, 0.86)
	var o := Vector3(x, y, z)
	var box := func(a: float, b: float, sa: float, sb: float, out: float, thick: float, col: Color, what: float) -> void:
		k.box(o + (Vector3(out, b, a) if side else Vector3(a, b, out)), Vector3(thick, sb, sa) if side else Vector3(sa, sb, thick), col, what, 0.008)
	box.call(0.0, 0.0, long, h, 0.0, 0.10, grey, Kit.PAINT)
	for i in n:
		var a := (i - (n - 1) * 0.5) * w
		for j in 3:
			for e: float in [-0.25, 0.25]:
				box.call(a + e * w * 0.86, 0.09 + j * (h - 0.14) / 3.0, w * 0.40, (h - 0.14) / 3.0 - 0.05, 0.0, 0.125, Color(0.20, 0.30, 0.40), Kit.GLAZE)


func _outside() -> void:
	var k := Kit.new()
	var boards := Color(0.80, 0.73, 0.42)
	var dark := Color(0.13, 0.12, 0.12)
	var clinker := Color(0.27, 0.17, 0.15)
	# the base
	for i in 4:
		for q: Array in [[Vector3(0, -UP - 0.3 + i * 0.32, HZ), Vector3(HX * 2.0, 0.30, 0.34)], [Vector3(0, -UP - 0.3 + i * 0.32, -HZ), Vector3(HX * 2.0, 0.30, 0.34)], [Vector3(HX, -UP - 0.3 + i * 0.32, 0), Vector3(0.34, 0.30, HZ * 2.0)], [Vector3(-HX, -UP - 0.3 + i * 0.32, 0), Vector3(0.34, 0.30, HZ * 2.0)]]:
			k.box(q[0], q[1], clinker.lightened(0.03 * float(i % 2)), Kit.BAKED, 0.012)
	# three storeys of boards, each smaller than the one below: [half x, half z, middle x, foot, top]
	for st: Array in [[HX, HZ, 0.0, 0.0, 3.55], [HX - 0.75, HZ, -0.75, 3.55, 6.55], [3.6, 2.6, -2.2, 6.55, 8.5]]:
		var hx: float = st[0]
		var hz: float = st[1]
		var mx: float = st[2]
		var y: float = st[3]
		var i := 0
		while y < float(st[4]) - 0.01:
			var c := boards.darkened(0.035 * float(absi(hash([i, int(st[3])])) % 4)).lerp(Color(0.70, 0.68, 0.46), 0.25 * float(absi(hash([i, 7])) % 2))
			for q: Array in [[Vector3(mx, y, hz), Vector3(hx * 2.0 + 0.06, 0.205, 0.30)], [Vector3(mx, y, -hz), Vector3(hx * 2.0 + 0.06, 0.205, 0.30)], [Vector3(mx + hx, y, 0), Vector3(0.30, 0.205, hz * 2.0 - 0.3)], [Vector3(mx - hx, y, 0), Vector3(0.30, 0.205, hz * 2.0 - 0.3)]]:
				if q[0].z == HZ and y < 2.35 and float(st[3]) == 0.0:          # (the doorway)
					for e: Array in [[-HX, DOOR - 0.75], [DOOR + 0.75, HX]]:
						k.box(Vector3((e[0] + e[1]) * 0.5, y, HZ), Vector3(e[1] - e[0], 0.205, 0.30), c, Kit.PAINT, 0.014)
				else:
					k.box(q[0], q[1], c, Kit.PAINT, 0.014)
			y += 0.2088
			i += 1
		k.box(Vector3(mx, st[4], 0), Vector3(hx * 2.0 + 0.55, 0.20, hz * 2.0 + 0.55), dark, Kit.PAINT, 0.02)          # a flat roof with a dark edge
	block(Vector3(0, 1.9, -HZ), Vector3(HX * 2.0, 5.8, 0.34))
	block(Vector3(-HX, 1.9, 0), Vector3(0.34, 5.8, HZ * 2.0))
	block(Vector3(HX, 1.9, 0), Vector3(0.34, 5.8, HZ * 2.0))
	block(Vector3((DOOR - 0.75 - HX) * 0.5, 1.9, HZ), Vector3(HX + DOOR - 0.75, 5.8, 0.34))
	block(Vector3((DOOR + 0.75 + HX) * 0.5, 1.9, HZ), Vector3(HX - DOOR - 0.75, 5.8, 0.34))
	block(Vector3(DOOR, 3.6, HZ), Vector3(1.5, 2.4, 0.34))
	block(Vector3(0, 5.0, 0), Vector3(HX * 2.0, 2.8, HZ * 2.0))
	_windows(k, -2.9, 0.95, HZ + 0.13, 7, 0.86, 1.45, false)
	_windows(k, 6.1, 0.95, HZ + 0.13, 1, 0.95, 1.45, false)
	_windows(k, -4.4, 4.3, HZ + 0.13, 3, 0.86, 1.45, false)
	_windows(k, -1.4, 7.0, 2.6 + 0.13, 3, 0.70, 0.95, false)
	for z: float in [-3.4, -2.1, 0.6, 1.8, 3.0]:
		_windows(k, HX + 0.13, 0.95, z, 1, 0.95, 1.45, true)
	for z: float in [-3.2, -1.1, 1.0, 3.2]:
		_windows(k, HX * 2.0 - 0.75 - HX - 0.75 + 0.13, 4.3, z, 1, 0.95, 1.45, true)
	for x: float in [-5.0, -2.0, 1.0, 4.0]:
		_windows(k, x, 0.95, -HZ - 0.13, 1, 0.95, 1.45, false)
		_windows(k, x - 0.75, 4.3, -HZ - 0.13, 1, 0.95, 1.45, false)
	# the steps, a landing, railings
	k.box(Vector3(DOOR, -UP - 0.2, HZ + 0.9), Vector3(3.0, UP + 0.18, 1.5), clinker.lightened(0.05), Kit.BAKED, 0.015)
	k.box(Vector3(DOOR, -0.05, HZ + 0.9), Vector3(3.1, 0.05, 1.6), Color(0.62, 0.61, 0.58), Kit.PAINT, 0.01)
	block(Vector3(DOOR, -0.5, HZ + 0.85), Vector3(3.1, 1.0, 1.7))
	for i in 5:
		k.box(Vector3(DOOR, -UP - 0.2, HZ + 1.8 + i * 0.4), Vector3(3.0, UP + 0.2 - (i + 0.6) * 0.18, 0.42), Color(0.62, 0.61, 0.58), Kit.PAINT, 0.01)
	var a := atan2(UP, 2.0)
	solid.append([Vector3(DOOR, -UP * 0.5 - 0.10 * cos(a), HZ + 2.68), Vector3(3.0, 0.2, 2.30), Basis(Vector3.RIGHT, a)])
	for e: float in [-1.5, 1.5]:
		k.tube([Vector3(DOOR + e, 0.95, HZ + 0.25), Vector3(DOOR + e, 0.95, HZ + 1.65), Vector3(DOOR + e, -0.05, HZ + 3.7)], 0.025, Color(0.30, 0.34, 0.38), Kit.METAL, 9)
		for q: Array in [[0.3, 0.0], [1.6, 0.0], [3.65, -UP]]:
			k.tube([Vector3(DOOR + e, q[1], HZ + q[0]), Vector3(DOOR + e, q[1] + 0.95, HZ + q[0])], 0.022, Color(0.30, 0.34, 0.38), Kit.METAL, 8)
		solid.append([Vector3(DOOR + e, 0.5, HZ + 0.95), Vector3(0.06, 1.1, 1.5)])
		solid.append([Vector3(DOOR + e, 0.0, HZ + 2.7), Vector3(0.06, 2.0, 2.1)])
	# the door stands open
	k.at_ = Transform3D(Basis(Vector3.UP, 1.75), Vector3(DOOR + 0.76, 0, HZ + 0.18))
	k.box(Vector3(-0.72, 0.02, 0), Vector3(1.42, 2.25, 0.05), Color(0.80, 0.83, 0.86), Kit.PAINT, 0.01)
	k.box(Vector3(-0.72, 0.95, 0), Vector3(1.05, 1.15, 0.065), Color(0.20, 0.30, 0.40), Kit.GLAZE, 0.01)
	k.at_ = Transform3D()
	k.box(Vector3(DOOR - 2.0, 1.45, HZ + 0.17), Vector3(1.15, 0.72, 0.03), Color(0.90, 0.90, 0.88), Kit.PAINT, 0.008)
	# on the roof: what measures the weather and the dust in the air
	k.tube([Vector3(4.2, 6.6, -2.5), Vector3(4.2, 9.6, -2.5)], 0.035, Color(0.78, 0.80, 0.82), Kit.METAL, 9)
	for x: float in [1.9, 3.0]:
		k.box(Vector3(x, 6.75, 2.8), Vector3(0.7, 0.9, 0.7), Color(0.93, 0.94, 0.95), Kit.PAINT, 0.03)
		k.turn(Vector3(x, 7.65, 2.8), [[0.20, 0.0], [0.20, 0.18], [0.0001, 0.20]], Color(0.20, 0.24, 0.30), Kit.GLAZE, 18)
	for i in 9:                                                   # the lightning wire along the edge
		k.tube([Vector3(-7.0 + i * 1.7, 6.75, HZ + 0.1), Vector3(-7.0 + i * 1.7, 7.0, HZ + 0.1)], 0.010, Color(0.4, 0.4, 0.42), Kit.METAL, 5)
	k.tube([Vector3(-7.0, 7.0, HZ + 0.1), Vector3(6.6, 7.0, HZ + 0.1)], 0.008, Color(0.4, 0.4, 0.42), Kit.METAL, 5)
	k.put(self)
	_vane = Node3D.new()
	_vane.position = Vector3(4.2, 9.6, -2.5)
	add_child(_vane)
	k = Kit.new()
	for i in 3:
		var d := Vector3(cos(TAU * i / 3.0), 0, sin(TAU * i / 3.0))
		k.tube([Vector3.ZERO, d * 0.34], 0.012, Color(0.2, 0.2, 0.22), Kit.METAL, 6)
		k.ball(d * 0.38, Vector3.ONE * 0.08, Color(0.2, 0.2, 0.22), Kit.GLAZE, 12)
	k.put(_vane)
	text("ŚLĄSKIE OBSERWATORIUM\nGEOFIZYCZNE\nw Raciborzu", Vector3(DOOR - 2.0, 1.81, HZ + 0.19), 0.0, 0.0013, Color(0.10, 0.20, 0.40))


func _inside() -> void:
	var k := Kit.new()
	var white := Color(0.74, 0.74, 0.68)
	var iron := Color(0.16, 0.22, 0.20)
	var brass := Color(0.86, 0.66, 0.26)
	var x := HX - 0.17
	var z := HZ - 0.17
	k.box(Vector3(0, -0.3, 0), Vector3(HX * 2.0, 0.3, HZ * 2.0), Color(0.44, 0.31, 0.20), Kit.WOOD, 0.01)
	block(Vector3(0, -0.15, 0), Vector3(HX * 2.0, 0.3, HZ * 2.0 + 0.4))
	for i in 24:
		k.box(Vector3(0, 0, -z + 0.2 + i * 0.4), Vector3(x * 2.0, 0.008, 0.385), Color(0.60, 0.43, 0.27).darkened(0.05 * float(absi(hash(i)) % 4)), Kit.WOOD, 0.003)
	k.box(Vector3(0, 3.3, 0), Vector3(x * 2.0, 0.1, z * 2.0), white, Kit.PAINT, 0.01)
	k.box(Vector3(0, 0, -z), Vector3(x * 2.0, 3.3, 0.05), white, Kit.PAINT, 0.006)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * x, 0, 0), Vector3(0.05, 3.3, z * 2.0), white, Kit.PAINT, 0.006)
	k.box(Vector3((DOOR - 0.75 - x) * 0.5, 0, z), Vector3(x + DOOR - 0.75, 3.3, 0.05), white, Kit.PAINT, 0.006)
	k.box(Vector3((DOOR + 0.75 + x) * 0.5, 0, z), Vector3(x - DOOR - 0.75, 3.3, 0.05), white, Kit.PAINT, 0.006)
	k.box(Vector3(DOOR, 2.35, z), Vector3(1.5, 0.95, 0.05), white, Kit.PAINT, 0.006)
	for e: float in [-0.76, 0.76]:
		k.box(Vector3(DOOR + e, 0, HZ), Vector3(0.05, 2.38, 0.44), Color(0.80, 0.83, 0.86), Kit.PAINT, 0.006)
	k.box(Vector3(DOOR, 2.33, HZ), Vector3(1.55, 0.05, 0.44), Color(0.80, 0.83, 0.86), Kit.PAINT, 0.006)
	for i in 7:                                                    # daylight in the windows
		k.box(Vector3(-2.9 + (i - 3) * 0.86, 0.98, z - 0.03), Vector3(0.76, 1.38, 0.02), Color(0.80, 0.90, 0.97), Kit.GLOW, 0.003)
	k.box(Vector3(6.1, 0.98, z - 0.03), Vector3(0.80, 1.38, 0.02), Color(0.80, 0.90, 0.97), Kit.GLOW, 0.003)
	k.box(Vector3(-2.9, 0.86, z - 0.10), Vector3(6.3, 0.05, 0.22), Color(0.94, 0.94, 0.92), Kit.PAINT, 0.01)
	# Mainka's seismographs: an iron frame, a great weight on springs, a long arm, a drum with a white line on black
	for i in 2:
		var o := Vector3(-5.6 + i * 2.6, 0, -3.1)
		k.box(o, Vector3(1.7, 0.14, 1.9), Color(0.55, 0.54, 0.52), Kit.PAINT, 0.02)
		for a: float in [-0.7, 0.7]:
			for b: float in [-0.75, 0.25]:
				k.box(o + Vector3(a, 0.14, b), Vector3(0.09, 1.95, 0.09), iron, Kit.METAL, 0.01)
			k.box(o + Vector3(a, 2.05, -0.25), Vector3(0.09, 0.09, 1.1), iron, Kit.METAL, 0.01)
		k.box(o + Vector3(0, 2.05, -0.75), Vector3(1.5, 0.09, 0.09), iron, Kit.METAL, 0.01)
		k.box(o + Vector3(0, 2.05, 0.25), Vector3(1.5, 0.09, 0.09), iron, Kit.METAL, 0.01)
		k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), o + Vector3(0.42, 0.95, -0.25))
		k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.40, 0.0], [0.42, 0.03], [0.42, 0.81], [0.40, 0.84], [0.0001, 0.84]], Color(0.30, 0.33, 0.34), Kit.METAL, 34)
		k.at_ = Transform3D()
		for a: float in [-0.3, 0.3]:
			k.tube([o + Vector3(a, 2.05, -0.25), o + Vector3(a, 1.35, -0.25)], 0.012, Color(0.7, 0.7, 0.7), Kit.METAL, 6)
		k.tube([o + Vector3(0, 0.95, 0.15), o + Vector3(0, 1.02, 0.55), o + Vector3(0, 1.10, 0.80)], [0.016, 0.010, 0.004], brass, Kit.METAL, 7)
		k.box(o + Vector3(0, 0.14, 0.78), Vector3(1.4, 0.70, 0.34), Color(0.36, 0.23, 0.13), Kit.WOOD, 0.015)
		block(o + Vector3(0, 1.0, 0.05), Vector3(1.75, 2.0, 1.9))
		var d := Node3D.new()
		d.position = o + Vector3(0, 1.0, 0.85)
		add_child(d)
		var q := Kit.new()
		q.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.55, 0, 0))
		q.turn(Vector3.ZERO, [[0.0001, 0.0], [0.16, 0.0], [0.16, 1.1], [0.0001, 1.1]], Color(0.07, 0.07, 0.08), Kit.PAINT, 30)
		q.at_ = Transform3D()
		for j in 13:                                             # the lines it has drawn
			var pts: Array = []
			for n in 15:
				var ang := TAU * n / 14.0
				pts.append(Vector3(-0.48 + j * 0.08 + (0.014 * sin(n * 5.0 + j) if j == 7 else 0.002 * sin(n * 3.0)), cos(ang) * 0.1615, sin(ang) * 0.1615))
			q.tube(pts, 0.0022, Color(0.95, 0.94, 0.88), Kit.PAINT, 4)
		q.put(d)
		_drum.append(d)
	sign_(k, "SEJSMOGRAFY\nMAINKI", Vector3(-3.0, 0, -1.55), 0.0)
	# the pendulum clock
	k.box(Vector3(-x + 0.25, 0, 0.2), Vector3(0.40, 2.35, 0.62), Color(0.32, 0.19, 0.10), Kit.WOOD, 0.02)
	k.box(Vector3(-x + 0.46, 0.35, 0.2), Vector3(0.02, 1.10, 0.42), Color(0.12, 0.07, 0.04), Kit.WOOD, 0.004)
	k.at_ = Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-x + 0.455, 1.92, 0.2))
	k.turn(Vector3.ZERO, [[0.23, 0.0], [0.21, 0.02], [0.0001, 0.02]], Color(0.96, 0.94, 0.86), Kit.GLAZE, 30)
	k.at_ = Transform3D()
	for i in 12:
		k.box(Vector3(-x + 0.478, 1.92 + cos(TAU * i / 12.0) * 0.18 - 0.01, 0.2 + sin(TAU * i / 12.0) * 0.18), Vector3(0.006, 0.02, 0.02), Color(0.1, 0.08, 0.06), Kit.PAINT, 0.001)
	k.tube([Vector3(-x + 0.482, 1.92, 0.2), Vector3(-x + 0.482, 2.03, 0.13)], 0.006, Color(0.1, 0.08, 0.06), Kit.PAINT, 5)
	k.tube([Vector3(-x + 0.482, 1.92, 0.2), Vector3(-x + 0.482, 1.98, 0.35)], 0.005, Color(0.1, 0.08, 0.06), Kit.PAINT, 5)
	block(Vector3(-x + 0.25, 1.1, 0.2), Vector3(0.45, 2.2, 0.65))
	# the big screen, and a plate in the floor
	k.box(Vector3(1.0, 1.05, -z + 0.08), Vector3(3.6, 1.75, 0.10), Color(0.05, 0.06, 0.08), Kit.PAINT, 0.02)
	k.box(Vector3(1.0, 1.12, -z + 0.14), Vector3(3.44, 1.60, 0.01), Color(0.03, 0.10, 0.12), Kit.GLAZE, 0.003)
	for i in 9:
		k.box(Vector3(1.0, 1.22 + i * 0.16, -z + 0.148), Vector3(3.36, 0.004, 0.002), Color(0.10, 0.36, 0.34), Kit.GLOW, 0.0)
	k.turn(Vector3(1.0, 0.006, -2.6), [[0.90, 0.0], [0.86, 0.012], [0.0001, 0.012]], Color(0.20, 0.50, 0.66), Kit.METAL, 40)
	k.turn(Vector3(1.0, 0.018, -2.6), [[0.64, 0.0], [0.60, 0.002], [0.0001, 0.002]], Color(0.92, 0.76, 0.24), Kit.PAINT, 40)
	# a globe with its plates
	var gl := Vector3(5.6, 0, -3.4)
	k.turn(gl, [[0.44, 0.0], [0.40, 0.05], [0.07, 0.12], [0.06, 0.60], [0.10, 0.64]], Color(0.36, 0.23, 0.13), Kit.WOOD, 22)
	k.ball(gl + Vector3(0, 1.28, 0), Vector3.ONE * 0.60, Color(0.20, 0.44, 0.70), Kit.GLAZE, 34)
	block(gl + Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 1.0))
	var r := RandomNumberGenerator.new()
	r.seed = 4
	for i in 13:                                                   # land, roughly round
		var u := asin(clampf(r.randf_range(-0.8, 0.9), -1, 1))
		var v := r.randf() * TAU
		for j in 7:
			var uu := u + r.randf_range(-0.22, 0.22)
			var vv := v + r.randf_range(-0.26, 0.26)
			var n := Vector3(cos(uu) * cos(vv), sin(uu), cos(uu) * sin(vv))
			k.at_ = Transform3D(Basis(Quaternion(Vector3.UP, n)), gl + Vector3(0, 1.28, 0) + n * 0.592)
			k.ball(Vector3.ZERO, Vector3(0.12, 0.014, 0.10), Color(0.46, 0.62, 0.30).lerp(Color(0.78, 0.68, 0.42), 0.35 * float(i % 3)), Kit.SOFT, 12)
	k.at_ = Transform3D()
	for i in 6:                                                    # the cracks between the plates, glowing
		var ax := Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)).normalized()
		var side := ax.cross(Vector3.UP).normalized()
		var fw := ax.cross(side)
		var pts: Array = []
		for j in 22:
			var an := j * 0.13 + i
			var n := (side * cos(an) + fw * sin(an) + ax * 0.10 * sin(j * 1.9 + i)).normalized()
			pts.append(gl + Vector3(0, 1.28, 0) + n * 0.612)
		k.tube(pts, 0.009, Color(1.0, 0.46, 0.14), Kit.GLOW, 5)
	k.at_ = Transform3D(Basis(Vector3.BACK, -0.41), gl + Vector3(0, 1.28, 0))
	k.at_ = Transform3D()
	var ring: Array = []
	for j in 19:
		var an := PI * j / 18.0 - PI * 0.5
		ring.append(gl + Vector3(0, 1.28, 0) + Vector3(cos(an) * 0.68, sin(an) * 0.68, 0).rotated(Vector3.BACK, -0.41))
	k.tube(ring, 0.022, brass, Kit.METAL, 8)
	# Pan Jerzy's desk with the computers
	k.box(Vector3(-1.0, 0.70, 3.1), Vector3(2.6, 0.05, 0.9), Color(0.72, 0.56, 0.38), Kit.WOOD, 0.01)
	for a: float in [-1.2, 1.2]:
		k.box(Vector3(-1.0 + a, 0, 3.1), Vector3(0.06, 0.70, 0.8), Color(0.66, 0.67, 0.70), Kit.METAL, 0.01)
	block(Vector3(-1.0, 0.45, 3.1), Vector3(2.6, 0.9, 0.9))
	for i in 2:
		k.box(Vector3(-1.6 + i * 0.95, 0.75, 3.2), Vector3(0.24, 0.02, 0.18), Color(0.12, 0.13, 0.15), Kit.PAINT, 0.004)
		k.box(Vector3(-1.6 + i * 0.95, 0.75, 3.25), Vector3(0.05, 0.16, 0.03), Color(0.12, 0.13, 0.15), Kit.PAINT, 0.004)
		k.box(Vector3(-1.6 + i * 0.95, 0.88, 3.24), Vector3(0.80, 0.48, 0.03), Color(0.12, 0.13, 0.15), Kit.PAINT, 0.008)
		k.box(Vector3(-1.6 + i * 0.95, 0.90, 3.222), Vector3(0.75, 0.43, 0.006), Color(0.10, 0.30, 0.44) if i == 0 else Color(0.90, 0.92, 0.94), Kit.GLOW, 0.001)
		for j in 5:
			var pts: Array = []
			for n in 22:
				pts.append(Vector3(-1.95 + i * 0.95 + n * 0.032, 0.96 + j * 0.075 + 0.028 * sin(n * 2.3 + j) * exp(-pow((n - 8.0 - j) / 4.0, 2.0)), 3.215))
			k.tube(pts, 0.0024, Color(0.70, 0.95, 0.90) if i == 0 else Color(0.80, 0.20, 0.16), Kit.GLOW, 4)
	k.box(Vector3(-1.0, 0.75, 2.85), Vector3(0.44, 0.02, 0.15), Color(0.80, 0.81, 0.82), Kit.PAINT, 0.004)
	k.turn(Vector3(0.05, 0.75, 2.95), [[0.036, 0.0], [0.040, 0.09], [0.036, 0.09], [0.0001, 0.07]], Color(0.86, 0.30, 0.20), Kit.GLAZE, 16)
	# posters
	for q: Array in [[Vector3(x - 0.05, 1.05, -0.9), Color(0.14, 0.30, 0.46)], [Vector3(x - 0.05, 1.05, 1.0), Color(0.66, 0.34, 0.16)]]:
		k.box(q[0], Vector3(0.02, 1.35, 1.55), Color(0.96, 0.95, 0.90), Kit.PAINT, 0.004)
		k.box(q[0] + Vector3(-0.008, 1.05, 0), Vector3(0.02, 0.24, 1.47), q[1], Kit.PAINT, 0.003)
	for i in 5:                                                    # what's inside the Earth
		k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x - 0.062 - i * 0.003, 1.62, -0.9))
		k.turn(Vector3.ZERO, [[0.46 - i * 0.09, 0.0], [0.46 - i * 0.09, 0.003], [0.0001, 0.003]], [Color(0.42, 0.56, 0.32), Color(0.62, 0.30, 0.16), Color(0.84, 0.42, 0.16), Color(0.96, 0.66, 0.20), Color(1.0, 0.90, 0.50)][i], Kit.PAINT, 34)
	k.at_ = Transform3D()
	k.put(self)
	text("CO JEST W ŚRODKU ZIEMI?", Vector3(x - 0.075, 2.22, -0.9), -PI * 0.5, 0.0016)
	text("GDY ZIEMIA DRŻY", Vector3(x - 0.075, 2.22, 1.0), -PI * 0.5, 0.0019)
	text("1. Schowaj się pod stół.\n2. Trzymaj się go mocno.\n3. Z dala od okien!\n4. Poczekaj, aż ustanie.", Vector3(x - 0.075, 1.68, 1.0), -PI * 0.5, 0.0016, Color(0.20, 0.14, 0.10))
	text("SKOCZ!  (Spacja)", Vector3(1.0, 3.04, -z + 0.10), 0.0, 0.0034, Color(0.10, 0.30, 0.46))
	_say = text("", Vector3(1.0, 1.25, -z + 0.165), 0.0, 0.0020, Color(1.0, 0.86, 0.36))
	_bob = Node3D.new()
	_bob.position = Vector3(-x + 0.475, 1.42, 0.2)
	add_child(_bob)
	k = Kit.new()
	k.tube([Vector3.ZERO, Vector3(0, -0.80, 0)], 0.008, brass, Kit.METAL, 6)
	k.at_ = Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(0, -0.84, 0))
	k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.09, 0.006], [0.0001, 0.012]], brass, Kit.METAL, 22)
	k.at_ = Transform3D()
	k.put(_bob)
	for q: Vector3 in [Vector3(-4.0, 2.8, 0.5), Vector3(3.4, 2.8, 0.8), Vector3(0.8, 2.8, -2.0)]:
		lamp(q, 0.95, 8.0, Color(1.0, 0.95, 0.86))
	_line = MeshInstance3D.new()
	_line.mesh = ImmediateMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.45, 1.0, 0.72)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_line.material_override = m
	_line.position = Vector3(1.0, 1.92, -z + 0.158)
	add_child(_line)
	_trace.resize(170)


func _process(dt: float) -> void:
	if not near_you():
		return
	_t += dt
	_vane.rotation.y = _t * 3.0
	_bob.rotation.x = 0.13 * sin(_t * PI)
	for d: Node3D in _drum:
		d.rotation.x = _t * 0.05
	var p: Vector3 = town.walker.global_position
	var v := (p - _was) / maxf(dt, 0.001)
	_was = p
	if holds(p + Vector3.UP * 0.5) and v.length() < 30.0:
		if not town.walker.is_on_floor():
			_air = maxf(_air, 0.05) + dt
		elif _air > 0.0:
			if _air > 0.25:
				_shake = 1.0                                          # down you come
				Sfx.near("thunk", -6.0)
			_air = 0.0
		_shake = maxf(_shake, 0.06 * Vector2(v.x, v.z).length())
	_shake = maxf(0.0, _shake - dt * (0.9 if _shake > 0.4 else 0.5))
	if _shake > _peak:
		_peak = _shake
		_peak_t = 3.0
	_peak_t -= dt
	if _peak_t < 0.0:
		_peak = 0.0
	_late += dt
	if _late < 0.04:
		return
	_late = 0.0
	_trace.remove_at(0)
	_trace.append(_shake * sin(_t * 47.0) * randf_range(0.7, 1.0) + randf_range(-0.012, 0.012))
	_say.text = "" if _peak < 0.1 else Words.two(["Footsteps", "Somebody's running!", "BOOM! What a jump!"][0 if _peak < 0.25 else (1 if _peak < 0.6 else 2)], ["Kroki", "Ktoś biegnie!", "BUM! Ale skok!"][0 if _peak < 0.25 else (1 if _peak < 0.6 else 2)])
	if p.distance_to(position) > 16.0:
		return
	var im: ImmediateMesh = _line.mesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in _trace.size():
		var x := -1.66 + 3.32 * i / (_trace.size() - 1.0)
		var y := clampf(_trace[i], -1.0, 1.0) * 0.58
		im.surface_add_vertex(Vector3(x, y - 0.009, 0))
		im.surface_add_vertex(Vector3(x, y + 0.009, 0))
	im.surface_end()


func inner(from: Vector3, to: Vector3) -> Array:                       # between the desk and the machines
	var a := _local(from)
	var b := _local(to)
	if maxf(a.x, b.x) > 0.6 and minf(a.x, b.x) < -2.6:
		var pts: Array = [at(1.0, 0, 0.9), at(-2.6, 0, 0.9)]
		if a.x < b.x:
			pts.reverse()
		return [from, Vector3(pts[0].x, from.y, pts[0].z), Vector3(pts[1].x, from.y, pts[1].z), to]
	return [from, to]


func talk(_who: String) -> void:
	var s := int(town.life.stars.get("jerzy", 0))
	var ways: Array = []
	for i in 3:
		var mark := "★  " if s > i else "☆  "
		ways.append([mark + ["What was that?", "How far away?", "Where was it?"][i], mark + ["Co to było?", "Jak daleko?", "Gdzie to było?"][i], town.hud.how.bind("quake%d" % (i + 1), _quake.bind(i + 1))])
	if town.life.sun_minute() > 1200.0:                                # after dark: up to the telescope
		var st := int(town.life.stars.get("sky", 0))
		ways.clear()
		for i in 3:
			ways.append([("★  " if st > i else "☆  ") + ["The Plough", "Cassiopeia and the Swan", "Orion, among many stars"][i], ("★  " if st > i else "☆  ") + ["Wielki Wóz", "Kasjopeja i Łabędź", "Orion wśród wielu gwiazd"][i], town.hud.how.bind("sky", _sky.bind(i + 1))])
		town.hud.ask(["The night sky", "Nocne niebo"], ["The Earth's quiet tonight. Come up on the roof, I'll show you the stars!", "Ziemia dziś śpi. Chodź na dach, pokażę ci gwiazdy!"], ways)
		return
	town.hud.ask(["Reading earthquakes", "Czytanie trzęsień ziemi"], ["This house has listened to the Earth since 1929. The needle has just moved. Can you tell me what it was?", "Ten dom słucha Ziemi od 1929 roku. Igła właśnie drgnęła! Powiesz mi, co to było?"], ways)


func _sky(level: int) -> void:
	var g: Control = load("res://scripts/stars_game.gd").new()
	g.level = level
	town.hud.play(g, true)


func _quake(level: int) -> void:
	var g: Control = load("res://scripts/quake_game.gd").new()
	g.level = level
	town.hud.play(g, true)
