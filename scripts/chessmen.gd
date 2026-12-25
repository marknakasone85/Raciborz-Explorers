extends RefCounted
## Turned wooden chessmen (kit.gd), about 0.3 m high at scale 1: mesh(1 pawn .. 6 king, white). table(): Pan Bolek's table with the men on it, and two stools.

const Kit := preload("res://scripts/kit.gd")
const PALE := Color(0.90, 0.76, 0.54)
const DARK := Color(0.36, 0.19, 0.11)
static var _kept := {}


static func mesh(p: int, white: bool) -> ArrayMesh:
	var key := p if white else -p
	if _kept.has(key):
		return _kept[key]
	var k := Kit.new()
	var c := PALE if white else DARK
	var foot := [[0.085, 0.0], [0.095, 0.008], [0.095, 0.024], [0.078, 0.034], [0.082, 0.044], [0.060, 0.058]]
	var tall: float = [0.0, 0.10, 0.10, 0.17, 0.12, 0.21, 0.23][p]
	if p != 2:
		var body: Array = foot + [[0.040, 0.085], [0.030, 0.06 + tall * 0.7], [0.034, 0.055 + tall], [0.056, 0.060 + tall], [0.056, 0.070 + tall], [0.036, 0.076 + tall]]
		k.turn(Vector3.ZERO, body, c, Kit.WOOD, 24)
	var y := 0.076 + tall
	match p:
		1:
			k.ball(Vector3(0, y + 0.034, 0), Vector3(0.046, 0.046, 0.046), c, Kit.WOOD, 20)
		2:                                                    # a horse's head
			k.turn(Vector3.ZERO, foot + [[0.050, 0.075], [0.0001, 0.080]], c, Kit.WOOD, 24)
			k.tube([Vector3(0, 0.06, 0.02), Vector3(0, 0.12, 0.030), Vector3(0, 0.185, 0.012), Vector3(0, 0.225, -0.018), Vector3(0, 0.215, -0.060), Vector3(0, 0.185, -0.092)], [0.052, 0.050, 0.044, 0.038, 0.030, 0.021], c, Kit.WOOD, 16)
			for s: float in [-1.0, 1.0]:
				k.turn(Vector3(s * 0.018, 0.245, 0.0), [[0.012, 0.0], [0.009, 0.018], [0.0001, 0.034]], c, Kit.WOOD, 9)
				k.ball(Vector3(s * 0.031, 0.222, -0.040), Vector3(0.006, 0.006, 0.006), Color(0.08, 0.05, 0.04), Kit.GLAZE, 8)
			for i in 6:
				k.ball(Vector3(0, 0.235 - i * 0.027, 0.030 + 0.020 * sin(i * 0.6)), Vector3(0.013, 0.020, 0.018), c.darkened(0.25), Kit.WOOD, 9)
		3:
			k.turn(Vector3(0, y, 0), [[0.030, 0.0], [0.046, 0.022], [0.044, 0.045], [0.024, 0.078], [0.0001, 0.090]], c, Kit.WOOD, 20)
			k.ball(Vector3(0, y + 0.096, 0), Vector3.ONE * 0.014, c, Kit.WOOD, 12)
			k.box(Vector3(0.022, y + 0.030, 0), Vector3(0.05, 0.007, 0.10), Color(0.12, 0.07, 0.05), Kit.PAINT, 0.001)
		4:
			k.turn(Vector3(0, y, 0), [[0.036, 0.0], [0.058, 0.014], [0.060, 0.050], [0.044, 0.050], [0.042, 0.030], [0.0001, 0.028]], c, Kit.WOOD, 24)
			for i in 6:
				var a := TAU * i / 6.0
				k.at_ = Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.052, y + 0.048, sin(a) * 0.052))
				k.box(Vector3.ZERO, Vector3(0.018, 0.020, 0.028), c, Kit.WOOD, 0.003)
			k.at_ = Transform3D()
		5:
			k.turn(Vector3(0, y, 0), [[0.032, 0.0], [0.044, 0.026], [0.060, 0.056], [0.050, 0.056], [0.030, 0.044], [0.0001, 0.060]], c, Kit.WOOD, 24)
			for i in 8:
				var a := TAU * i / 8.0
				k.ball(Vector3(cos(a) * 0.055, y + 0.062, sin(a) * 0.055), Vector3.ONE * 0.011, Color(0.93, 0.74, 0.28), Kit.METAL, 10)
			k.ball(Vector3(0, y + 0.068, 0), Vector3.ONE * 0.017, c, Kit.WOOD, 14)
		6:
			k.turn(Vector3(0, y, 0), [[0.034, 0.0], [0.050, 0.040], [0.054, 0.056], [0.040, 0.066], [0.0001, 0.074]], c, Kit.WOOD, 24)
			k.box(Vector3(0, y + 0.068, 0), Vector3(0.015, 0.060, 0.013), Color(0.93, 0.74, 0.28), Kit.METAL, 0.003)
			k.box(Vector3(0, y + 0.092, 0), Vector3(0.044, 0.014, 0.012), Color(0.93, 0.74, 0.28), Kit.METAL, 0.003)
	_kept[key] = k.mesh()
	return _kept[key]


## A stone table in the park with a chessboard, its men ready, and two stools. One square is 6 cm
static func table() -> Node3D:
	var root := Node3D.new()
	var k := Kit.new()
	var stone := Color(0.70, 0.68, 0.63)
	k.turn(Vector3.ZERO, [[0.30, 0.0], [0.32, 0.03], [0.20, 0.08], [0.12, 0.16], [0.11, 0.56], [0.20, 0.66], [0.22, 0.69]], stone, Kit.PAINT, 26)
	k.box(Vector3(0, 0.68, 0), Vector3(0.92, 0.07, 0.78), stone, Kit.PAINT, 0.02)
	k.box(Vector3(0, 0.745, 0), Vector3(0.56, 0.018, 0.56), DARK.darkened(0.2), Kit.WOOD, 0.006)
	for i in 64:
		k.box(Vector3((i % 8 - 3.5) * 0.06, 0.762, (3.5 - i / 8) * 0.06), Vector3(0.0592, 0.004, 0.0592), Color(0.93, 0.82, 0.62) if (i % 8 + i / 8) % 2 == 1 else Color(0.48, 0.29, 0.17), Kit.WOOD, 0.001)
	for z: float in [-0.78, 0.78]:
		k.turn(Vector3(0, 0, z), [[0.17, 0.0], [0.18, 0.02], [0.13, 0.08], [0.13, 0.36], [0.19, 0.42], [0.19, 0.46], [0.17, 0.475], [0.0001, 0.475]], stone, Kit.PAINT, 22)
	k.put(root)
	for i in 64:
		var r := i / 8
		if r in [2, 3, 4, 5]:
			continue
		var m := MeshInstance3D.new()
		m.mesh = mesh([4, 2, 3, 5, 6, 3, 2, 4][i % 8] if r in [0, 7] else 1, r < 4)
		m.position = Vector3((i % 8 - 3.5) * 0.06, 0.766, (3.5 - r) * 0.06)
		m.scale = Vector3.ONE * 0.27
		m.rotation.y = 0.0 if r < 4 else PI
		m.visibility_range_end = 30.0
		root.add_child(m)
	var body := StaticBody3D.new()
	for q: Array in [[Vector3(0, 0.38, 0), Vector3(0.9, 0.76, 0.76)], [Vector3(0, 0.24, 0.78), Vector3(0.34, 0.48, 0.34)], [Vector3(0, 0.24, -0.78), Vector3(0.34, 0.48, 0.34)]]:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		body.add_child(c)
	root.add_child(body)
	return root
