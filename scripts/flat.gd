extends Node3D
## Your flat on the Rynek (/root/Town/Flat; asked): the kitchen, a table with Grandma's letter, a bed, and ten shelves for sixty foods. The room itself is the house's (rooms.gd SHOPS "home"): this is what's in it.
## Everything's in the room's own directions: x to the right as you come in, -z further in, y up from its floor. An empty place on a shelf shows the shape of what's missing.
##   offer(p): what F does here      put(foods): they go up on their shelves      The more foods there are, the more of a home it is (_grow()).

const Kit := preload("res://scripts/kit.gd")
const Food := preload("res://scripts/food.gd")
const Foods := preload("res://scripts/data/foods.gd")
const Words := preload("res://scripts/data/words.gd")
const PINE := Color(0.72, 0.52, 0.32)
const OAK := Color(0.50, 0.33, 0.19)
const WHITE := Color(0.93, 0.92, 0.88)
const SAGE := Color(0.52, 0.62, 0.52)
const UNIT := 1.26                    # one shelf's width
const BIG := 1.22                     # food a little larger than life

var town: Node3D
var s := 1.0                          # which side the door's on: 1 right, -1 left
var half := 4.9
var deep := 10.4
var _places := {}                     # food -> where it stands
var _shown := {}                      # food -> what's standing there now
var _grown: Array[Node3D] = []
var _letter: Node3D
var _cat: Node3D
var _t := 0.0
var lamps: Array[OmniLight3D] = []


func at(v: float, y: float, u: float) -> Vector3:
	return Vector3(v, y, -u)


func build() -> void:
	var f: Dictionary = town.rooms.flat
	transform = Transform3D(Basis(f["z"], Vector3.UP, -(f["x"] as Vector3)), f["o"])
	half = f["half"]
	deep = f["deep"]
	s = signf(f["dv"])
	_walls(f)
	_shelves()
	_kitchen()
	_table()
	_bed()
	_lamps(f["high"])
	_dear_things()


func _solid(v: float, u: float, wide: float, long: float, high: float) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = Vector3(wide, high, long)
	c.shape = x
	b.position = at(v, high * 0.5, u)
	b.add_child(c)
	add_child(b)


## Floorboards, a skirting board, beams, curtains, a coat hook and a doormat
func _walls(f: Dictionary) -> void:
	var k := Kit.new()
	var n := 42
	for i in n:                                                    # boards, straight in from the door
		var w := 2.0 * half / n
		var j := 0
		var u := 0.12
		while u < deep - 0.01:
			var l := minf(deep - u, 2.1 + 0.45 * float(absi(hash([i, j])) % 4) - (0.9 if j == 0 and i % 2 == 0 else 0.0))
			k.box(at(-half + (i + 0.5) * w, 0.002, u + l * 0.5), Vector3(w - 0.005, 0.016, l - 0.005), Color(0.60, 0.42, 0.25).darkened(0.05 * float(absi(hash([i, j, 3])) % 5)), Kit.WOOD, 0.004)
			u += l
			j += 1
	var cream := Color(0.95, 0.89, 0.76)                             # one coat of paint over the old walls, and a stencilled line along it
	for x: float in [-1.0, 1.0]:
		k.box(at(x * (half - 0.005), 0.0, deep * 0.5 + 0.17), Vector3(0.012, 3.55, deep - 0.34), cream, Kit.PAINT, 0.001)
		k.box(at(x * (half - 0.013), 2.52, deep * 0.5 + 0.17), Vector3(0.006, 0.035, deep - 0.34), Color(0.76, 0.28, 0.22), Kit.PAINT, 0.001)
	k.box(at(0, 0.0, deep - 0.005), Vector3(half * 2.0, 3.55, 0.012), cream, Kit.PAINT, 0.001)
	var hole := absf(f["dv"])                                          # and the front wall, round the door and the window
	for q: Array in [[-half, -hole - 1.28], [-hole + 1.28, hole - 1.28], [hole + 1.28, half]]:
		k.box(at((q[0] + q[1]) * 0.5, 0.0, 0.350), Vector3(q[1] - q[0], 3.24, 0.014), cream, Kit.PAINT, 0.001)
	k.box(at(0, 3.245, 0.350), Vector3(half * 2.0, 0.305, 0.014), cream, Kit.PAINT, 0.001)
	k.box(at(0, 2.52, deep - 0.013), Vector3(half * 2.0, 0.035, 0.006), Color(0.76, 0.28, 0.22), Kit.PAINT, 0.001)
	for i in 41:                                                       # little hearts and leaves on the back wall, over the line
		var x := -half + 0.24 + i * (half * 2.0 - 0.48) / 40.0
		if i % 2 == 0:
			for e: float in [-1.0, 1.0]:
				k.ball(at(x + e * 0.021, 2.632, deep - 0.013), Vector3(0.026, 0.026, 0.004), Color(0.80, 0.20, 0.18), Kit.PAINT, 12)
			k.ball(at(x, 2.606, deep - 0.013), Vector3(0.020, 0.032, 0.004), Color(0.80, 0.20, 0.18), Kit.PAINT, 12)
		else:
			for e: float in [-1.0, 1.0]:
				k.ball(at(x + e * 0.034, 2.625, deep - 0.013), Vector3(0.034, 0.012, 0.004), Color(0.28, 0.48, 0.30), Kit.PAINT, 12)
	for q: Array in [[1.0, 1.62, 1.75, 0.62, 0.46, 0], [1.0, 2.35, 1.62, 0.40, 0.52, 1], [0.0, -3.9, 1.35, 0.66, 0.50, 2], [0.0, 3.9, 1.35, 0.66, 0.50, 3]]:          # pictures: [side wall 1 or back 0, where, how high, wide, tall, which]
		_picture(k, q)
	for x: float in [-half + 0.02, half - 0.02]:
		k.box(at(x, 0.018, deep * 0.5 + 0.2), Vector3(0.03, 0.12, deep - 0.5), WHITE, Kit.PAINT, 0.008)
	k.box(at(0, 0.018, deep - 0.02), Vector3(half * 2.0, 0.12, 0.03), WHITE, Kit.PAINT, 0.008)
	for i in 5:
		k.box(at(0, 3.30, 1.1 + i * 2.05), Vector3(half * 2.0, 0.24, 0.20), OAK.darkened(0.12), Kit.WOOD, 0.02)
	var wv := -float(f["dv"])                                      # the window: a rail and two curtains, geraniums on the sill
	k.tube([at(wv - 1.55, 3.12, 0.52), at(wv + 1.55, 3.12, 0.52)], 0.018, OAK, Kit.WOOD)
	for e: float in [-1.0, 1.0]:
		k.ball(at(wv + e * 1.58, 3.12, 0.52), Vector3.ONE * 0.035, OAK, Kit.WOOD)
		for i in 5:
			var x := wv + e * (1.42 - i * 0.075)
			k.tube([at(x, 3.10, 0.52), at(x, 2.2, 0.53), at(x + e * 0.02, 1.0, 0.52), at(x, 0.66, 0.53)], [0.036, 0.046, 0.050, 0.054], Color(0.80, 0.26, 0.22) if i % 2 == 0 else Color(0.76, 0.22, 0.19), Kit.CLOTH, 10)
	for i in 3:
		var p := at(wv - 0.62 + i * 0.62, 0.64, 0.80)
		k.turn(p, [[0.055, 0.0], [0.075, 0.10], [0.082, 0.10], [0.082, 0.13], [0.070, 0.13], [0.066, 0.115], [0.0001, 0.112]], Color(0.72, 0.36, 0.22), Kit.BAKED, 20)
		for j in 11:
			var a := j * 2.4
			var r := 0.03 + 0.012 * float(j % 5)
			var h := 0.20 + 0.022 * float(j % 6)
			k.tube([p + Vector3(0, 0.11, 0), p + Vector3(cos(a) * r * 1.6, h, sin(a) * r * 1.6)], 0.004, Color(0.30, 0.48, 0.20), Kit.SOFT, 6)
			k.ball(p + Vector3(cos(a) * r * 1.6, h, sin(a) * r * 1.6), Vector3(0.030, 0.012, 0.028), Color(0.26, 0.48, 0.20), Kit.SOFT, 9)
			if j % 2 == 0:
				for q in 4:
					k.ball(p + Vector3(cos(a) * r * 1.5 + 0.014 * cos(q * 1.6), h + 0.045, sin(a) * r * 1.5 + 0.014 * sin(q * 1.6)), Vector3.ONE * 0.014, [Color(0.88, 0.14, 0.20), Color(0.95, 0.45, 0.55), Color(0.96, 0.94, 0.92)][i], Kit.SOFT, 8)
	k.box(at(f["dv"], 0.018, 1.0), Vector3(1.3, 0.018, 0.75), Color(0.46, 0.36, 0.24), Kit.CLOTH, 0.008)          # the doormat
	k.put(self)


## A picture in a frame: the castle by the river, a cockerel, hills, the column on the Rynek; as a child would paint them
func _picture(k: Kit, q: Array) -> void:
	k.at_ = Transform3D(Basis(Vector3.UP, -s * PI * 0.5 if q[0] > 0.5 else 0.0), at(s * (half - 0.03), q[2], q[1]) if q[0] > 0.5 else at(q[1], q[2], deep - 0.03))
	var w: float = q[3]
	var h: float = q[4]
	k.box(Vector3.ZERO, Vector3(w, h, 0.03), Color(0.70, 0.50, 0.26), Kit.WOOD, 0.012)
	k.box(Vector3(0, 0.04, 0.012), Vector3(w - 0.08, h - 0.08, 0.012), Color(0.66, 0.82, 0.94), Kit.PAINT, 0.002)
	var z := 0.0195
	match int(q[5]):
		0:                                                             # the castle and the river
			k.box(Vector3(0, 0.04, z), Vector3(w - 0.08, 0.12, 0.004), Color(0.24, 0.48, 0.74), Kit.PAINT, 0.001)
			k.box(Vector3(0, 0.15, z), Vector3(w - 0.08, 0.05, 0.005), Color(0.36, 0.60, 0.28), Kit.PAINT, 0.001)
			k.box(Vector3(0.02, 0.19, z), Vector3(0.30, 0.09, 0.005), Color(0.94, 0.84, 0.62), Kit.PAINT, 0.001)
			k.box(Vector3(0.02, 0.28, z), Vector3(0.32, 0.035, 0.006), Color(0.80, 0.30, 0.20), Kit.PAINT, 0.001)
			k.box(Vector3(-0.17, 0.19, z), Vector3(0.07, 0.17, 0.006), Color(0.82, 0.44, 0.30), Kit.PAINT, 0.001)
			k.ball(Vector3(0.20, 0.36, z), Vector3(0.032, 0.032, 0.004), Color(1.0, 0.82, 0.22), Kit.PAINT, 16)
			for i in 4:
				k.box(Vector3(-0.07 + i * 0.06, 0.215, z + 0.003), Vector3(0.018, 0.030, 0.004), Color(0.25, 0.30, 0.45), Kit.PAINT, 0.001)
		1:                                                             # a cockerel, as on folk paper cut-outs
			k.box(Vector3(0, 0.04, 0.0185), Vector3(w - 0.08, h - 0.08, 0.004), Color(0.97, 0.95, 0.88), Kit.PAINT, 0.001)
			k.ball(Vector3(0, 0.22, z), Vector3(0.075, 0.060, 0.005), Color(0.84, 0.18, 0.16), Kit.PAINT, 18)
			k.ball(Vector3(-0.065, 0.31, z), Vector3(0.028, 0.050, 0.005), Color(0.95, 0.66, 0.16), Kit.PAINT, 14)
			k.ball(Vector3(-0.072, 0.365, z), Vector3(0.028, 0.026, 0.006), Color(0.95, 0.66, 0.16), Kit.PAINT, 14)
			k.ball(Vector3(-0.068, 0.395, z), Vector3(0.022, 0.014, 0.006), Color(0.84, 0.14, 0.14), Kit.PAINT, 12)
			k.ball(Vector3(-0.080, 0.370, z + 0.004), Vector3(0.005, 0.005, 0.004), Color(0.1, 0.1, 0.1), Kit.PAINT, 8)
			for i in 5:
				k.tube([Vector3(0.055, 0.225, z), Vector3(0.10, 0.27 + i * 0.022, z), Vector3(0.145, 0.24 + i * 0.030, z)], [0.006, 0.012, 0.006], [Color(0.20, 0.50, 0.32), Color(0.24, 0.42, 0.74), Color(0.95, 0.70, 0.18)][i % 3], Kit.PAINT, 7)
			for e: float in [-0.02, 0.025]:
				k.tube([Vector3(e, 0.17, z), Vector3(e, 0.10, z)], 0.005, Color(0.95, 0.66, 0.16), Kit.PAINT, 6)
		2:                                                             # hills with a tree
			for i in 3:
				k.ball(Vector3(-0.16 + i * 0.16, 0.05, z), Vector3(0.16, 0.12 + 0.03 * (i % 2), 0.004 + i * 0.0015), Color(0.34, 0.60, 0.28).lightened(0.12 * i), Kit.PAINT, 22)
			k.box(Vector3(0.12, 0.15, z), Vector3(0.018, 0.10, 0.008), Color(0.42, 0.28, 0.16), Kit.PAINT, 0.001)
			k.ball(Vector3(0.12, 0.29, z), Vector3(0.07, 0.065, 0.008), Color(0.22, 0.50, 0.22), Kit.PAINT, 18)
		_:                                                             # the column, between two houses
			k.box(Vector3(0, 0.04, z), Vector3(w - 0.08, 0.06, 0.004), Color(0.80, 0.76, 0.68), Kit.PAINT, 0.001)
			for e: float in [-1.0, 1.0]:
				k.box(Vector3(e * 0.20, 0.09, z), Vector3(0.14, 0.18, 0.005), Color(0.95, 0.78, 0.46) if e < 0.0 else Color(0.72, 0.80, 0.62), Kit.PAINT, 0.001)
				k.box(Vector3(e * 0.20, 0.27, z), Vector3(0.16, 0.04, 0.006), Color(0.78, 0.30, 0.22), Kit.PAINT, 0.001)
			k.box(Vector3(0, 0.09, z), Vector3(0.075, 0.06, 0.007), Color(0.93, 0.92, 0.88), Kit.PAINT, 0.001)
			k.box(Vector3(0, 0.15, z), Vector3(0.028, 0.20, 0.007), Color(0.93, 0.92, 0.88), Kit.PAINT, 0.001)
			k.ball(Vector3(0, 0.375, z), Vector3(0.018, 0.030, 0.007), Color(0.95, 0.80, 0.34), Kit.PAINT, 12)
	k.at_ = Transform3D()


# ------------------------------------------------------------------ the shelves
## Five on each side: a cupboard with two doors, a board over it, a name over that. Three foods stand on the cupboard, three on the board
func _shelves() -> void:
	for i in 10:
		var side := s if i < 5 else -s
		var u := 3.35 + (i % 5) * (UNIT + 0.02) if i < 5 else 9.12 - (i % 5) * (UNIT + 0.02)
		var n := Node3D.new()
		add_child(n)
		n.position = at(side * (half - 0.03), 0.018, u)
		n.rotation.y = -side * PI * 0.5                               # (its front looks into the room: +z)
		_unit(n, Foods.SHELVES[i])
	_solid(s * (half - 0.24), 3.35 + 2.0 * (UNIT + 0.02), 0.48, UNIT * 5.0 + 0.1, 2.2)
	_solid(-s * (half - 0.24), 9.12 - 2.0 * (UNIT + 0.02), 0.48, UNIT * 5.0 + 0.1, 2.2)


func _unit(n: Node3D, shelf: Array) -> void:
	var k := Kit.new()
	var w := UNIT
	k.box(Vector3(0, 0, 0.225), Vector3(w - 0.06, 0.06, 0.38), SAGE.darkened(0.35), Kit.PAINT, 0.006)
	k.box(Vector3(0, 0.06, 0.225), Vector3(w, 0.76, 0.42), SAGE, Kit.PAINT, 0.012)
	for e: float in [-1.0, 1.0]:                                       # doors, with a panel and a knob
		var x := e * w * 0.247
		k.box(Vector3(x, 0.105, 0.441), Vector3(w * 0.47, 0.67, 0.022), SAGE.lightened(0.07), Kit.PAINT, 0.007)
		k.box(Vector3(x, 0.175, 0.450), Vector3(w * 0.35, 0.53, 0.014), SAGE.darkened(0.05), Kit.PAINT, 0.006)
		k.ball(Vector3(e * 0.055, 0.46, 0.470), Vector3.ONE * 0.017, Color(0.82, 0.62, 0.28), Kit.METAL, 14)
	k.box(Vector3(0, 0.82, 0.235), Vector3(w + 0.012, 0.035, 0.47), PINE, Kit.WOOD, 0.010)
	k.box(Vector3(0, 0.855, 0.020), Vector3(w - 0.03, 1.13, 0.022), PINE.lightened(0.16), Kit.WOOD, 0.004)          # boards at the back
	for e: float in [-1.0, 1.0]:
		k.box(Vector3(e * (w * 0.5 - 0.018), 0.855, 0.155), Vector3(0.034, 1.15, 0.29), PINE, Kit.WOOD, 0.008)
	k.box(Vector3(0, 1.36, 0.160), Vector3(w - 0.05, 0.028, 0.28), PINE, Kit.WOOD, 0.008)
	k.box(Vector3(0, 1.99, 0.170), Vector3(w + 0.03, 0.045, 0.34), PINE, Kit.WOOD, 0.012)
	k.box(Vector3(0, 1.86, 0.295), Vector3(w - 0.05, 0.13, 0.022), PINE.lightened(0.05), Kit.WOOD, 0.008)
	k.put(n)
	_word([shelf[1], shelf[2]], n, Vector3(0, 1.925, 0.309), 0.00092, Color(0.30, 0.17, 0.08))
	var all := Foods.on(shelf[0])
	for i in all.size():
		var id: String = all[i]
		var y := 0.856 if i < 3 else 1.389
		var p := Node3D.new()
		p.position = Vector3((i % 3 - 1) * 0.375, y, 0.215 if i < 3 else 0.170)
		n.add_child(p)
		_places[id] = p
		var l := _word(Foods.LIST[id]["name"], n, Vector3(p.position.x, y - 0.0165 if i < 3 else y - 0.0148, 0.4735 if i < 3 else 0.3035), 0.00036, Color(0.25, 0.14, 0.07))
		l.visibility_range_end = 5.0
		if not Foods.LIST[id].has("price"):                          # not in the town yet: a little wooden sign with its name
			l.modulate.a = 0.45


func _word(text: Array, on: Node3D, p: Vector3, px: float, col: Color) -> Label3D:
	var l := Label3D.new()
	l.text = Words.pick(text)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 72
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.position = p
	l.visibility_range_end = 14.0
	on.add_child(l)
	return l


## What stands on the shelves: the real thing, or the shape of what's missing
func fill(home: Array) -> void:
	for id: String in _places:
		var want := "real" if id in home else ("ghost" if Food.has(id) else "")
		if str(_shown.get(id, "")) == want:
			continue
		_shown[id] = want
		for c in _places[id].get_children():
			c.queue_free()
		if want != "":
			var m: Node3D = Food.model(id, want == "ghost")
			m.scale = Vector3.ONE * BIG
			_places[id].add_child(m)
	_grow(home.size())
	_burek()
	photos()


func put(foods: Array) -> void:
	fill(town.life.home)
	for i in foods.size():
		var p: Node3D = _places[foods[i]]
		var m: Node3D = p.get_child(p.get_child_count() - 1)
		m.scale = Vector3.ONE * 0.01
		m.position.y = 0.25
		var t := create_tween()
		t.tween_interval(0.35 * i)
		t.tween_callback(func() -> void: Sfx.at("thunk", p.global_position, -8.0))
		t.tween_property(m, "scale", Vector3.ONE * BIG * 1.18, 0.22)
		t.parallel().tween_property(m, "position:y", 0.0, 0.26).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.tween_property(m, "scale", Vector3.ONE * BIG, 0.15)


# ------------------------------------------------------------------ the kitchen, along the back wall
func _kitchen() -> void:
	var k := Kit.new()
	var u := deep - 0.34
	var top := Color(0.66, 0.48, 0.30)
	for q: Array in [[-2.05, 1.55], [2.0, 1.65]]:                       # cupboards left and right of the stove
		var x := float(q[0])
		var w := float(q[1])
		k.box(at(x, 0.018, u), Vector3(w - 0.05, 0.08, 0.52), Color(0.25, 0.24, 0.22), Kit.PAINT, 0.004)
		k.box(at(x, 0.098, u), Vector3(w, 0.76, 0.58), WHITE, Kit.PAINT, 0.010)
		var n := 3
		for i in n:
			var dx := x + (i - 1) * w / n
			k.box(at(dx, 0.125, u - 0.296), Vector3(w / n - 0.02, 0.50, 0.022), WHITE.lightened(0.3), Kit.PAINT, 0.007)
			k.box(at(dx, 0.655, u - 0.296), Vector3(w / n - 0.02, 0.17, 0.022), WHITE.lightened(0.3), Kit.PAINT, 0.007)
			k.tube([at(dx - 0.055, 0.74, u - 0.306), at(dx - 0.05, 0.74, u - 0.335), at(dx + 0.05, 0.74, u - 0.335), at(dx + 0.055, 0.74, u - 0.306)], 0.006, Color(0.72, 0.72, 0.74), Kit.METAL, 8)
			k.tube([at(dx + 0.10, 0.50, u - 0.306), at(dx + 0.10, 0.51, u - 0.335), at(dx + 0.10, 0.60, u - 0.335), at(dx + 0.10, 0.61, u - 0.306)], 0.006, Color(0.72, 0.72, 0.74), Kit.METAL, 8)
		k.box(at(x, 0.858, u - 0.01), Vector3(w + 0.02, 0.04, 0.63), top, Kit.WOOD, 0.010)
	for i in 34:                                                       # tiles on the wall behind it all
		for j in 4:
			var c := WHITE.lightened(0.4) if (i + j) % 5 != 0 else Color(0.36, 0.52, 0.74)
			k.box(at(-2.85 + i * 0.172, 0.905 + j * 0.172, deep - 0.012), Vector3(0.166, 0.166, 0.016), c, Kit.GLAZE, 0.006)
	# the stove: a white tiled one, with a black top and an oven
	k.box(at(-0.05, 0.018, u + 0.0), Vector3(2.0, 0.10, 0.70), Color(0.22, 0.21, 0.20), Kit.PAINT, 0.01)
	k.box(at(-0.05, 0.118, u + 0.0), Vector3(1.96, 0.72, 0.68), Color(0.86, 0.86, 0.80), Kit.PAINT, 0.006)
	for i in 10:
		for j in 4:
			if i in [1, 2, 3, 4] and j < 3:
				continue
			k.box(at(-0.05 - 0.98 + 0.098 + i * 0.196, 0.124 + j * 0.180, u - 0.345), Vector3(0.188, 0.172, 0.022), Color(0.20, 0.44, 0.36).lightened(0.03 * float(absi(hash([i, j])) % 4)), Kit.GLAZE, 0.010)
	k.box(at(-0.445, 0.135, u - 0.350), Vector3(0.76, 0.50, 0.03), Color(0.12, 0.12, 0.13), Kit.METAL, 0.010)          # the oven's door
	k.box(at(-0.445, 0.235, u - 0.366), Vector3(0.50, 0.24, 0.012), Color(0.06, 0.06, 0.07), Kit.GLAZE, 0.006)
	k.tube([at(-0.76, 0.575, u - 0.36), at(-0.75, 0.575, u - 0.40), at(-0.14, 0.575, u - 0.40), at(-0.13, 0.575, u - 0.36)], 0.011, Color(0.80, 0.62, 0.30), Kit.METAL, 10)
	k.box(at(-0.05, 0.838, u - 0.005), Vector3(2.02, 0.035, 0.74), Color(0.10, 0.10, 0.11), Kit.METAL, 0.012)
	for x: float in [-0.65, -0.05, 0.55]:
		k.turn(at(x, 0.872, u), [[0.150, 0.0], [0.150, 0.006], [0.115, 0.007], [0.112, 0.004], [0.070, 0.004], [0.067, 0.007], [0.0001, 0.007]], Color(0.17, 0.17, 0.18), Kit.METAL, 28)
	# a sink with a tap
	k.box(at(2.0, 0.890, u - 0.02), Vector3(0.62, 0.020, 0.46), Color(0.80, 0.81, 0.82), Kit.METAL, 0.008)
	k.box(at(2.0, 0.905, u - 0.02), Vector3(0.50, 0.008, 0.34), Color(0.40, 0.41, 0.43), Kit.METAL, 0.003)
	k.tube([at(2.0, 0.90, u + 0.21), at(2.0, 1.12, u + 0.21), at(2.0, 1.19, u + 0.16), at(2.0, 1.19, u + 0.05), at(2.0, 1.14, u + 0.02)], 0.014, Color(0.82, 0.83, 0.85), Kit.METAL, 12)
	# a board for hanging pots, a kettle, jars with spoons
	k.tube([at(-1.0, 1.78, deep - 0.07), at(1.0, 1.78, deep - 0.07)], 0.013, Color(0.80, 0.62, 0.30), Kit.METAL, 10)
	for i in 5:
		var x := -0.8 + i * 0.4
		k.tube([at(x, 1.80, deep - 0.085), at(x, 1.72, deep - 0.095)], 0.005, Color(0.3, 0.3, 0.3), Kit.METAL, 6)
		if i % 2 == 0:                                                   # a pan, seen from below
			k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at(x, 1.46, deep - 0.075))
			k.turn(Vector3.ZERO, [[0.10, 0.0], [0.115, 0.012], [0.125, 0.045], [0.121, 0.045], [0.108, 0.012], [0.0001, 0.008]], Color(0.74, 0.38, 0.22), Kit.METAL, 24)
			k.at_ = Transform3D()
			k.tube([at(x, 1.58, deep - 0.09), at(x, 1.74, deep - 0.09)], 0.009, Color(0.28, 0.2, 0.14), Kit.WOOD, 8)
		else:
			k.tube([at(x, 1.74, deep - 0.09), at(x, 1.52, deep - 0.09)], 0.008, PINE, Kit.WOOD, 8)
			k.ball(at(x, 1.47, deep - 0.09), Vector3(0.032, 0.048, 0.010), PINE, Kit.WOOD, 14)
	k.turn(at(-2.35, 0.898, u + 0.05), [[0.055, 0.0], [0.062, 0.01], [0.066, 0.14], [0.060, 0.16], [0.056, 0.16], [0.054, 0.13], [0.0001, 0.02]], Color(0.30, 0.48, 0.72), Kit.GLAZE, 22)
	for i in 4:
		var a := i * 1.7
		k.tube([at(-2.35, 0.95, u + 0.05), at(-2.35 + cos(a) * 0.06, 1.20 + 0.02 * i, u + 0.05 + sin(a) * 0.05)], 0.006, PINE, Kit.WOOD, 7)
		k.ball(at(-2.35 + cos(a) * 0.064, 1.225 + 0.02 * i, u + 0.05 + sin(a) * 0.054), Vector3(0.022, 0.032, 0.008), PINE, Kit.WOOD, 12)
	k.box(at(-1.80, 0.898, u - 0.02), Vector3(0.42, 0.022, 0.28), PINE.lightened(0.1), Kit.WOOD, 0.008)              # a board to cut on
	k.put(self)
	_solid(0.0, u, 5.75, 0.70, 0.95)


# ------------------------------------------------------------------ table, bed, lamps
const TABLE := 5.7
func _table() -> void:
	var k := Kit.new()
	k.box(at(0, 0.725, TABLE), Vector3(1.9, 0.045, 1.05), PINE, Kit.WOOD, 0.014)
	k.box(at(0, 0.645, TABLE), Vector3(1.66, 0.08, 0.82), PINE.darkened(0.1), Kit.WOOD, 0.008)
	for x: float in [-0.80, 0.80]:
		for z: float in [-0.39, 0.39]:
			k.turn(at(x, 0.018, TABLE + z), [[0.024, 0.0], [0.034, 0.04], [0.026, 0.09], [0.036, 0.30], [0.040, 0.48], [0.030, 0.52], [0.042, 0.55], [0.042, 0.63]], PINE, Kit.WOOD, 16)
	k.put(self)
	_solid(0.0, TABLE, 1.9, 1.05, 0.77)
	_letter = Node3D.new()
	add_child(_letter)
	k = Kit.new()
	k.at_ = Transform3D(Basis(Vector3.UP, 0.25), at(-0.35, 0.771, TABLE - 0.16))
	k.box(Vector3.ZERO, Vector3(0.30, 0.004, 0.21), Color(0.97, 0.94, 0.86), Kit.PAINT, 0.001)
	k.box(Vector3(0.02, 0.004, 0.01), Vector3(0.22, 0.003, 0.155), Color(0.96, 0.86, 0.70), Kit.PAINT, 0.001)
	k.turn(Vector3(0.02, 0.0065, 0.01), [[0.022, 0.0], [0.020, 0.004], [0.0001, 0.005]], Color(0.76, 0.10, 0.12), Kit.GLAZE, 16)
	k.put(_letter)


## Chairs, one at a side
func _chair(k: Kit, v: float, u: float, turn: float) -> void:
	k.at_ = Transform3D(Basis(Vector3.UP, turn), at(v, 0.018, u))
	for x: float in [-0.18, 0.18]:
		k.tube([Vector3(x, 0, 0.18), Vector3(x * 0.95, 0.44, 0.17)], [0.017, 0.020], OAK, Kit.WOOD, 10)
		k.tube([Vector3(x, 0, -0.18), Vector3(x * 0.95, 0.44, -0.17), Vector3(x * 0.98, 0.95, -0.24)], [0.017, 0.020, 0.016], OAK, Kit.WOOD, 10)
	k.box(Vector3(0, 0.43, 0), Vector3(0.43, 0.030, 0.42), OAK, Kit.WOOD, 0.012)
	k.cushion(Vector3(0, 0.485, 0), Vector3(0.39, 0.06, 0.38), Color(0.82, 0.28, 0.24), Kit.CLOTH)
	for y: float in [0.62, 0.74, 0.86]:
		k.box(Vector3(0, y, -0.185 - (y - 0.44) * 0.14), Vector3(0.36, 0.055, 0.018), OAK, Kit.WOOD, 0.007)
	k.at_ = Transform3D()


const BED := 1.95
func _bed() -> void:
	var k := Kit.new()
	var v := -s * (half - 0.62)
	k.box(at(v, 0.10, BED), Vector3(1.05, 0.22, 1.98), PINE, Kit.WOOD, 0.015)
	for q: Array in [[BED - 1.02, 0.72], [BED + 1.02, 1.02]]:                # foot and head
		k.box(at(v, 0.018, q[0]), Vector3(1.10, q[1], 0.055), PINE, Kit.WOOD, 0.022)
	k.box(at(v, 0.31, BED), Vector3(0.98, 0.15, 1.92), WHITE.lightened(0.4), Kit.CLOTH, 0.055)
	k.box(at(v, 0.345, BED - 0.24), Vector3(1.06, 0.175, 1.42), Color(0.30, 0.46, 0.68), Kit.CLOTH, 0.075)          # the quilt, with a red border
	k.box(at(v, 0.352, BED + 0.50), Vector3(1.065, 0.178, 0.16), Color(0.94, 0.93, 0.90), Kit.CLOTH, 0.07)
	k.cushion(at(v, 0.52, BED + 0.72), Vector3(0.74, 0.19, 0.44), WHITE.lightened(0.5), Kit.CLOTH)
	k.put(self)
	_solid(v, BED, 1.1, 2.1, 0.55)


func _lamps(high: float) -> void:
	var k := Kit.new()
	for q: Array in [[0.0, TABLE], [0.0, 8.6], [-s * 2.6, 2.3]]:
		var p := at(q[0], high - 1.02, q[1])
		k.tube([p + Vector3.UP * 1.02, p + Vector3.UP * 0.2], 0.006, Color(0.15, 0.13, 0.12), Kit.PAINT, 6)
		k.turn(p, [[0.200, 0.0], [0.205, 0.008], [0.150, 0.085], [0.062, 0.150], [0.036, 0.200], [0.0001, 0.205]], Color(0.94, 0.80, 0.56), Kit.CLOTH, 30)
		k.turn(p, [[0.190, 0.004], [0.140, 0.080], [0.055, 0.140]], Color(1.0, 0.90, 0.70), Kit.GLOW, 30)
		k.ball(p + Vector3.UP * 0.055, Vector3.ONE * 0.045, Color(1.0, 0.86, 0.60), Kit.GLOW, 14)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.85, 0.64)
		l.light_energy = 1.5
		l.omni_range = 7.5
		l.omni_attenuation = 1.1
		l.position = p - Vector3.UP * 0.05
		add_child(l)
		lamps.append(l)
	k.put(self)


## What hangs in a Polish home (asked): the big white and red flag with the eagle, a crucifix, and a portrait of John Paul II
func _dear_things() -> void:
	var F := load("res://scripts/folk.gd")
	var im := Image.create(960, 600, true, Image.FORMAT_RGB8)          # the flag: white over red, the arms in the middle of the white
	im.fill(Color(0.96, 0.96, 0.95))
	im.fill_rect(Rect2i(0, 300, 960, 300), Color(0.83, 0.10, 0.20))
	var e: Image = F.eagle_picture(Color(0.83, 0.10, 0.20), Color(0.98, 0.98, 0.97))
	e.clear_mipmaps()
	var gold := Color(0.93, 0.74, 0.22)
	for q: Array in [[Rect2i(168, 52, 48, 12)], [Rect2i(168, 40, 9, 14)], [Rect2i(187, 34, 10, 20)], [Rect2i(207, 40, 9, 14)]]:          # his crown, beak and claws are gold
		e.fill_rect(q[0], gold)
	for j in range(88, 108):
		for i in range(135, 172):
			if e.get_pixel(i, j).g > 0.6:
				e.set_pixel(i, j, gold)
	for j in range(322, 372):
		for i in e.get_width():
			if (i < 158 or i > 226) and e.get_pixel(i, j).g > 0.6:
				e.set_pixel(i, j, gold)
	e.resize(208, 260, Image.INTERPOLATE_LANCZOS)
	for j in 260:
		for i in 208:                                                # a shield: square at the top, round and pointed below
			var x := absf(i - 103.5) / 104.0
			var y := j / 260.0
			if y < 0.62 or x < sqrt(maxf(0.0, 1.0 - pow((y - 0.62) / 0.38, 2.0))) * (1.0 - 0.10 * (y - 0.62)):
				var rim := x > 0.955 or y < 0.018 or (y > 0.62 and x > sqrt(maxf(0.0, 1.0 - pow((y - 0.62) / 0.36, 2.0))) - 0.045)
				im.set_pixel(376 + i, 20 + j, gold if rim else e.get_pixel(i, j))
	im.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var w := 2.0
	var h := 1.25
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(1)
	var p := func(i: int, j: int) -> void:                            # it hangs from a rod, in soft folds
		var a := i / 40.0
		var b := j / 14.0
		st.set_uv(Vector2(a, b))
		st.add_vertex(at((a - 0.5) * w, 3.22 - b * h, deep - 0.055 - 0.016 * sin(a * 21.0) * (0.35 + 0.65 * b) - 0.012 * b))
	for i in 40:
		for j in 14:
			for q: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]:
				p.call(q[0], q[1])
	st.generate_normals()
	st.set_material(m)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	add_child(mi)
	var k := Kit.new()
	k.tube([at(-w * 0.5 - 0.08, 3.23, deep - 0.055), at(w * 0.5 + 0.08, 3.23, deep - 0.055)], 0.014, OAK, Kit.WOOD, 10)
	for s2: float in [-1.0, 1.0]:
		k.ball(at(s2 * (w * 0.5 + 0.09), 3.23, deep - 0.055), Vector3.ONE * 0.026, Color(0.93, 0.76, 0.34), Kit.METAL, 14)
	# the crucifix, on the wall between the door and the window: a dark cross, the figure in bronze
	var o := at(0.0, 2.02, 0.372)
	k.at_ = Transform3D(Basis(Vector3.UP, PI), o)
	k.box(Vector3(0, 0, 0), Vector3(0.050, 0.62, 0.026), OAK.darkened(0.25), Kit.WOOD, 0.006)
	k.box(Vector3(0, 0.405, 0), Vector3(0.38, 0.050, 0.026), OAK.darkened(0.25), Kit.WOOD, 0.006)
	k.box(Vector3(0, 0.545, 0.014), Vector3(0.085, 0.034, 0.006), Color(0.90, 0.84, 0.68), Kit.PAINT, 0.002)
	var bronze := Color(0.70, 0.52, 0.28)
	k.tube([Vector3(0, 0.455, 0.026), Vector3(0, 0.400, 0.029), Vector3(0.004, 0.330, 0.028), Vector3(0.002, 0.285, 0.028)], [0.013, 0.025, 0.020, 0.022], bronze, Kit.METAL, 12)
	k.ball(Vector3(0.012, 0.478, 0.036), Vector3(0.017, 0.021, 0.018), bronze, Kit.METAL, 14)
	for s2: float in [-1.0, 1.0]:
		k.tube([Vector3(s2 * 0.018, 0.428, 0.028), Vector3(s2 * 0.085, 0.428, 0.022), Vector3(s2 * 0.158, 0.436, 0.018)], [0.010, 0.0085, 0.006], bronze, Kit.METAL, 9)
		k.tube([Vector3(s2 * 0.010, 0.285, 0.030), Vector3(0.010 + s2 * 0.007, 0.200, 0.042), Vector3(s2 * 0.004, 0.115, 0.022)], [0.014, 0.011, 0.008], bronze, Kit.METAL, 9)
	k.ball(Vector3(0.001, 0.282, 0.032), Vector3(0.028, 0.022, 0.018), bronze.lightened(0.12), Kit.METAL, 14)
	# John Paul II in a gilded frame, his name under it
	k.at_ = Transform3D(Basis(Vector3.UP, PI), at(-0.78, 1.42, 0.372))
	k.box(Vector3.ZERO, Vector3(0.58, 0.70, 0.035), Color(0.80, 0.62, 0.28), Kit.METAL, 0.014)
	k.box(Vector3(0, 0.035, 0.012), Vector3(0.50, 0.62, 0.028), Color(0.93, 0.90, 0.82), Kit.PAINT, 0.004)
	k.box(Vector3(0, -0.075, 0.0), Vector3(0.34, 0.055, 0.012), Color(0.80, 0.62, 0.28), Kit.METAL, 0.004)
	k.at_ = Transform3D()
	k.put(self)
	var l := _word(["John Paul II", "Jan Paweł II"], self, at(-0.78, 1.373, 0.386), 0.00042, Color(0.22, 0.13, 0.06))
	l.rotation.y = PI
	var face: Texture2D = town.hud_pics().portrait("pope", 0)
	if face:
		var qm := QuadMesh.new()
		qm.size = Vector2(0.44, 0.55)
		var pm := StandardMaterial3D.new()
		pm.albedo_texture = face
		pm.roughness = 0.5
		qm.material = pm
		var pi_ := MeshInstance3D.new()
		pi_.mesh = qm
		pi_.position = at(-0.78, 1.765, 0.404)
		pi_.rotation.y = PI
		add_child(pi_)


## The cat on your bed, and Burek
func pet(p: Vector3) -> Array:
	if not inside(p):
		return []
	if _cat and is_instance_valid(_cat) and _cat.global_position.distance_to(p) < 2.0:
		return ["pet:cat", "Stroke the cat", "Pogłaszcz kota"]
	if _dog and _dog.global_position.distance_to(p) < 1.7:
		return ["pet:dog", "Stroke Burek", "Pogłaszcz Burka"]
	return []


func stroke(who: String) -> void:
	town.walker.hands.work("Give it", 1.2)
	get_tree().create_timer(1.2).timeout.connect(func() -> void: town.walker.hands.work("", 0.0))
	Sfx.near("purr" if who == "cat" else "dog", -8.0)
	var i := randi() % 3
	if who == "cat":
		town.hud.tell(["Purrrr. The cat doesn't even open an eye.", "The cat stretches, and takes up a little more of your bed.", "The cat bumps its head against your hand. More!"][i], ["Mrrrr. Kot nawet nie otwiera oka.", "Kot się przeciąga i zajmuje jeszcze więcej twojego łóżka.", "Kot trąca głową twoją rękę. Jeszcze!"][i])
	else:
		town.hud.tell(["Burek wags his tail so hard that his whole back wags too.", "Burek gives you his paw. Nobody's taught him that!", "Burek leans against your leg and sighs. He's happy."][i], ["Burek merda ogonem tak mocno, że merda cały Burek.", "Burek podaje ci łapę. Nikt go tego nie uczył!", "Burek opiera się o twoją nogę i wzdycha. Jest szczęśliwy."][i])


# ------------------------------------------------------------------ more and more of a home
func _grow(n: int) -> void:
	for g in _grown:
		g.queue_free()
	_grown.clear()
	_hands.clear()
	_cat = null
	var k := Kit.new()
	if n >= 1:                                                         # a chair for you
		_chair(k, 0.0, TABLE - 0.86, 0.0)
	if n >= 3:                                                         # more chairs, a round rug
		_chair(k, 0.0, TABLE + 0.86, PI)
		_chair(k, -1.28, TABLE, PI * 0.5)
		_chair(k, 1.28, TABLE, -PI * 0.5)
		for q: Array in [[1.95, 0.0, Color(0.62, 0.16, 0.18)], [1.72, 0.004, Color(0.90, 0.80, 0.60)], [1.56, 0.008, Color(0.24, 0.36, 0.54)], [0.95, 0.012, Color(0.90, 0.80, 0.60)], [0.82, 0.016, Color(0.62, 0.16, 0.18)]]:
			k.turn(at(0, 0.018 + float(q[1]), TABLE), [[q[0], 0.0], [q[0], 0.005], [float(q[0]) - 0.02, 0.008], [0.0001, 0.008]], q[2], Kit.CLOTH, 48)
	if n >= 6:                                                         # the stove's warm: a kettle, a pot, and a cloth on the table with a jug of flowers
		var u := deep - 0.34
		k.turn(at(-0.65, 0.879, u), [[0.115, 0.0], [0.130, 0.02], [0.130, 0.15], [0.124, 0.155], [0.128, 0.16], [0.06, 0.185], [0.0001, 0.190]], Color(0.78, 0.20, 0.16), Kit.GLAZE, 28)
		k.ball(at(-0.65, 1.075, u), Vector3(0.02, 0.014, 0.02), Color(0.1, 0.1, 0.1), Kit.GLAZE, 12)
		for e: float in [-1.0, 1.0]:
			k.tube([at(-0.65 + e * 0.128, 0.985, u), at(-0.65 + e * 0.165, 0.995, u - 0.02), at(-0.65 + e * 0.165, 0.995, u + 0.02), at(-0.65 + e * 0.128, 0.985, u)], 0.008, Color(0.1, 0.1, 0.1), Kit.GLAZE, 8)
		k.turn(at(0.55, 0.879, u), [[0.095, 0.0], [0.112, 0.02], [0.108, 0.08], [0.070, 0.13], [0.040, 0.142], [0.0001, 0.146]], Color(0.92, 0.90, 0.84), Kit.GLAZE, 26)
		k.tube([at(0.64, 0.93, u), at(0.70, 0.97, u), at(0.725, 1.02, u)], [0.016, 0.012, 0.009], Color(0.92, 0.90, 0.84), Kit.GLAZE, 10)
		k.tube([at(0.47, 1.00, u), at(0.48, 1.10, u), at(0.55, 1.135, u), at(0.62, 1.10, u), at(0.63, 1.00, u)], 0.008, Color(0.16, 0.12, 0.1), Kit.WOOD, 8)
		k.box(at(0, 0.768, TABLE), Vector3(1.10, 0.004, 0.62), Color(0.96, 0.95, 0.92), Kit.CLOTH, 0.001)
		for e: float in [-1.0, 1.0]:
			k.box(at(0, 0.7725, TABLE + e * 0.26), Vector3(1.10, 0.002, 0.035), Color(0.80, 0.18, 0.18), Kit.CLOTH, 0.0008)
		k.turn(at(0.12, 0.774, TABLE + 0.02), [[0.045, 0.0], [0.065, 0.03], [0.060, 0.09], [0.038, 0.13], [0.046, 0.16], [0.042, 0.158], [0.034, 0.13], [0.0001, 0.12]], Color(0.28, 0.42, 0.66), Kit.GLAZE, 22)
		for i in 9:                                                    # poppies, cornflowers and daisies
			var a := i * 2.4
			var e := at(0.12 + cos(a) * (0.05 + 0.012 * (i % 3)), 1.06 + 0.03 * float(i % 4), TABLE + 0.02 + sin(a) * 0.08)
			k.tube([at(0.12, 0.90, TABLE + 0.02), e], 0.003, Color(0.32, 0.50, 0.20), Kit.SOFT, 5)
			for q in 6:
				k.ball(e + Vector3(cos(q * 1.05) * 0.017, 0.004, sin(q * 1.05) * 0.017), Vector3(0.013, 0.008, 0.013), [Color(0.88, 0.14, 0.10), Color(0.25, 0.36, 0.82), Color(0.97, 0.96, 0.92)][i % 3], Kit.SOFT, 8)
			k.ball(e + Vector3.UP * 0.006, Vector3.ONE * 0.009, [Color(0.1, 0.08, 0.08), Color(0.2, 0.2, 0.5), Color(0.95, 0.76, 0.18)][i % 3], Kit.SOFT, 8)
	if n >= 12:                                                        # a string of paper flags across the room, and a radio playing
		var pts: Array = []
		for i in 25:
			var x := lerpf(-half + 0.1, half - 0.1, i / 24.0)
			pts.append(at(x, 3.05 - 0.38 * (1.0 - pow(x / half, 2.0)), 4.15))
		k.tube(pts, 0.006, Color(0.9, 0.9, 0.85), Kit.CLOTH, 6)
		for i in range(1, 24):
			var p: Vector3 = pts[i]
			k.box(p + Vector3(0, -0.20, 0), Vector3(0.20, 0.19, 0.006), [Color(0.84, 0.16, 0.18), Color(0.95, 0.94, 0.90), Color(0.95, 0.74, 0.20), Color(0.26, 0.50, 0.74)][i % 4], Kit.CLOTH, 0.002)
		k.box(at(2.52, 0.898, deep - 0.30), Vector3(0.34, 0.20, 0.13), Color(0.62, 0.32, 0.16), Kit.WOOD, 0.03)
		k.box(at(2.46, 0.925, deep - 0.369), Vector3(0.18, 0.145, 0.012), Color(0.86, 0.78, 0.60), Kit.CLOTH, 0.006)
		for y: float in [0.955, 1.03]:
			k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), at(2.62, y, deep - 0.366))
			k.turn(Vector3.ZERO, [[0.022, 0.0], [0.020, 0.016], [0.0001, 0.017]], Color(0.93, 0.86, 0.70), Kit.GLAZE, 16)
			k.at_ = Transform3D()
	if n >= 15:                                                        # garlic, onions and dried mushrooms on the beam
		for q: Array in [[-1.55, 0], [-1.25, 1], [1.30, 2], [1.60, 0], [1.88, 1]]:
			var o := at(q[0], 3.30, 7.25 + 0.13)
			k.tube([o, o - Vector3.UP * 0.86], 0.006, Color(0.80, 0.70, 0.46), Kit.CLOTH, 6)
			for i in 11 if q[1] < 2 else 15:
				var a := i * 2.2
				var y := 0.14 + 0.066 * i if q[1] < 2 else 0.08 + 0.053 * i
				match int(q[1]):
					0: k.ball(o + Vector3(cos(a) * 0.035, -y, sin(a) * 0.035), Vector3(0.036, 0.034, 0.036), Color(0.95, 0.92, 0.86).darkened(0.03 * (i % 3)), Kit.SOFT, 12)
					1: k.ball(o + Vector3(cos(a) * 0.042, -y, sin(a) * 0.042), Vector3(0.044, 0.040, 0.044), Color(0.78, 0.46, 0.18).darkened(0.06 * (i % 3)), Kit.GLAZE, 12)
					_: k.ball(o + Vector3(cos(a) * 0.012, -y, sin(a) * 0.012), Vector3(0.040, 0.010, 0.032), Color(0.52, 0.36, 0.22).lightened(0.07 * (i % 4)), Kit.CLOTH, 10)
	if n >= 35:                                                        # a cuckoo clock (_clock_hands())
		k.at_ = Transform3D(Basis(Vector3.UP, PI), at(CLOCK.x, CLOCK.y, 0.372))
		k.box(Vector3.ZERO, Vector3(0.26, 0.30, 0.13), OAK.darkened(0.18), Kit.WOOD, 0.012)
		for e: float in [-1.0, 1.0]:
			k.tube([Vector3(e * 0.21, 0.27, 0.0), Vector3(0, 0.44, 0.0)], 0.022, OAK.darkened(0.30), Kit.WOOD, 6)
			k.tube([Vector3(e * 0.21, 0.27, 0.06), Vector3(0, 0.44, 0.06)], 0.022, OAK.darkened(0.30), Kit.WOOD, 6)
			k.tube([Vector3(e * 0.06, 0.0, 0.03), Vector3(e * 0.06, -0.34 - 0.10 * e, 0.03)], 0.0035, Color(0.85, 0.70, 0.35), Kit.METAL, 5)
			k.ball(Vector3(e * 0.06, -0.38 - 0.10 * e, 0.03), Vector3(0.020, 0.050, 0.020), Color(0.45, 0.30, 0.18), Kit.WOOD, 12)
		k.box(Vector3(0, 0.29, 0.055), Vector3(0.085, 0.085, 0.02), Color(0.30, 0.20, 0.13), Kit.WOOD, 0.004)          # his little door, and him
		k.ball(Vector3(0, 0.325, 0.085), Vector3(0.018, 0.020, 0.030), Color(0.35, 0.55, 0.75), Kit.PAINT, 12)
		k.ball(Vector3(0, 0.347, 0.103), Vector3(0.013, 0.013, 0.013), Color(0.35, 0.55, 0.75), Kit.PAINT, 10)
		k.ball(Vector3(0, 0.345, 0.120), Vector3(0.004, 0.004, 0.009), Color(0.95, 0.70, 0.18), Kit.PAINT, 6)
		k.ball(Vector3(0, 0.145, 0.066), Vector3(0.095, 0.095, 0.006), Color(0.96, 0.93, 0.84), Kit.PAINT, 28)
		for i in 12:
			k.box(Vector3(sin(i * TAU / 12.0) * 0.080, 0.145 + cos(i * TAU / 12.0) * 0.080 - 0.005, 0.072), Vector3(0.006, 0.010, 0.003), Color(0.25, 0.15, 0.08), Kit.PAINT, 0.001)
		k.at_ = Transform3D()
		_hands.clear()
		for q: Array in [[0.046, 0.009], [0.070, 0.006]]:
			var h := Node3D.new()
			add_child(h)
			_grown.append(h)
			h.transform = Transform3D(Basis(Vector3.UP, PI), at(CLOCK.x, CLOCK.y + 0.145, 0.372 + 0.0745))
			var hk := Kit.new()
			hk.box(Vector3(0, -0.008, 0), Vector3(q[1], q[0] + 0.008, 0.002), Color(0.15, 0.10, 0.08), Kit.PAINT, 0.0008)
			hk.put(h)
			_hands.append(h)
	var cups := 0                                                         # a golden cup on top of the shelves for every friend whose hardest game you've beaten
	for who: String in town.life.People.FRIENDS:
		if int(town.life.stars.get(who, 0)) >= 3:
			var side := s if cups % 2 == 0 else -s                          # (left, right, left: twenty-seven on each side)
			var p := at(side * (half - 0.22), 2.053, 3.05 + 0.240 * float(cups / 2) + (0.25 if side < 0.0 else 0.0))
			var gold := Color(0.95, 0.74, 0.24)
			k.turn(p, [[0.055, 0.0], [0.060, 0.012], [0.060, 0.030], [0.030, 0.036], [0.016, 0.060], [0.016, 0.085], [0.045, 0.105], [0.068, 0.140], [0.076, 0.190], [0.071, 0.190], [0.060, 0.140], [0.0001, 0.115]], gold, Kit.METAL, 26)
			for e: float in [-1.0, 1.0]:
				k.tube([p + Vector3(0, 0.175, e * 0.072), p + Vector3(0, 0.180, e * 0.105), p + Vector3(0, 0.145, e * 0.112), p + Vector3(0, 0.118, e * 0.058)], 0.007, gold, Kit.METAL, 8)
			var l := _word(town.life.People.name_of(who), self, p + Vector3(-side * 0.0615, 0.020, 0), 0.00022, Color(0.25, 0.13, 0.05))
			l.rotation.y = -side * PI * 0.5
			_grown.append(l)
			cups += 1
	if n >= 1 or cups > 0:
		_grown.append(k.put(self))
	if n >= 9:                                                         # a cat has moved in, and sleeps on your bed
		_cat = Node3D.new()
		add_child(_cat)
		_grown.append(_cat)
		_cat.position = at(-s * (half - 0.66), 0.545, BED - 0.52)
		_cat.rotation.y = -s * 1.1
		var c := Kit.new()
		var fur := Color(0.80, 0.50, 0.24)
		c.ball(Vector3(0, 0.055, 0), Vector3(0.150, 0.085, 0.120), fur, Kit.CLOTH, 24, 0.02)
		c.ball(Vector3(0.105, 0.075, 0.075), Vector3(0.062, 0.052, 0.056), fur.lightened(0.06), Kit.CLOTH, 20)
		c.ball(Vector3(0.140, 0.060, 0.108), Vector3(0.028, 0.022, 0.024), Color(0.96, 0.92, 0.86), Kit.CLOTH, 14)
		c.ball(Vector3(0.157, 0.068, 0.124), Vector3(0.007, 0.005, 0.006), Color(0.86, 0.46, 0.46), Kit.SOFT, 8)
		for e: float in [-1.0, 1.0]:
			c.turn(Vector3(0.105 + e * 0.030, 0.112, 0.075 - e * 0.030), [[0.022, 0.0], [0.012, 0.022], [0.0001, 0.042]], fur.darkened(0.06), Kit.CLOTH, 10, Vector2(1.0, 0.7))
			c.tube([Vector3(0.132 + e * 0.021, 0.088, 0.112 - e * 0.021), Vector3(0.139 + e * 0.027, 0.083, 0.106 - e * 0.027)], 0.0022, Color(0.12, 0.08, 0.06), Kit.PAINT, 5)
		c.tube([Vector3(-0.12, 0.04, 0.03), Vector3(-0.115, 0.034, 0.105), Vector3(-0.04, 0.032, 0.145), Vector3(0.05, 0.032, 0.150), Vector3(0.10, 0.032, 0.135)], [0.030, 0.028, 0.026, 0.024, 0.016], fur.darkened(0.12), Kit.CLOTH, 12)
		for i in 4:                                                    # stripes over the back
			var x := -0.075 + i * 0.042
			var w := sqrt(maxf(0.0, 1.0 - pow(x / 0.150, 2.0)))
			c.tube([Vector3(x, 0.055 + 0.062 * w, -0.078 * w), Vector3(x, 0.055 + 0.0855 * w, 0.0), Vector3(x, 0.055 + 0.064 * w, 0.076 * w)], [0.003, 0.008, 0.003], fur.darkened(0.38), Kit.CLOTH, 7)
		c.put(_cat)


## Your own pictures over the bed (snaps.gd): up to four, framed
var _hung: Array[Node3D] = []
var _hung_ids: Array = []
func photos() -> void:
	var ids: Array = town.snaps.album.filter(func(q: Dictionary) -> bool: return q["hung"]).map(func(q: Dictionary) -> int: return q["id"])
	if ids == _hung_ids:
		return
	_hung_ids = ids
	for h in _hung:
		h.queue_free()
	_hung.clear()
	for i in ids.size():
		var n := Node3D.new()
		add_child(n)
		_hung.append(n)
		n.position = at(-s * (half - 0.022), 1.44 + 0.60 * (i / 2), 1.50 + 0.80 * (i % 2))
		n.rotation.y = s * PI * 0.5
		var k := Kit.new()
		k.box(Vector3(0, -0.26, 0), Vector3(0.68, 0.52, 0.028), [OAK, PINE, OAK.darkened(0.2), Color(0.80, 0.62, 0.28)][i], Kit.WOOD, 0.010)
		k.box(Vector3(0, -0.235, 0.010), Vector3(0.63, 0.47, 0.012), Color(0.96, 0.95, 0.91), Kit.PAINT, 0.002)
		k.put(n)
		var t: Texture2D = town.snaps.texture(ids[i])
		if t:
			var qm := QuadMesh.new()
			qm.size = Vector2(0.56, 0.42)
			var m := StandardMaterial3D.new()
			m.albedo_texture = t
			m.roughness = 0.4
			qm.material = m
			var mi := MeshInstance3D.new()
			mi.mesh = qm
			mi.position.z = 0.0245
			n.add_child(mi)


## Burek, from the shelter (critters.gd): he pads about between the stove and the table
var _dog: Node3D
func _burek() -> void:
	if _dog or not town.life.told.has("dog"):
		return
	_dog = preload("res://scripts/animal.gd").new()
	_dog.setup("dog", 0)
	_dog.town = town
	add_child(_dog)
	_dog.position = at(1.9, 0.018, 8.2)
	_dog.home = _dog.global_position
	_dog.roam = 1.3
	_dog.ground = global_position.y + 0.018


const CLOCK := Vector2(0.80, 1.95)                                      # on the front wall, between the door and the window
var _hands: Array[Node3D] = []
func _process(dt: float) -> void:
	_t += dt
	if _hands.size() == 2 and is_instance_valid(_hands[0]):            # the town's own time
		var m: float = town.life.minute
		_hands[0].basis = Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -m / 720.0 * TAU)
		_hands[1].basis = Basis(Vector3.UP, PI) * Basis(Vector3.BACK, -m / 60.0 * TAU)
	lamps[0].shadow_enabled = int(Settings.of("corners")) > 1 and inside(town.walker.global_position)          # (one lamp with shadows, and only while you're here: about 2 ms on an M3. tests/light.gd)
	if _cat and is_instance_valid(_cat):                               # it breathes
		_cat.scale = Vector3(1.0, 1.0 + 0.025 * sin(_t * 1.9), 1.0)


# ------------------------------------------------------------------ where things are, and what F does
func _w(v: float, u: float) -> Vector3:
	return to_global(at(v, 0.05, u))


func start() -> Vector3:
	return _w(0.0, 3.2) + Vector3.UP * 0.1


func start_way() -> float:
	return global_rotation.y


func table() -> Vector3:
	return _w(0.0, TABLE - 1.0)


func bed() -> Vector3:
	return _w(-s * (half - 1.6), BED)


func shelves() -> Vector3:
	return _w(s * (half - 1.3), 5.9)


func inside(p: Vector3) -> bool:
	return town.rooms.inside(p + Vector3.UP * 0.5) == "shop_home"


func offer(p: Vector3) -> Array:
	if not inside(p):
		return []
	var q := to_local(p)
	var u := -q.z
	if not town.life.told.has("letter") and Vector2(q.x + 0.35, u - TABLE).length() < 2.1:
		return ["letter", "Read the letter", "Przeczytaj list"]
	var by_bed: bool = absf(q.x + s * (half - 0.62)) < 1.7 and u < BED + 1.5
	if absf(q.x) > half - 1.9 and u > 2.6 and not (by_bed and town.life.bag.is_empty()):
		return ["shelf", "Put it on the shelf", "Ustaw na półce"] if not town.life.bag.is_empty() else ["larder", "See what's still missing", "Zobacz, czego jeszcze brakuje"]
	if by_bed:
		return ["bed", "Go to bed", "Idź spać"]
	if Vector2(q.x + 0.35, u - TABLE).length() < 1.7:
		return ["letter", "Read Grandma's letter again", "Przeczytaj jeszcze raz list od babci"]
	return []
