extends Node3D
## Things you make, play and swap (/root/Town/Makers; asked: canning, the pierogi contest, ping-pong, moving things, swapping, shops for the flat). Three real places near the Rynek, what stands in them made up:
## the courtyard behind the flats (Kuba's ping-pong table, Pani Róża's pierogi), the yard off ul. Długa (four stalls and Pan Romek's van), the green by Park Roth (Pani Jadzia's garden).
## life.told: "jars" {kind: how many}, "plates" (of pierogi) in your pantry, for swapping; "swapped" today.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Decor := preload("res://scripts/data/decor.gd")
const Trees := preload("res://scripts/battle/props_trees.gd")
const Jars := preload("res://scripts/jar_game.gd")
const TABLE := Vector2(60.0, 29.0)
const ROZA := Vector2(50.0, 21.5)
const GARDEN := Vector2(-111.0, 772.0)
const VAN := Vector2(-98.5, 70.0)
## who, where the counter's middle is, the awning's colours, what lies on it; they all look north
const STALLS := [["stefa", Vector2(-103.0, 86.0), Color(0.62, 0.16, 0.36), "cloth"], ["gosia", Vector2(-97.0, 86.0), Color(0.16, 0.30, 0.62), "pots"], ["hubert", Vector2(-91.0, 86.0), Color(0.42, 0.28, 0.14), "wood"], ["alojzy", Vector2(-85.0, 86.0), Color(0.20, 0.46, 0.28), "junk"]]
var town: Node3D
var blocks: Array = []
var _solids: Array = []


func _y(p: Vector2) -> Vector3:
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func build() -> void:
	if town.map != "centre":
		return
	_table()
	_kitchen()
	for q: Array in STALLS:
		_stall(q)
	_van()
	_garden()
	var b := StaticBody3D.new()
	for q: Array in _solids:                                             # [where, size, turn]
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		c.rotation.y = q[2]
		b.add_child(c)
	add_child(b)


## A concrete table with a steel net, as in every estate
func _table() -> void:
	var k := Kit.new()
	var o := _y(TABLE)
	var grey := Color(0.62, 0.61, 0.58)
	for e: float in [-0.85, 0.85]:
		k.box(o + Vector3(0, 0, e), Vector3(1.0, 0.70, 0.22), grey.darkened(0.12), Kit.BAKED, 0.02)
	k.box(o + Vector3(0, 0.69, 0), Vector3(1.52, 0.075, 2.74), Color(0.22, 0.44, 0.38), Kit.BAKED, 0.012)
	for q: Array in [[Vector3(0, 0, 0), Vector3(0.02, 0.004, 2.72)], [Vector3(-0.74, 0, 0), Vector3(0.025, 0.004, 2.72)], [Vector3(0.74, 0, 0), Vector3(0.025, 0.004, 2.72)], [Vector3(0, 0, 1.345), Vector3(1.5, 0.004, 0.025)], [Vector3(0, 0, -1.345), Vector3(1.5, 0.004, 0.025)]]:
		k.box(o + Vector3(0, 0.764, 0) + q[0], q[1], Color(0.93, 0.93, 0.90), Kit.PAINT, 0.001)
	k.box(o + Vector3(0, 0.765, 0), Vector3(1.60, 0.150, 0.012), Color(0.45, 0.48, 0.50), Kit.METAL, 0.003)
	for q: Array in [[Vector3(0.42, 0.775, -0.98), Color(0.80, 0.14, 0.12)], [Vector3(-0.30, 0.775, 1.05), Color(0.12, 0.12, 0.13)]]:          # two bats and a ball
		k.at_ = Transform3D(Basis(Vector3.UP, 0.7), o + q[0])
		k.turn(Vector3.ZERO, [[0.075, 0.0], [0.077, 0.006], [0.075, 0.012], [0.0001, 0.012]], q[1], Kit.CLOTH, 24)
		k.box(Vector3(0, 0.0, 0.115), Vector3(0.028, 0.018, 0.11), Color(0.72, 0.52, 0.30), Kit.WOOD, 0.006)
		k.at_ = Transform3D()
	k.ball(o + Vector3(0.10, 0.785, -0.60), Vector3.ONE * 0.02, Color(0.97, 0.96, 0.92), Kit.GLAZE, 14)
	for e: float in [-1.0, 1.0]:                                         # two benches to wait on
		var p := _y(TABLE + Vector2(2.9 * e, 0.6))
		for z: float in [-0.6, 0.6]:
			k.box(p + Vector3(0, 0, z), Vector3(0.36, 0.42, 0.14), grey.darkened(0.1), Kit.BAKED, 0.02)
		for i in 3:
			k.box(p + Vector3(-0.13 + 0.13 * i, 0.42, 0), Vector3(0.11, 0.04, 1.7), Color(0.60, 0.42, 0.24), Kit.WOOD, 0.008)
		_solids.append([p + Vector3(0, 0.25, 0), Vector3(0.42, 0.5, 1.7), 0.0])
	k.put(self)
	_solids.append([o + Vector3(0, 0.45, 0), Vector3(1.55, 0.95, 2.76), 0.0])


## Pani Róża's table: a checked cloth, dough, a rolling pin, two plates of pierogi; a little roof against rain and snow
func _kitchen() -> void:
	var k := Kit.new()
	var o := _y(ROZA)
	for x: float in [-0.95, 0.95]:
		for z: float in [-0.36, 0.36]:
			k.box(o + Vector3(x, 0, z), Vector3(0.06, 0.74, 0.06), Color(0.56, 0.38, 0.22), Kit.WOOD, 0.006)
	k.box(o + Vector3(0, 0.74, 0), Vector3(2.1, 0.04, 0.9), Color(0.56, 0.38, 0.22), Kit.WOOD, 0.010)
	for i in 14:                                                         # red and white squares
		for j in 6:
			k.box(o + Vector3(-1.008 + 0.155 * i, 0.780, -0.3875 + 0.155 * j), Vector3(0.155, 0.004, 0.155), Color(0.84, 0.20, 0.20) if (i + j) % 2 == 0 else Color(0.95, 0.94, 0.91), Kit.CLOTH, 0.0005)
	k.ball(o + Vector3(-0.45, 0.788, 0.02), Vector3(0.30, 0.012, 0.24), Color(0.95, 0.90, 0.78), Kit.SOFT, 26, 0.05)
	k.at_ = Transform3D(Basis.from_euler(Vector3(0, 0.5, PI * 0.5)), o + Vector3(-0.24, 0.832, -0.10))
	k.turn(Vector3(0, -0.2, 0), [[0.012, -0.08], [0.018, 0.0], [0.034, 0.01], [0.034, 0.39], [0.018, 0.40], [0.012, 0.48], [0.0001, 0.48]], Color(0.76, 0.56, 0.32), Kit.WOOD, 18)
	k.at_ = Transform3D()
	for q: float in [0.35, 0.78]:
		k.turn(o + Vector3(q, 0.784, 0.05), [[0.10, 0.0], [0.175, 0.022], [0.172, 0.027], [0.10, 0.008], [0.0001, 0.008]], Color(0.93, 0.94, 0.95), Kit.GLAZE, 28)
		for i in 7:
			var a := i * 2.4
			var p := o + Vector3(q + cos(a) * (0.0 if i == 0 else 0.085), 0.812 + 0.012 * float(i == 0), 0.05 + sin(a) * (0.0 if i == 0 else 0.085))
			k.at_ = Transform3D(Basis(Vector3.UP, a), p)
			k.ball(Vector3.ZERO, Vector3(0.052, 0.020, 0.030), Color(0.95, 0.90, 0.76), Kit.SOFT, 14)
			k.ball(Vector3(0, -0.004, 0.024), Vector3(0.056, 0.006, 0.014), Color(0.93, 0.87, 0.72), Kit.SOFT, 12)
			k.at_ = Transform3D()
	for x: float in [-1.25, 1.25]:
		for z: float in [-0.8, 0.95]:
			k.tube([o + Vector3(x, 0, z), o + Vector3(x, 2.35 + (0.25 if z > 0 else 0.0), z)], 0.03, Color(0.93, 0.92, 0.88), Kit.METAL, 10)
	for i in 8:
		var x := -1.4 + (i + 0.5) * 0.35
		k.at_ = Transform3D(Basis(Vector3.RIGHT, -0.140), o + Vector3(x, 2.48, 0.08))
		k.box(Vector3(0, 0, 0), Vector3(0.35, 0.02, 2.15), Color(0.82, 0.18, 0.18) if i % 2 == 0 else Color(0.95, 0.94, 0.90), Kit.CLOTH, 0.004)
		k.at_ = Transform3D()
	k.put(self)
	_sign(["PIEROGI"], o + Vector3(0, 2.18, -0.86), 0.0036)
	_solids.append([o + Vector3(0, 0.45, 0), Vector3(2.2, 0.95, 0.95), 0.0])


func _sign(lines: Array, p: Vector3, px := 0.003) -> void:
	var l := Label3D.new()
	l.text = "\n".join(lines)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = Color(0.98, 0.94, 0.82)
	l.outline_modulate = Color(0.20, 0.12, 0.06)
	l.outline_size = 16
	l.position = p
	l.rotation.y = PI
	l.visibility_range_end = 60.0
	add_child(l)


## A market stall: a counter, posts, a striped awning over it, and what's for sale
func _stall(q: Array) -> void:
	var k := Kit.new()
	var o := _y(q[1])
	var c: Color = q[2]
	var wood := Color(0.60, 0.43, 0.26)
	k.box(o, Vector3(3.0, 0.86, 0.72), wood.darkened(0.1), Kit.WOOD, 0.010)
	for i in 10:
		k.box(o + Vector3(-1.35 + 0.30 * i, 0.03, -0.365), Vector3(0.28, 0.80, 0.02), wood.darkened(0.04 * float(i % 3)), Kit.WOOD, 0.006)
	k.box(o + Vector3(0, 0.86, 0), Vector3(3.12, 0.05, 0.84), wood.lightened(0.1), Kit.WOOD, 0.010)
	for x: float in [-1.45, 1.45]:
		for z: float in [-0.40, 1.55]:
			k.box(o + Vector3(x, 0, z), Vector3(0.08, 2.30 + (0.42 if z > 0 else 0.0), 0.08), wood, Kit.WOOD, 0.008)
	for i in 10:
		var x := -1.65 + (i + 0.5) * 0.33
		k.at_ = Transform3D(Basis(Vector3.RIGHT, -0.200), o + Vector3(x, 2.50, 0.52))
		k.box(Vector3(0, 0, 0), Vector3(0.33, 0.02, 2.55), c if i % 2 == 0 else Color(0.95, 0.94, 0.90), Kit.CLOTH, 0.004)
		k.at_ = Transform3D()
		k.ball(o + Vector3(x, 2.235, -0.73), Vector3(0.165, 0.10, 0.012), c if i % 2 == 0 else Color(0.95, 0.94, 0.90), Kit.CLOTH, 14)
	var D := preload("res://scripts/decor.gd")
	match str(q[3]):
		"cloth":                                                         # rolls of cloth, a rail of clothes behind
			for i in 7:
				k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), o + Vector3(-1.2 + 0.24 * i, 0.98, -0.30))
				k.turn(Vector3.ZERO, [[0.030, -0.02], [0.075, 0.0], [0.075, 0.56], [0.030, 0.58], [0.0001, 0.58]], Color.from_hsv(fposmod(0.61 * i, 1.0), 0.58, 0.62), Kit.CLOTH, 18)
				k.at_ = Transform3D()
			k.tube([o + Vector3(-1.3, 1.92, 1.40), o + Vector3(1.3, 1.92, 1.40)], 0.018, Color(0.7, 0.7, 0.72), Kit.METAL, 8)
			for i in 9:
				var x := -1.15 + 0.28 * i
				var col: Color = [Color(0.10, 0.13, 0.28), Color(0.80, 0.12, 0.14), Color(0.93, 0.92, 0.88), Color(0.12, 0.34, 0.22), Color(0.92, 0.72, 0.10)][i % 5]
				k.ball(o + Vector3(x, 1.72, 1.40), Vector3(0.05, 0.14, 0.20), col, Kit.CLOTH, 14)
				k.box(o + Vector3(x, 1.05, 1.40), Vector3(0.07, 0.68, 0.36), col, Kit.CLOTH, 0.03)
		"pots":
			for q_: Array in [["vase", -1.15], ["teapot", -0.70], ["cockerel", -0.25], ["vase", 0.95]]:
				_goods(q_[0], o + Vector3(q_[1], 0.91, 0.0))
			for i in 3:
				for j in 4:
					k.turn(o + Vector3(0.22 + 0.24 * i, 0.91 + 0.022 * j, -0.12), [[0.05, 0.0], [0.10, 0.016], [0.098, 0.020], [0.05, 0.006], [0.0001, 0.006]], Color(0.94, 0.94, 0.92) if j % 2 == 0 else Color(0.16, 0.26, 0.56), Kit.GLAZE, 22)
			_goods("monstera", o + Vector3(1.95, 0.0, 0.1))
			_solids.append([o + Vector3(1.95, 0.4, 0.1), Vector3(0.4, 0.8, 0.4), 0.0])
		"wood":
			_goods("armchair", o + Vector3(-2.15, 0.0, -0.15), PI)
			_goods("lamp", o + Vector3(-0.95, 0.91, 0.05), PI, 0.75)
			_goods("books", o + Vector3(0.8, 0.0, 1.35), PI)
			_goods("clock", o + Vector3(-0.35, 0.0, 1.35), PI)
			_solids.append([o + Vector3(-2.15, 0.4, -0.15), Vector3(0.7, 0.8, 0.7), 0.0])
			for i in 3:
				k.box(o + Vector3(0.35 + 0.34 * i, 0.91, 0.0), Vector3(0.26, 0.16 + 0.05 * i, 0.20), wood.lightened(0.06 * i), Kit.WOOD, 0.012)
		"junk":
			_goods("globe", o + Vector3(-0.62, 0.91, -0.1), PI)
			_goods("guitar", o + Vector3(1.85, 0.0, 0.0), PI)
			_goods("gramophone", o + Vector3(-1.18, 0.30, 0.62), PI)
			for i in 6:                                                      # jars he's been given already
				var p := o + Vector3(0.15 + 0.19 * i, 0.91, -0.10 + 0.13 * float(i % 2))
				k.turn(p, [[0.055, 0.0], [0.062, 0.02], [0.062, 0.115], [0.048, 0.135], [0.0001, 0.135]], [Color(0.70, 0.12, 0.16), Color(0.36, 0.52, 0.22), Color(0.80, 0.62, 0.22), Color(0.34, 0.20, 0.46)][i % 4], Kit.GLAZE, 18)
				k.turn(p + Vector3(0, 0.135, 0), [[0.054, 0.0], [0.054, 0.018], [0.0001, 0.020]], [Color(0.85, 0.20, 0.18), Color(0.92, 0.90, 0.84)][i % 2], Kit.METAL, 18)
	k.put(self)
	_sign([{"stefa": "UBRANIA", "gosia": "CERAMIKA", "hubert": "MEBLE", "alojzy": "WYMIANA"}[q[0]]], o + Vector3(0, 0.50, -0.385), 0.0042)
	_solids.append([o + Vector3(0, 0.45, 0), Vector3(3.1, 0.95, 0.84), 0.0])


func _goods(id: String, p: Vector3, turn := 0.0, big := 1.0) -> void:
	var n: Node3D = preload("res://scripts/decor.gd").model(id)
	add_child(n)
	n.global_position = p
	n.rotation.y = turn
	n.scale = Vector3.ONE * big
	for l in n.find_children("*", "OmniLight3D", true, false):
		l.queue_free()


## Pan Romek's removal van, its back doors open towards you, a sofa half in
func _van() -> void:
	var k := Kit.new()
	k.at_ = Transform3D(Basis(Vector3.UP, 0.25), _y(VAN))
	var c := Color(0.16, 0.40, 0.66)
	k.box(Vector3(0, 0.42, -0.6), Vector3(2.0, 0.10, 4.6), Color(0.14, 0.14, 0.15), Kit.METAL, 0.02)
	for q: Array in [[Vector3(-0.98, 0.5, 0.2), Vector3(0.06, 1.95, 3.1)], [Vector3(0.98, 0.5, 0.2), Vector3(0.06, 1.95, 3.1)], [Vector3(0, 0.5, -1.33), Vector3(2.0, 1.95, 0.06)], [Vector3(0, 2.42, 0.2), Vector3(2.02, 0.06, 3.14)]]:
		k.box(q[0], q[1], c, Kit.GLAZE, 0.02)
	k.box(Vector3(0, 0.5, 0.2), Vector3(1.9, 0.03, 3.05), Color(0.50, 0.36, 0.22), Kit.WOOD, 0.004)
	k.box(Vector3(0, 0.5, -2.10), Vector3(1.96, 0.80, 1.50), c, Kit.GLAZE, 0.09)                       # the cab
	k.box(Vector3(0, 1.28, -1.86), Vector3(1.84, 0.78, 1.00), c, Kit.GLAZE, 0.10)
	k.box(Vector3(0, 1.36, -2.37), Vector3(1.60, 0.58, 0.02), Color(0.16, 0.22, 0.28), Kit.GLAZE, 0.02)
	for e: float in [-1.0, 1.0]:
		k.box(Vector3(e * 0.925, 1.36, -1.92), Vector3(0.02, 0.52, 0.74), Color(0.16, 0.22, 0.28), Kit.GLAZE, 0.02)
		k.ball(Vector3(e * 0.70, 0.92, -2.85), Vector3(0.13, 0.13, 0.04), Color(0.96, 0.94, 0.84), Kit.GLAZE, 16)
		k.box(Vector3(e * 1.24, 0.5, 1.92), Vector3(0.05, 1.92, 0.95), c.darkened(0.06), Kit.GLAZE, 0.02)          # the doors
		for z: float in [-2.05, 0.95]:
			k.at_ = Transform3D(Basis(Vector3.UP, 0.25), _y(VAN)) * Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(e * 0.92, 0.36, z))
			k.turn(Vector3(0, -0.11, 0), [[0.0001, 0.0], [0.20, 0.0], [0.345, 0.02], [0.36, 0.06], [0.36, 0.16], [0.345, 0.20], [0.20, 0.22], [0.0001, 0.22]], Color(0.08, 0.08, 0.085), Kit.CLOTH, 26)
			k.turn(Vector3(0, -0.12, 0), [[0.0001, 0.0], [0.17, 0.0], [0.19, 0.12], [0.17, 0.24], [0.0001, 0.24]], Color(0.66, 0.67, 0.70), Kit.METAL, 20)
			k.at_ = Transform3D(Basis(Vector3.UP, 0.25), _y(VAN))
	k.box(Vector3(0, 0.40, -2.90), Vector3(1.9, 0.20, 0.10), Color(0.75, 0.76, 0.78), Kit.METAL, 0.03)
	k.box(Vector3(0.1, 0.53, 0.9), Vector3(1.5, 0.40, 0.75), Color(0.44, 0.56, 0.34), Kit.CLOTH, 0.06)          # the sofa
	k.box(Vector3(0.1, 0.80, 0.60), Vector3(1.5, 0.50, 0.22), Color(0.44, 0.56, 0.34), Kit.CLOTH, 0.07)
	k.box(Vector3(-0.5, 0.53, -0.4), Vector3(0.8, 1.5, 0.6), Color(0.62, 0.42, 0.24), Kit.WOOD, 0.012)
	k.at_ = Transform3D()
	for i in 4:                                                          # boxes on the ground
		k.at_ = Transform3D(Basis(Vector3.UP, 0.3 * i), _y(VAN + Vector2(2.6 + 0.5 * float(i % 2), 1.6 - 0.62 * float(i / 2))) + Vector3.UP * (0.0 if i != 3 else 0.0))
		k.box(Vector3.ZERO, Vector3(0.46, 0.36 + 0.05 * float(i % 2), 0.40), Color(0.72, 0.55, 0.36).darkened(0.05 * i), Kit.PAINT, 0.006)
		k.box(Vector3(0, 0.36 + 0.05 * float(i % 2), 0), Vector3(0.08, 0.003, 0.40), Color(0.86, 0.76, 0.56), Kit.PAINT, 0.001)
	k.at_ = Transform3D()
	k.put(self)
	_solids.append([_y(VAN) + Vector3(0, 1.2, 0) + Vector3(0, 0, -0.2).rotated(Vector3.UP, 0.25), Vector3(2.6, 2.4, 5.4), 0.25])
	_solids.append([_y(VAN + Vector2(2.85, 1.3)) + Vector3(0, 0.25, 0), Vector3(1.1, 0.5, 1.2), 0.0])


## Pani Jadzia's garden: a white fence with an open gate, a hut, an apple tree with a ladder, beds in rows, a table full of jars
func _garden() -> void:
	var k := Kit.new()
	var white := Color(0.92, 0.91, 0.87)
	var hx := 8.0
	var hz := 6.0
	for q: Array in [[Vector2(-hx, -hz), Vector2(-2.7, -hz)], [Vector2(2.7, -hz), Vector2(hx, -hz)], [Vector2(-hx, hz), Vector2(hx, hz)], [Vector2(-hx, -hz), Vector2(-hx, hz)], [Vector2(hx, -hz), Vector2(hx, hz)]]:
		var a: Vector2 = GARDEN + q[0]
		var b: Vector2 = GARDEN + q[1]
		var n := int(a.distance_to(b) / 0.16)
		var along := a.x != b.x
		for i in n:
			var p := _y(a.lerp(b, (i + 0.5) / n))
			k.box(p, Vector3(0.085 if along else 0.022, 0.92 + 0.05 * float(i % 2), 0.022 if along else 0.085), white, Kit.PAINT, 0.006)
		for i in int(a.distance_to(b) / 2.0) + 1:
			var c := a.lerp(b, minf(1.0, i * 2.0 / a.distance_to(b)))
			var d := a.lerp(b, minf(1.0, (i + 1) * 2.0 / a.distance_to(b)))
			for y: float in [0.28, 0.72]:
				if c.distance_to(d) > 0.05:
					k.tube([_y(c) + Vector3.UP * y, _y(d) + Vector3.UP * y], 0.018, white.darkened(0.06), Kit.WOOD, 6)
		var m := (a + b) * 0.5
		_solids.append([_y(m) + Vector3(0, 0.6, 0), Vector3(absf(a.x - b.x) + 0.1, 1.6, absf(a.y - b.y) + 0.1), 0.0])
	var h := _y(GARDEN + Vector2(5.4, 3.6))                               # the hut
	k.box(h, Vector3(3.2, 2.1, 2.6), Color(0.50, 0.62, 0.52), Kit.WOOD, 0.012)
	for i in 16:
		k.box(h + Vector3(-1.5 + 0.2 * i, 0.02, -1.31), Vector3(0.18, 2.05, 0.02), Color(0.52, 0.64, 0.54).darkened(0.04 * float(i % 3)), Kit.WOOD, 0.006)
	for e: float in [-1.0, 1.0]:
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * 0.55), h + Vector3(e * 0.92, 2.58, 0))
		k.box(Vector3.ZERO, Vector3(2.15, 0.06, 3.1), Color(0.62, 0.26, 0.18), Kit.BAKED, 0.012)
		k.at_ = Transform3D()
	k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), h + Vector3(0, 2.10, -1.29))          # its gable
	k.at_ = Transform3D()
	for i in 6:
		k.box(h + Vector3(0, 2.1 + i * 0.16, 0), Vector3(3.0 - i * 0.52, 0.17, 2.56), Color(0.50, 0.62, 0.52).darkened(0.03 * float(i % 2)), Kit.WOOD, 0.006)
	k.box(h + Vector3(-0.7, 0.0, -1.33), Vector3(0.80, 1.85, 0.05), Color(0.46, 0.28, 0.16), Kit.WOOD, 0.010)
	k.box(h + Vector3(0.75, 0.95, -1.33), Vector3(0.80, 0.70, 0.04), Color(0.20, 0.28, 0.34), Kit.GLAZE, 0.008)
	for q: Array in [[Vector3(0.75, 1.27, -1.36), Vector3(0.80, 0.05, 0.03)], [Vector3(0.75, 0.95, -1.36), Vector3(0.04, 0.70, 0.03)], [Vector3(0.75, 0.90, -1.38), Vector3(0.96, 0.05, 0.12)]]:
		k.box(h + q[0], q[1], white, Kit.PAINT, 0.004)
	_solids.append([h + Vector3(0, 1.2, 0), Vector3(3.3, 2.6, 2.7), 0.0])
	for j in 4:                                                           # beds: cabbages, beans on poles, carrots, strawberries
		var z := 0.4 + j * 1.35
		k.box(_y(GARDEN + Vector2(-3.2, z)) - Vector3.UP * 0.04, Vector3(6.4, 0.14, 0.80), Color(0.30, 0.20, 0.13), Kit.BAKED, 0.04)
		for i in 9:
			var p := _y(GARDEN + Vector2(-6.0 + i * 0.70, z)) + Vector3.UP * 0.10
			match j:
				0:
					for a in 7:
						k.ball(p + Vector3(cos(a * 0.9) * 0.10, 0.06 + 0.01 * (a % 3), sin(a * 0.9) * 0.10), Vector3(0.10, 0.055, 0.10), Color(0.46, 0.62, 0.40).lightened(0.05 * (a % 3)), Kit.SOFT, 9)
					k.ball(p + Vector3(0, 0.11, 0), Vector3(0.11, 0.10, 0.11), Color(0.62, 0.76, 0.50), Kit.SOFT, 12)
				1:
					k.tube([p, p + Vector3(0, 1.45, 0)], 0.012, Color(0.60, 0.46, 0.28), Kit.WOOD, 6)
					for a in 9:
						var g := a * 2.4
						k.ball(p + Vector3(cos(g) * 0.08, 0.12 + a * 0.15, sin(g) * 0.08), Vector3(0.08, 0.05, 0.08), Color(0.26, 0.46, 0.18), Kit.SOFT, 8)
						if a % 3 == 1:
							k.ball(p + Vector3(cos(g + 1.0) * 0.11, 0.14 + a * 0.15, sin(g + 1.0) * 0.11), Vector3.ONE * 0.022, Color(0.90, 0.26, 0.20), Kit.SOFT, 7)
				2:
					for a in 6:
						k.tube([p, p + Vector3(cos(a * 1.05) * 0.12, 0.26, sin(a * 1.05) * 0.12)], [0.006, 0.014], Color(0.32, 0.56, 0.22), Kit.SOFT, 5)
				3:
					for a in 6:
						k.ball(p + Vector3(cos(a * 1.05) * 0.12, 0.08, sin(a * 1.05) * 0.12), Vector3(0.07, 0.03, 0.07), Color(0.26, 0.48, 0.20), Kit.SOFT, 8)
						if a % 2 == 0:
							k.ball(p + Vector3(cos(a * 1.05 + 0.5) * 0.15, 0.03, sin(a * 1.05 + 0.5) * 0.15), Vector3(0.020, 0.025, 0.020), Color(0.86, 0.12, 0.12), Kit.SOFT, 8)
	_solids.append([_y(GARDEN + Vector2(-3.2, 1.75)) + Vector3(0, 0.4, 0), Vector3(6.5, 1.0, 0.7), 0.0])
	var t := _y(GARDEN + Vector2(4.2, -2.6))                                # the apple tree and the ladder
	for e: float in [-0.2, 0.2]:
		k.tube([t + Vector3(e - 0.7, 0, -1.0), t + Vector3(e * 0.7 - 0.35, 2.5, -0.2)], 0.022, Color(0.70, 0.52, 0.32), Kit.WOOD, 8)
	for i in 8:
		var p := (t + Vector3(-0.7, 0, -1.0)).lerp(t + Vector3(-0.35, 2.5, -0.2), 0.1 + 0.115 * i)
		k.tube([p + Vector3(-0.19 + 0.006 * i, 0, 0), p + Vector3(0.19 - 0.006 * i, 0, 0)], 0.014, Color(0.70, 0.52, 0.32), Kit.WOOD, 7)
	_solids.append([t + Vector3(-0.2, 1.0, -0.3), Vector3(0.9, 2.0, 1.2), 0.0])
	var o := _y(GARDEN + Vector2(1.7, 0.3))                                 # the table with the jars
	k.box(o + Vector3(0, 0.72, 0), Vector3(1.7, 0.05, 0.75), Color(0.60, 0.43, 0.26), Kit.WOOD, 0.01)
	for x: float in [-0.75, 0.75]:
		for z: float in [-0.30, 0.30]:
			k.box(o + Vector3(x, 0, z), Vector3(0.06, 0.72, 0.06), Color(0.60, 0.43, 0.26), Kit.WOOD, 0.006)
	for i in 12:
		var p := o + Vector3(-0.66 + 0.21 * (i % 6), 0.77, -0.12 + 0.26 * float(i / 6))
		k.turn(p, [[0.055, 0.0], [0.062, 0.02], [0.062, 0.115], [0.048, 0.135], [0.0001, 0.135]], [Color(0.76, 0.14, 0.14), Color(0.36, 0.52, 0.22), Color(0.80, 0.62, 0.22), Color(0.34, 0.20, 0.46)][i % 4], Kit.GLAZE, 16)
		k.turn(p + Vector3(0, 0.135, 0), [[0.054, 0.0], [0.054, 0.018], [0.0001, 0.020]], Color(0.90, 0.88, 0.82) if i % 2 == 0 else Color(0.82, 0.20, 0.18), Kit.METAL, 16)
	_solids.append([o + Vector3(0, 0.4, 0), Vector3(1.75, 0.8, 0.8), 0.0])
	k.put(self)
	_leaves(t)


## The apple tree's leaves and apples: green in summer, bare in winter (seasons ask: season())
var _green: Node3D
func _leaves(t: Vector3) -> void:
	_tree = MeshInstance3D.new()
	add_child(_tree)
	_tree.global_position = t
	_tree.scale = Vector3(1.0, 0.72, 1.0)
	_green = Node3D.new()
	add_child(_green)
	var k := Kit.new()
	for i in 26:
		var a := i * 2.39996
		var y := 1.0 - 2.0 * (i + 0.5) / 26.0
		var r := sqrt(1.0 - y * y)
		k.ball(t + Vector3(cos(a) * r * 1.0, 3.35 + y * 0.55, sin(a) * r * 1.0), Vector3.ONE * 0.055, Color(0.84, 0.18, 0.14), Kit.GLAZE, 10)
	k.put(_green)
	season(town.season)


var _tree: MeshInstance3D
func season(s: String) -> void:
	if _tree:
		_tree.mesh = Trees.tree_mesh("young" if s in ["summer", "autumn"] else "young_bare", 0)
		_green.visible = s == "autumn" or s == "summer" and int(town.life.Year.at(town.life.day)[0]) >= 8 if town.life else false          # (apples ripen towards autumn)


# ------------------------------------------------------------------ the pantry
func jars() -> Dictionary:
	if not town.life.told.get("jars") is Dictionary:
		town.life.told["jars"] = {}
	return town.life.told["jars"]


func jar_count() -> int:
	var n := 0
	for k: String in jars():
		n += int(jars()[k])
	return n


func plates() -> int:
	return int(town.life.told.get("plates", 0))


## Pani Jadzia's: as many as the level, no more than six a day; the first of a kind for your shelf as well
func jars_made(kind: String, n: int) -> int:
	var life: Node = town.life
	var got := mini(n, 6 - int(life.today.get("jars", 0)))
	if got > 0:
		life.today["jars"] = int(life.today.get("jars", 0)) + got
		jars()[kind] = int(jars().get(kind, 0)) + got
	if life.Foods.LIST.has(kind) and not life.has(kind):
		life.bag.append(kind)
	life.save()
	return maxi(0, got)


## Pani Róża's: a plate for every contest you win, no more than four a day. Both say how many it came to
func plates_made(n: int) -> int:
	var life: Node = town.life
	var got := mini(n, 4 - int(life.today.get("plates", 0)))
	if got > 0:
		life.today["plates"] = int(life.today.get("plates", 0)) + got
		life.told["plates"] = plates() + got
	life.save()
	return maxi(0, got)


## Take so many out of the pantry, of whatever there's most of
func take_jars(n: int) -> void:
	for i in n:
		var best := ""
		for k: String in jars():
			if best == "" or int(jars()[k]) > int(jars()[best]):
				best = k
		if best != "":
			jars()[best] = maxi(0, int(jars()[best]) - 1)


## For the basket page
func row(v: Control) -> void:
	var cr: Dictionary = town.garden.crops() if town.garden else {}
	if jar_count() == 0 and plates() == 0 and not cr.values().any(func(n: Variant) -> bool: return int(n) > 0):
		return
	var parts: Array = []
	var en: Array = []
	for k: String in jars():
		if int(jars()[k]) > 0 and Jars.KINDS.has(k):
			en.append("%s × %d" % [Jars.KINDS[k]["name"][0], jars()[k]])
			parts.append("%s × %d" % [Jars.KINDS[k]["name"][1], jars()[k]])
	if plates() > 0:
		en.append("plates of pierogi × %d" % plates())
		parts.append("talerze pierogów × %d" % plates())
	for id: String in cr:
		if int(cr[id]) > 0 and town.garden.Data.LIST.has(id):
			en.append("%s × %d" % [(town.garden.Data.LIST[id]["name"][0] as String).to_lower(), cr[id]])
			parts.append("%s × %d" % [(town.garden.Data.LIST[id]["name"][1] as String).to_lower(), cr[id]])
	v.add_child(UI.text(Words.two("In your pantry, to swap or sell: " + ", ".join(en), "W spiżarni, na wymianę albo sprzedaż: " + ", ".join(parts)), 21, UI.GREEN, 740))


# ------------------------------------------------------------------ the people
func talk(who: String) -> void:
	var h: CanvasLayer = town.hud
	match who:
		"kuba": _levels(who, "pong", "pong_game", ["Ping-pong!", "Ping-pong!"], ["The table's free! I'm good, Ola's better, and Wiktoria has won the school cup. Who do you want?", "Stół wolny! Ja gram nieźle, Ola lepiej, a Wiktoria zdobyła szkolny puchar. Z kim grasz?"], [["Kuba, to 5", "Kuba, do 5"], ["Ola, to 7", "Ola, do 7"], ["Wiktoria, to 11", "Wiktoria, do 11"]])
		"roza": _levels(who, "pierogi", "pierogi_game", ["The pierogi contest", "Konkurs pierogowy"], ["Fifty years I've been making pierogi, and nobody's ever been quicker! Roll up your sleeves, my dear. What shall we fill them with?", "Lepię pierogi od pięćdziesięciu lat i jeszcze nikt mnie nie prześcignął! Zakasuj rękawy, kochanie. Z czym robimy?"], [["Potatoes and cheese: five", "Z serem i ziemniakami: pięć"], ["Cabbage and mushrooms: six", "Z kapustą i grzybami: sześć"], ["Bilberries: seven, very small", "Z jagodami: siedem, malutkich"]])
		"jadzia":
			var k: String = Jars.of_month(int(town.life.Year.at(town.life.day)[0]))
			var f: Array = Jars.KINDS[k]["name"]
			var cold: bool = int(town.life.Year.at(town.life.day)[0]) in [1, 2, 3, 4, 12]
			_levels(who, "jars", "jar_game", ["Into jars with Pani Jadzia", "Słoiki z panią Jadzią"], ["%sToday it's %s. I'll throw, you catch!" % ["The apples have waited in my cellar since autumn. " if cold else "Everything's ripe at once! ", f[0]], "%sDziś robimy: %s. Ja rzucam, ty łapiesz!" % ["Jabłka czekały w piwnicy od jesieni. " if cold else "Wszystko dojrzało naraz! ", f[1]]], [["Three jars", "Trzy słoiki"], ["Four jars", "Cztery słoiki"], ["Five jars, and quickly", "Pięć słoików, i to szybko"]])
		"romek":
			if int(town.life.stars.get("romek", 0)) >= 3 and town.maluch and not town.maluch.mine():
				h.ask(["Pan Romek", "Pan Romek"], ["You've got a better eye than my brother-in-law! Listen: behind the van stands my old Maluch. Small, loud, and it starts on every second try. For somebody like you, %d zł, and it's yours." % town.maluch.PRICE, "Masz lepsze oko niż mój szwagier! Słuchaj: za furgonetką stoi mój stary Maluch. Mały, głośny i zapala za drugim razem. Tobie oddam go za %d zł." % town.maluch.PRICE],
					[["Buy the Maluch: %d zł" % town.maluch.PRICE, "Kup Malucha za %d zł" % town.maluch.PRICE, town.maluch.buy], ["Move some more furniture", "Poprzesuwaj meble", _rooms]])
			else:
				_rooms()
		"stefa": h.how("clothes", h.open.bind("clothshop"))
		"gosia", "hubert": h.how("decor", h.open.bind("decorshop", who))
		"alojzy": h.how("swap", h.open.bind("swap"))


func _rooms() -> void:
	_levels("romek", "van", "van_game", ["Moving house", "Przeprowadzka"], ["Nothing goes over anything, my back won't have it: we slide! The red wardrobe has to come out of the door. Which flat?", "Nic nie podnosimy, bo mój kręgosłup się nie zgadza: przesuwamy! Czerwona szafa musi wyjechać przez drzwi. Które mieszkanie?"], [["A small room", "Mały pokój"], ["Grandmother's parlour", "Salon u babci"], ["The professor's study", "Gabinet profesora"]])


func _levels(who: String, how: String, game: String, title: Array, text: Array, names: Array) -> void:
	var s := int(town.life.stars.get(who, 0))
	var ways: Array = []
	if who == "kuba" and Net.is_online():                                  # (a friend from the Wi-Fi nearby: against each other)
		for id: int in town.together.friends_near(_y(TABLE), 25.0).slice(0, 2):
			ways.append(["Against %s!" % Net.player_name(id), "Gra: %s i ty!" % Net.player_name(id), town.together.pong_ask.bind(id)])
	for i in 3:
		var mark := "★  " if s > i else "☆  "
		ways.append([mark + names[i][0], mark + names[i][1], town.hud.how.bind(how, start.bind(game, i + 1))])
	town.hud.ask(title, text, ways)


func start(game: String, level: int) -> void:
	var g: Control = load("res://scripts/%s.gd" % game).new()
	g.level = level
	town.hud.play(g, true)


# ------------------------------------------------------------------ the stalls' pages
func shop(hud: CanvasLayer, who: String) -> void:
	var life: Node = town.life
	var name_: String = life.People.LIST[who]["name"]
	var v: VBoxContainer = hud._sheet(Words.two("%s: pots and plants" % name_, "%s: ceramika i rośliny" % name_) if who == "gosia" else Words.two("%s: furniture" % name_, "%s: meble" % name_), 1080)
	v.add_child(UI.text(Words.two("You've got %d zł. Where it stands you decide at home: open your chest." % life.money, "Masz %d zł. Gdzie co stanie, zdecydujesz w domu: otwórz skrzynię." % life.money), 23))
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 10)
	v.add_child(g)
	for id: String in Decor.LIST:
		var q: Dictionary = Decor.LIST[id]
		if q["from"] != who:
			continue
		var got: bool = town.decor.owned(id)
		var t: Button = town.decor.tile(id, Words.two("Yours", "Już masz") if got else "%d zł" % q["price"], false, func() -> void:
			if life.money < int(q["price"]):
				hud.tell("You need %d zł more. Somebody's sure to have a job for you!" % (int(q["price"]) - life.money), "Brakuje ci %d zł. Ktoś na pewno ma dla ciebie pracę!" % (int(q["price"]) - life.money))
			elif town.decor.buy(id):
				hud.tell(q["say"][0], q["say"][1])
				hud._clear()
				hud.page = "decorshop"
				shop(hud, who), got)
		t.custom_minimum_size = Vector2(158, 176)
		g.add_child(t)


## Pan Alojzy doesn't want money (asked: "three jars of your plums for a chicken... people like different things"): for jars, old things; for a plate of pierogi, once a day, something for your shelves
func offers() -> Array:
	var life: Node = town.life
	var out: Array = []
	for id: String in Decor.LIST:
		if Decor.LIST[id].has("jars") and not town.decor.owned(id):
			out.append(["thing", id, int(Decor.LIST[id]["jars"]), 0])
	out = out.slice(0, 5)
	var f := food_today()
	if f != "":
		out.append(["food", f, 0, 1])
	return out


## A food you haven't got, today's: nothing that belongs to a feast
func food_today() -> String:
	var life: Node = town.life
	if life.today.has("swapped"):
		return ""
	var can: Array = life.Foods.ready().filter(func(f: String) -> bool: return not life.has(f) and life.Foods.LIST[f]["shelf"] != "feasts" and not life.Foods.LIST[f].has("price"))
	return "" if can.is_empty() else can[(life.day * 7) % can.size()]


func swap(i: int) -> bool:
	var l := offers()
	if i >= l.size():
		return false
	var q: Array = l[i]
	var life: Node = town.life
	if jar_count() < q[2] or plates() < q[3] or q[0] == "food" and life.bag.size() >= life.room():
		return false
	take_jars(q[2])
	life.told["plates"] = plates() - q[3]
	if q[0] == "thing":
		town.decor.get_it(q[1])
	else:
		life.today["swapped"] = 1
		life.bag.append(q[1])
	life.save()
	Sfx.near("coin")
	return true


func swaps(hud: CanvasLayer) -> void:
	var life: Node = town.life
	var v: VBoxContainer = hud._sheet(Words.two("Pan Alojzy swaps", "Pan Alojzy wymienia"), 1080)
	v.add_child(UI.text(Words.two("\"Money? What for? Jars, that's what I like!\"  You have: %d jars, %d plates of pierogi." % [jar_count(), plates()], "„Pieniądze? A po co? Słoiki, to jest coś!”  Masz: słoiki %d, talerze pierogów %d." % [jar_count(), plates()]), 23, UI.INK, 1000))
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 10)
	v.add_child(g)
	var l := offers()
	for i in l.size():
		var q: Array = l[i]
		var price := Words.two("%d jars" % q[2], "%d słoiki" % q[2] if q[2] < 5 else "%d słoików" % q[2]) if q[2] > 0 else Words.two("a plate of pierogi", "talerz pierogów")
		var f := func() -> void:
			if swap(i):
				if q[0] == "thing":
					hud.tell(Decor.LIST[q[1]]["say"][0], Decor.LIST[q[1]]["say"][1])
				else:
					hud.tell("Into your basket: %s." % life.Foods.LIST[q[1]]["name"][0], "Do koszyka: %s." % (life.Foods.LIST[q[1]]["name"][1] as String).to_lower())
				hud._clear()
				hud.page = "swap"
				swaps(hud)
			elif q[0] == "food" and plates() > 0:
				hud.tell("Your basket's full. Take it home first.", "Koszyk jest pełny. Najpierw zanieś zakupy do domu.")
			else:
				hud.tell("You haven't got enough. Pani Jadzia by Park Roth makes jars with you, Pani Róża behind the Rynek makes pierogi.", "Masz za mało. Słoiki robi z tobą pani Jadzia koło Parku Roth, a pierogi pani Róża w podwórku za Rynkiem.")
		if q[0] == "thing":
			var t: Button = town.decor.tile(q[1], price, false, f)
			t.custom_minimum_size = Vector2(158, 176)
			g.add_child(t)
		else:
			var b := UI.button("", f, UI.SOFT, 16, 160)
			b.name = "Thing_" + q[1]
			b.custom_minimum_size = Vector2(158, 176)
			var c := UI.column(0)
			c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(c)
			c.add_child(UI.picture(hud.pics.of(q[1]), 92))
			for t: Array in [[Words.pick(life.Foods.LIST[q[1]]["name"]), 14, UI.INK], [price, 15, UI.GREEN]]:
				var w := UI.text(t[0], t[1], t[2], 140)
				w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				c.add_child(w)
			g.add_child(b)
	if l.is_empty():
		v.add_child(UI.text(Words.two("You've got everything I had! Come again tomorrow.", "Masz już wszystko, co miałem! Wpadnij jutro."), 24))
