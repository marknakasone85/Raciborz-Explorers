extends RefCounted
## What the food looks like (data/foods.gd): model(id) -> a Node3D standing on 0,0,0, about 25 cm high, its front towards +z. Larger than life, like the other game's pierogi. ghost: only its shape.

const Kit := preload("res://scripts/kit.gd")
static var _kept := {}


static func mesh(id: String) -> ArrayMesh:
	if not _kept.has(id):
		var k := Kit.new()
		(load("res://scripts/food.gd") as GDScript).call("_" + id, k)
		_kept[id] = k.mesh()
	return _kept[id]


static func has(id: String) -> bool:
	return id in ["flour", "eggs", "potatoes", "chicken", "ryebread", "roll", "milk", "butter", "twarog", "linden", "krowki", "pierogi", "challah", "bagel", "poppyroll", "applecake", "cep", "bay", "chanterelle", "blueberries", "strawberries", "hazelnuts", "acacia", "foresthoney", "gingerbread", "kompot", "wafers", "paczki", "cherries", "cheesecake", "cucumbers", "zurek", "crispbread", "plums", "pancakes", "rolada", "kluski", "modra", "bigos", "kolocz", "buckwheat", "kefir", "plumcake", "golabki", "kisiel", "krupniok", "cream", "cabbage", "beetroot", "oscypek", "comb", "honeybutter", "pears", "jam", "sauerkraut", "wodzionka", "painted", "barszcz", "makowki", "moczka"]


static func model(id: String, ghost := false) -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(id)
	n.add_child(mi)
	if id == "pierogi":                                         # (the real thing: pierogi.gd)
		var P := preload("res://scripts/pierogi.gd")
		for q: Array in [[-0.055, 0.045, -0.035, 0.3], [0.055, 0.045, -0.04, -0.4], [0.0, 0.045, 0.055, 2.9], [0.0, 0.088, -0.005, 1.2]]:
			var p := MeshInstance3D.new()
			p.mesh = P.mesh(0)
			p.scale = Vector3.ONE * 0.24
			p.position = Vector3(q[0], q[1], q[2])
			p.rotation = Vector3(0.12, q[3], 0.0)
			n.add_child(p)
	if id in ["cep", "bay", "chanterelle"]:                      # (as they grew: mushroom.gd)
		for q: Array in [[-0.050, 0.062, 0.020, 0.5, 0.75], [0.052, 0.062, 0.028, -0.6, 0.70], [0.0, 0.070, -0.045, 0.2, 0.85]]:
			var p := MeshInstance3D.new()
			p.mesh = preload("res://scripts/mushroom.gd").mesh(id)
			p.position = Vector3(q[0], q[1], q[2])
			p.rotation = Vector3(q[2] * 5.0, q[3], -q[0] * 6.0)
			p.scale = Vector3.ONE * float(q[4])
			n.add_child(p)
	if ghost:
		for m: MeshInstance3D in n.get_children():
			m.material_override = Kit.ghost()
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif id in LABELS:
		var q: Array = LABELS[id]
		var l := Label3D.new()
		l.text = q[0]
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 64
		l.pixel_size = q[2]
		l.modulate = q[3]
		l.outline_size = 0
		l.shaded = true
		l.double_sided = false
		l.position = q[1]
		l.visibility_range_end = 9.0
		n.add_child(l)
	return n
const LABELS := {"jam": ["TRUSKAWKI", Vector3(0, 0.083, 0.0795), 0.00028, Color(0.70, 0.06, 0.12)], "pears": ["GRUSZKI", Vector3(0, 0.083, 0.0795), 0.00034, Color(0.42, 0.42, 0.10)], "honeybutter": ["MIÓD\nKREMOWANY", Vector3(0, 0.083, 0.0795), 0.00026, Color(0.55, 0.36, 0.08)], "sauerkraut": ["KAPUSTA\nKISZONA", Vector3(0, 0.083, 0.0795), 0.00028, Color(0.32, 0.42, 0.14)], "plums": ["POWIDŁA", Vector3(0, 0.083, 0.0795), 0.00030, Color(0.30, 0.10, 0.24)], "cherries": ["WIŚNIE", Vector3(0, 0.083, 0.0795), 0.00036, Color(0.50, 0.06, 0.12)], "acacia": ["MIÓD\nAKACJOWY", Vector3(0, 0.083, 0.0795), 0.00027, Color(0.40, 0.22, 0.06)], "foresthoney": ["MIÓD\nLEŚNY", Vector3(0, 0.083, 0.0795), 0.00036, Color(0.40, 0.22, 0.06)], "flour": ["MĄKA", Vector3(0, 0.125, 0.0585), 0.00055, Color(0.20, 0.30, 0.55)], "linden": ["MIÓD\nLIPOWY", Vector3(0, 0.083, 0.0795), 0.00036, Color(0.40, 0.22, 0.06)],
	"butter": ["MASŁO", Vector3(-0.035, 0.036, 0.0605), 0.00040, Color(0.95, 0.95, 0.90)], "milk": ["MLEKO", Vector3(0, 0.080, 0.0515), 0.00036, Color(0.15, 0.35, 0.65)]}


# ------------------------------------------------------------------ one by one
static func _flour(k: Kit) -> void:                     # a paper bag, folded over at the top
	var paper := Color(0.90, 0.84, 0.72)
	k.box(Vector3(0, 0, 0), Vector3(0.150, 0.190, 0.108), paper, Kit.PAINT, 0.016)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(0, 0.186, 0))
	k.box(Vector3(0, 0, 0), Vector3(0.140, 0.034, 0.050), paper.darkened(0.04), Kit.PAINT, 0.014)
	k.box(Vector3(0, 0.020, 0.012), Vector3(0.142, 0.022, 0.034), paper.darkened(0.09), Kit.PAINT, 0.009)
	k.at_ = Transform3D()
	k.box(Vector3(0, 0.068, 0.0545), Vector3(0.118, 0.086, 0.006), Color(0.98, 0.95, 0.86), Kit.PAINT, 0.003)
	for s: float in [-1.0, 1.0]:                                # an ear of wheat on each side of the name
		for i in 5:
			k.ball(Vector3(s * (0.018 + 0.006 * (i % 2)), 0.080 + i * 0.006, 0.0585), Vector3(0.005, 0.007, 0.002), Color(0.86, 0.62, 0.20), Kit.PAINT, 8)
	k.box(Vector3(0, 0.148, 0.0550), Vector3(0.152, 0.010, 0.004), Color(0.74, 0.18, 0.16), Kit.PAINT, 0.002)


static func _eggs(k: Kit) -> void:                      # six of them in a grey carton
	var card := Color(0.60, 0.60, 0.56)
	k.box(Vector3(0, 0, 0), Vector3(0.235, 0.038, 0.165), card, Kit.BAKED, 0.014)
	for i in 3:
		for j in 2:
			var o := Vector3(-0.072 + i * 0.072, 0, -0.036 + j * 0.072)
			k.turn(o, [[0.036, 0.030], [0.036, 0.046], [0.031, 0.052], [0.026, 0.046]], card.lightened(0.05), Kit.BAKED, 16)
			var c := [Color(0.90, 0.72, 0.54), Color(0.95, 0.90, 0.82), Color(0.80, 0.56, 0.38)][(i * 2 + j) % 3] as Color
			k.turn(o + Vector3(0, 0.030, 0), [[0.0001, 0.0], [0.014, 0.003], [0.024, 0.014], [0.0285, 0.030], [0.027, 0.046], [0.020, 0.062], [0.010, 0.073], [0.0001, 0.076]], c, Kit.SOFT, 18)


static func _potatoes(k: Kit) -> void:                  # in a bast basket
	k.turn(Vector3.ZERO, [[0.075, 0.0], [0.095, 0.006], [0.112, 0.060], [0.116, 0.084], [0.110, 0.088], [0.104, 0.080], [0.095, 0.050]], Color(0.66, 0.46, 0.24), Kit.WOOD, 24)
	for y: float in [0.020, 0.042, 0.064]:
		k.turn(Vector3.ZERO, [[0.098 + y * 0.24, y - 0.007], [0.104 + y * 0.24, y], [0.098 + y * 0.24, y + 0.007]], Color(0.54, 0.35, 0.17), Kit.WOOD, 24)
	for q: Array in [[-0.05, 0.085, 0.03, 1.0], [0.045, 0.082, 0.045, 0.9], [0.0, 0.090, -0.05, 1.1], [0.06, 0.090, -0.025, 0.8], [-0.06, 0.088, -0.035, 0.85], [0.0, 0.130, 0.01, 1.05], [0.03, 0.118, -0.01, 0.7]]:
		k.at_ = Transform3D(Basis.from_euler(Vector3(q[0] * 9.0, q[2] * 30.0, q[0] * 14.0)), Vector3(q[0], q[1], q[2]))
		k.ball(Vector3.ZERO, Vector3(0.046, 0.032, 0.035) * float(q[3]), Color(0.74, 0.58, 0.34).darkened(0.06 * absf(q[0]) * 10.0), Kit.BAKED, 16, 0.05)
	k.at_ = Transform3D()


static func _chicken(k: Kit) -> void:                   # roasted, on a dish
	k.turn(Vector3.ZERO, [[0.08, 0.0], [0.12, 0.006], [0.148, 0.018], [0.152, 0.022], [0.146, 0.022], [0.115, 0.012], [0.0001, 0.010]], Color(0.93, 0.93, 0.95), Kit.GLAZE, 32, Vector2(1.0, 0.78))
	var skin := Color(0.76, 0.42, 0.15)
	k.ball(Vector3(-0.010, 0.072, 0), Vector3(0.092, 0.058, 0.066), skin, Kit.SOFT, 24, 0.02)
	k.ball(Vector3(-0.050, 0.086, 0), Vector3(0.050, 0.046, 0.056), skin.lightened(0.05), Kit.SOFT, 20, 0.02)
	for s: float in [-1.0, 1.0]:
		k.tube([Vector3(0.028, 0.052, s * 0.052), Vector3(0.062, 0.070, s * 0.058), Vector3(0.095, 0.088, s * 0.044), Vector3(0.112, 0.097, s * 0.038)], [0.022, 0.030, 0.015, 0.008], skin.darkened(0.10), Kit.SOFT, 14)
		k.tube([Vector3(0.108, 0.095, s * 0.039), Vector3(0.132, 0.107, s * 0.034)], [0.007, 0.006], Color(0.93, 0.88, 0.76), Kit.SOFT, 10)
		k.ball(Vector3(0.134, 0.108, s * 0.034), Vector3(0.010, 0.009, 0.010), Color(0.93, 0.88, 0.76), Kit.SOFT, 10)
		k.tube([Vector3(-0.055, 0.080, s * 0.050), Vector3(-0.030, 0.062, s * 0.076), Vector3(0.000, 0.066, s * 0.072)], [0.014, 0.015, 0.009], skin.darkened(0.05), Kit.SOFT, 12)
	for i in 7:                                                 # parsley round it
		var a := TAU * i / 7.0 + 0.3
		k.ball(Vector3(cos(a) * 0.112, 0.021, sin(a) * 0.086), Vector3(0.015, 0.008, 0.012), Color(0.22, 0.46, 0.14), Kit.BAKED, 8, 0.3)


static func _ryebread(k: Kit) -> void:                  # an oval loaf with three cuts and flour on it
	var crust := Color(0.44, 0.24, 0.11)
	k.turn(Vector3.ZERO, [[0.085, 0.0], [0.116, 0.012], [0.128, 0.038], [0.124, 0.066], [0.106, 0.090], [0.074, 0.106], [0.036, 0.114], [0.0001, 0.116]], crust, Kit.BAKED, 30, Vector2(1.0, 0.68), 0.012)
	var rings := [[0.128, 0.038], [0.124, 0.066], [0.106, 0.090], [0.074, 0.106], [0.036, 0.114], [0.0, 0.116]]
	var top := func(x: float, z: float) -> float:               # how high the crust is there
		var r := Vector2(x, z / 0.68).length()
		for q in rings.size() - 1:
			if r >= rings[q + 1][0]:
				return lerpf(rings[q + 1][1], rings[q][1], clampf((r - rings[q + 1][0]) / (rings[q][0] - rings[q + 1][0]), 0.0, 1.0))
		return 0.116
	for i in 3:
		var pts: Array = []
		for j in 7:
			var z := lerpf(-0.052, 0.052, j / 6.0)
			var x := -0.055 + i * 0.055 + z * 0.35
			pts.append(Vector3(x, top.call(x, z) - 0.001, z))
		k.tube(pts, [0.002, 0.007, 0.010, 0.011, 0.010, 0.007, 0.002], Color(0.88, 0.70, 0.46), Kit.BAKED, 10)


static func _roll(k: Kit) -> void:
	for q: Array in [[-0.058, 0.0, 0.03, 0.2], [0.060, 0.0, 0.02, -0.3], [0.004, 0.0, -0.055, 1.2], [0.0, 0.056, 0.0, 0.6]]:          # four, one on the others
		k.at_ = Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], q[1], q[2]))
		var c := Color(0.82, 0.54, 0.24)
		k.turn(Vector3.ZERO, [[0.038, 0.0], [0.052, 0.010], [0.056, 0.026], [0.049, 0.044], [0.031, 0.057], [0.0001, 0.061]], c, Kit.BAKED, 22, Vector2(1.0, 0.82))
		k.tube([Vector3(-0.045, 0.043, 0), Vector3(-0.022, 0.0572, 0), Vector3(0.022, 0.0572, 0), Vector3(0.045, 0.043, 0)], [0.002, 0.006, 0.006, 0.002], Color(0.96, 0.84, 0.60), Kit.BAKED, 8)
	k.at_ = Transform3D()


static func _milk(k: Kit) -> void:                      # a glass bottle, full to the neck
	var white := Color(0.97, 0.97, 0.94)
	k.turn(Vector3.ZERO, [[0.044, 0.0], [0.050, 0.004], [0.051, 0.012], [0.051, 0.138], [0.047, 0.158], [0.032, 0.184], [0.025, 0.200], [0.024, 0.226], [0.027, 0.230], [0.027, 0.238]], white, Kit.GLAZE, 28)
	k.turn(Vector3(0, 0.236, 0), [[0.029, -0.008], [0.030, 0.004], [0.026, 0.009], [0.0001, 0.010]], Color(0.20, 0.42, 0.78), Kit.METAL, 24)
	k.turn(Vector3(0, 0.050, 0), [[0.0513, 0.0], [0.0516, 0.004], [0.0516, 0.056], [0.0513, 0.060]], Color(0.80, 0.90, 0.98), Kit.PAINT, 28)


static func _butter(k: Kit) -> void:                    # a block with its paper turned back, a slice cut off
	k.box(Vector3(0.010, 0, 0), Vector3(0.245, 0.010, 0.145), Color(0.66, 0.45, 0.24), Kit.WOOD, 0.005)
	k.box(Vector3(-0.030, 0.010, 0), Vector3(0.130, 0.060, 0.090), Color(0.98, 0.86, 0.46), Kit.SOFT, 0.007)
	k.box(Vector3(-0.045, 0.0085, 0), Vector3(0.108, 0.064, 0.096), Color(0.20, 0.45, 0.72), Kit.METAL, 0.006)
	for s: float in [-1.0, 1.0]:
		k.at_ = Transform3D(Basis(Vector3.RIGHT, s * 1.1) , Vector3(0.012, 0.030, s * 0.048))
		k.box(Vector3(0, -0.012, 0), Vector3(0.026, 0.026, 0.003), Color(0.88, 0.90, 0.93), Kit.METAL, 0.001)
	k.at_ = Transform3D(Basis(Vector3.BACK, 1.25), Vector3(0.105, 0.014, 0.0))
	k.box(Vector3(0, 0, 0), Vector3(0.014, 0.060, 0.086), Color(0.99, 0.89, 0.52), Kit.SOFT, 0.005)
	k.at_ = Transform3D()


static func _twarog(k: Kit) -> void:                    # a wedge with the marks of the cloth on it, on a plate
	k.turn(Vector3.ZERO, [[0.07, 0.0], [0.105, 0.005], [0.132, 0.016], [0.135, 0.020], [0.129, 0.020], [0.100, 0.010], [0.0001, 0.009]], Color(0.36, 0.52, 0.74), Kit.GLAZE, 32)
	var c := Color(0.97, 0.96, 0.91)
	k.turn(Vector3(0, 0.009, 0), [[0.070, 0.0], [0.088, 0.008], [0.093, 0.032], [0.088, 0.060], [0.066, 0.076], [0.0001, 0.080]], c, Kit.BAKED, 28, Vector2(1.0, 0.86), 0.015)
	for i in 5:
		for ax in 2:
			var t := -0.052 + i * 0.026
			var w := sqrt(maxf(0.0, 0.0056 - t * t)) * (0.86 if ax == 0 else 1.0)
			var pts: Array = []
			for j in 7:
				var s := lerpf(-w, w, j / 6.0)
				var p := Vector2(t, s) if ax == 0 else Vector2(s, t * 0.86)
				pts.append(Vector3(p.x, 0.0885 - p.length_squared() * 1.45, p.y))
			k.tube(pts, 0.0016, c.darkened(0.10), Kit.BAKED, 6)


static func _linden(k: Kit) -> void:
	_jar(k, Color(0.93, 0.62, 0.13), Color(0.78, 0.14, 0.14))


static func _acacia(k: Kit) -> void:
	_jar(k, Color(0.98, 0.86, 0.46), Color(0.20, 0.44, 0.72))


static func _foresthoney(k: Kit) -> void:
	_jar(k, Color(0.46, 0.20, 0.07), Color(0.20, 0.46, 0.24))


static func _buckwheat(k: Kit) -> void:
	_jar(k, Color(0.22, 0.08, 0.03), Color(0.50, 0.30, 0.56))


static func _kefir(k: Kit) -> void:                     # a tall mug, white and thick, and the carton
	k.turn(Vector3(-0.050, 0, 0.02), [[0.040, 0.0], [0.045, 0.004], [0.050, 0.120], [0.052, 0.126], [0.047, 0.124], [0.0001, 0.108]], Color(0.62, 0.78, 0.86), Kit.GLAZE, 28)
	k.turn(Vector3(-0.050, 0.110, 0.02), [[0.0465, 0.0], [0.0001, 0.005]], Color(0.98, 0.98, 0.95), Kit.SOFT, 26)
	k.box(Vector3(0.055, 0, -0.02), Vector3(0.078, 0.150, 0.078), Color(0.96, 0.96, 0.94), Kit.PAINT, 0.004)
	k.box(Vector3(0.055, 0.034, 0.0195), Vector3(0.079, 0.060, 0.002), Color(0.18, 0.46, 0.34), Kit.PAINT, 0.001)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.75), Vector3(0.055, 0.148, 0.012))
	k.box(Vector3(0, 0, 0), Vector3(0.078, 0.054, 0.003), Color(0.93, 0.93, 0.90), Kit.PAINT, 0.001)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, -0.75), Vector3(0.055, 0.148, -0.052))
	k.box(Vector3(0, 0, 0), Vector3(0.078, 0.054, 0.003), Color(0.93, 0.93, 0.90), Kit.PAINT, 0.001)
	k.at_ = Transform3D()
	k.box(Vector3(0.055, 0.184, -0.020), Vector3(0.078, 0.022, 0.005), Color(0.93, 0.93, 0.90), Kit.PAINT, 0.001)


static func _plumcake(k: Kit) -> void:                  # a square from the tray: yeast dough, halves of plums, crumble
	k.turn(Vector3.ZERO, [[0.07, 0.0], [0.108, 0.005], [0.135, 0.016], [0.138, 0.020], [0.132, 0.020], [0.104, 0.010], [0.0001, 0.009]], Color(0.90, 0.93, 0.96), Kit.GLAZE, 32)
	k.at_ = Transform3D(Basis(Vector3.UP, -0.30), Vector3(0, 0.010, 0))
	k.box(Vector3.ZERO, Vector3(0.150, 0.042, 0.135), Color(0.90, 0.72, 0.38), Kit.BAKED, 0.010)
	for i in 9:
		var o := Vector3(-0.048 + (i % 3) * 0.048, 0.044, -0.042 + (i / 3) * 0.042)
		k.ball(o, Vector3(0.020, 0.012, 0.016), Color(0.34, 0.08, 0.22), Kit.GLAZE, 14)
		k.ball(o + Vector3(0, 0.007, 0), Vector3(0.013, 0.007, 0.010), Color(0.72, 0.28, 0.16), Kit.GLAZE, 12)
	for i in 40:
		var h := absi(hash([i, 3]))
		k.ball(Vector3(-0.066 + 0.132 * float(h % 97) / 96.0, 0.047, -0.058 + 0.116 * float((h / 97) % 89) / 88.0), Vector3.ONE * (0.004 + 0.003 * float(h % 3)), Color(0.94, 0.80, 0.50), Kit.BAKED, 7)
	k.at_ = Transform3D()


static func _golabki(k: Kit) -> void:                   # two rolls in tomato sauce, dill on top
	k.turn(Vector3.ZERO, [[0.08, 0.0], [0.115, 0.006], [0.140, 0.026], [0.142, 0.030], [0.134, 0.029], [0.108, 0.012], [0.0001, 0.010]], Color(0.95, 0.94, 0.90), Kit.GLAZE, 34)
	k.turn(Vector3(0, 0.014, 0), [[0.112, 0.0], [0.0001, 0.004]], Color(0.82, 0.26, 0.10), Kit.GLAZE, 30, Vector2.ONE, 0.05)
	for i in 2:
		var z := -0.036 + i * 0.070
		k.limb([Vector3(-0.078, 0.040, z), Vector3(-0.050, 0.046, z), Vector3(0.045, 0.046, z), Vector3(0.078, 0.040, z)], [0.022, 0.034, 0.034, 0.022], Color(0.74, 0.78, 0.46), Kit.SOFT, 18)
		for j in 5:
			k.tube([Vector3(-0.055 + j * 0.025, 0.048, z + 0.034), Vector3(-0.045 + j * 0.025, 0.080, z + 0.006), Vector3(-0.040 + j * 0.025, 0.066, z - 0.028)], 0.0016, Color(0.86, 0.88, 0.62), Kit.SOFT, 5)
		k.ball(Vector3(0.005, 0.076, z), Vector3(0.040, 0.007, 0.018), Color(0.86, 0.30, 0.12), Kit.GLAZE, 16)
		for j in 7:
			k.ball(Vector3(-0.022 + j * 0.008, 0.083, z + 0.006 * sin(j * 2.0)), Vector3(0.004, 0.0015, 0.002), Color(0.24, 0.46, 0.14), Kit.SOFT, 6)


static func _kisiel(k: Kit) -> void:                    # in a glass bowl, red and wobbly, a spoon beside it
	k.turn(Vector3.ZERO, [[0.050, 0.0], [0.045, 0.006], [0.016, 0.014], [0.016, 0.034], [0.060, 0.050], [0.092, 0.090], [0.096, 0.112], [0.090, 0.112], [0.084, 0.088], [0.0001, 0.060]], Color(0.82, 0.90, 0.94), Kit.GLAZE, 32)
	k.turn(Vector3(0, 0.080, 0), [[0.088, 0.0], [0.082, 0.024], [0.050, 0.030], [0.0001, 0.032]], Color(0.78, 0.10, 0.20), Kit.GLAZE, 32, Vector2.ONE, 0.02)
	for i in 5:
		k.ball(Vector3(cos(i * 1.4) * 0.035, 0.114, sin(i * 1.4) * 0.035), Vector3.ONE * 0.010, Color(0.52, 0.04, 0.12), Kit.GLAZE, 10)
	k.tube([Vector3(0.050, 0.115, 0.010), Vector3(0.100, 0.150, 0.020), Vector3(0.135, 0.178, 0.025)], 0.004, Color(0.80, 0.82, 0.84), Kit.METAL, 7)


static func _krupniok(k: Kit) -> void:                  # a dark ring on a plate, onion over it
	k.turn(Vector3.ZERO, [[0.08, 0.0], [0.115, 0.006], [0.140, 0.026], [0.142, 0.030], [0.134, 0.029], [0.108, 0.012], [0.0001, 0.010]], Color(0.95, 0.94, 0.90), Kit.GLAZE, 34)
	var pts: Array = []
	for i in 19:
		var a := 0.5 + 5.3 * i / 18.0
		pts.append(Vector3(cos(a) * 0.066, 0.036, sin(a) * 0.066))
	k.limb(pts, 0.024, Color(0.20, 0.10, 0.08), Kit.GLAZE, 14)
	for e: int in [0, 18]:
		k.ball(pts[e] as Vector3, Vector3.ONE * 0.012, Color(0.42, 0.28, 0.20), Kit.SOFT, 10)
	for i in 14:
		var o := pts[2 + i] as Vector3
		k.tube([o + Vector3(-0.012, 0.024, 0.0), o + Vector3(0, 0.030, 0.010), o + Vector3(0.014, 0.024, 0.004)], 0.003, Color(0.92, 0.76, 0.42), Kit.SOFT, 5)


static func _cream(k: Kit) -> void:                     # a stone jug, and a dollop on a wooden spoon
	k.turn(Vector3(-0.020, 0, 0), [[0.050, 0.0], [0.056, 0.006], [0.074, 0.060], [0.066, 0.110], [0.050, 0.140], [0.056, 0.156], [0.050, 0.156], [0.044, 0.140], [0.0001, 0.136]], Color(0.86, 0.80, 0.70), Kit.GLAZE, 30)
	k.turn(Vector3(-0.020, 0.136, 0), [[0.046, 0.0], [0.030, 0.012], [0.0001, 0.018]], Color(0.99, 0.98, 0.94), Kit.SOFT, 26, Vector2.ONE, 0.03)
	for y: float in [0.052, 0.066]:
		k.turn(Vector3(-0.020, y, 0), [[0.0745, 0.0], [0.0755, 0.003], [0.0745, 0.006]], Color(0.22, 0.36, 0.58), Kit.GLAZE, 30)
	k.limb([Vector3(0.050, 0.020, 0.085), Vector3(0.085, 0.022, 0.030), Vector3(0.110, 0.030, -0.050)], [0.024, 0.007, 0.006], Color(0.74, 0.54, 0.32), Kit.WOOD, 11)
	k.ball(Vector3(0.050, 0.038, 0.085), Vector3(0.022, 0.013, 0.022), Color(0.99, 0.98, 0.94), Kit.SOFT, 14)


static func _jam(k: Kit) -> void:
	_jar(k, Color(0.72, 0.05, 0.09), Color(0.76, 0.12, 0.16))


static func _pears(k: Kit) -> void:
	_jar(k, Color(0.90, 0.82, 0.46), Color(0.36, 0.52, 0.22))


static func _honeybutter(k: Kit) -> void:
	_jar(k, Color(0.96, 0.88, 0.66), Color(0.86, 0.62, 0.16))


static func _sauerkraut(k: Kit) -> void:
	_jar(k, Color(0.86, 0.84, 0.58), Color(0.40, 0.56, 0.30))


static func _cabbage(k: Kit) -> void:                   # a head with its outer leaves open
	k.ball(Vector3(0, 0.078, 0), Vector3(0.082, 0.074, 0.082), Color(0.72, 0.82, 0.52), Kit.SOFT, 26, 0.03)
	for i in 9:
		var a := TAU * i / 9.0
		var d := Vector3(cos(a), 0, sin(a))
		k.limb([d * 0.03 + Vector3(0, 0.012, 0), d * 0.092 + Vector3(0, 0.045, 0), d * 0.108 + Vector3(0, 0.095, 0)], [0.030, 0.034, 0.012], Color(0.48, 0.66, 0.30).lightened(0.10 * float(i % 2)), Kit.SOFT, 9)
		k.tube([d * 0.05 + Vector3(0, 0.020, 0), d * 0.118 + Vector3(0, 0.055, 0), d * 0.118 + Vector3(0, 0.100, 0)], 0.003, Color(0.86, 0.92, 0.70), Kit.SOFT, 5)


static func _beetroot(k: Kit) -> void:                  # three with their leaves
	for q: Array in [[-0.055, 0.0, 0.3], [0.050, 0.030, -0.4], [0.010, -0.055, 1.4]]:
		var o := Vector3(q[0], 0.040, q[1])
		k.ball(o, Vector3(0.044, 0.040, 0.044), Color(0.40, 0.05, 0.16), Kit.SOFT, 20, 0.03)
		k.limb([o + Vector3(cos(q[2]) * 0.040, -0.008, sin(q[2]) * 0.040), o + Vector3(cos(q[2]) * 0.085, -0.030, sin(q[2]) * 0.085)], [0.012, 0.002], Color(0.40, 0.05, 0.16), Kit.SOFT, 8)
		for i in 4:
			var a: float = q[2] + 2.4 + i * 0.5
			var t := o + Vector3(cos(a) * 0.05, 0.10 + 0.012 * i, sin(a) * 0.05)
			k.tube([o + Vector3(0, 0.035, 0), t], 0.004, Color(0.62, 0.08, 0.22), Kit.SOFT, 6)
			k.ball(t + Vector3(0, 0.030, 0), Vector3(0.022, 0.038, 0.007), Color(0.24, 0.46, 0.18), Kit.SOFT, 10)


static func _oscypek(k: Kit) -> void:                   # a spindle, golden brown, with its pattern; two slices
	k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.105, 0.048, -0.020))
	k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.020, 0.004], [0.044, 0.050], [0.047, 0.095], [0.047, 0.115], [0.044, 0.160], [0.020, 0.206], [0.0001, 0.210]], Color(0.84, 0.54, 0.20), Kit.BAKED, 28)
	for y: float in [0.082, 0.098, 0.114, 0.130]:
		k.turn(Vector3(0, y, 0), [[0.0465, 0.0], [0.0500, 0.004], [0.0465, 0.008]], Color(0.70, 0.40, 0.12), Kit.BAKED, 28)
	k.at_ = Transform3D()
	for i in 2:
		k.at_ = Transform3D(Basis.from_euler(Vector3(PI * 0.5 - 0.35, 0.4 * i, 0)), Vector3(-0.030 + i * 0.065, 0.028, 0.062))
		k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.034, 0.0], [0.036, 0.004], [0.034, 0.008], [0.0001, 0.008]], Color(0.96, 0.88, 0.64), Kit.SOFT, 22)
	k.at_ = Transform3D()


static func _comb(k: Kit) -> void:                      # on a small plate, dripping
	k.turn(Vector3.ZERO, [[0.07, 0.0], [0.108, 0.005], [0.135, 0.016], [0.138, 0.020], [0.132, 0.020], [0.104, 0.010], [0.0001, 0.009]], Color(0.95, 0.95, 0.93), Kit.GLAZE, 32)
	k.turn(Vector3(0, 0.010, 0), [[0.098, 0.0], [0.0001, 0.004]], Color(0.90, 0.60, 0.12), Kit.GLAZE, 26, Vector2.ONE, 0.06)
	k.box(Vector3(0, 0.012, 0), Vector3(0.150, 0.040, 0.095), Color(0.90, 0.64, 0.18), Kit.GLAZE, 0.006)
	for i in 9:
		for j in 6:
			var p := Vector3(-0.064 + i * 0.0160, 0.052, -0.038 + j * 0.0152 + 0.0076 * (i % 2))
			if absf(p.z) < 0.043:
				k.turn(p, [[0.0078, 0.0], [0.0076, 0.004], [0.0062, 0.004], [0.0001, 0.001]], Color(0.96, 0.76, 0.30) if (i + j) % 4 != 0 else Color(0.80, 0.48, 0.08), Kit.GLAZE, 6)


static func _soup(k: Kit, soup: Color, col := Color(0.94, 0.94, 0.92)) -> void:
	k.turn(Vector3.ZERO, [[0.050, 0.0], [0.055, 0.006], [0.092, 0.040], [0.112, 0.074], [0.118, 0.082], [0.110, 0.082], [0.086, 0.046], [0.0001, 0.034]], col, Kit.GLAZE, 36)
	k.turn(Vector3(0, 0.064, 0), [[0.0985, 0.0], [0.0001, 0.001]], soup, Kit.GLAZE, 36)


static func _wodzionka(k: Kit) -> void:                 # bread in broth, garlic, eyes of fat
	_soup(k, Color(0.76, 0.58, 0.30), Color(0.32, 0.44, 0.58))
	for i in 9:
		k.at_ = Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(cos(i * 2.4) * 0.060 * sqrt(i / 9.0) * 1.3, 0.058, sin(i * 2.4) * 0.060 * sqrt(i / 9.0) * 1.3))
		k.box(Vector3.ZERO, Vector3(0.026, 0.020, 0.022), Color(0.62, 0.42, 0.22), Kit.BAKED, 0.004)
	k.at_ = Transform3D()
	for i in 14:
		k.ball(Vector3(cos(i * 2.0) * 0.080, 0.0655, sin(i * 2.0) * 0.080 * (0.6 + 0.03 * i)), Vector3(0.006, 0.001, 0.006), Color(0.95, 0.80, 0.36), Kit.GLAZE, 8)


static func _painted(k: Kit) -> void:                   # five eggs in a nest of cress
	for i in 70:
		var a := i * 2.4
		var r := 0.105 * sqrt(i / 70.0)
		k.tube([Vector3(cos(a) * r, 0.0, sin(a) * r), Vector3(cos(a) * r * 1.1, 0.030 + 0.012 * (i % 3), sin(a) * r * 1.1)], 0.003, Color(0.34, 0.58, 0.22), Kit.SOFT, 4)
	for i in 5:
		var p := Vector3(cos(i * TAU / 5.0) * 0.060, 0.050, sin(i * TAU / 5.0) * 0.060)
		var c: Color = [Color(0.76, 0.12, 0.16), Color(0.16, 0.36, 0.66), Color(0.90, 0.68, 0.14), Color(0.24, 0.52, 0.28), Color(0.46, 0.24, 0.56)][i]
		k.at_ = Transform3D(Basis.from_euler(Vector3(0.5 * sin(i * 2.0), i * 1.3, 0.5 * cos(i * 2.0))), p)
		k.ball(Vector3.ZERO, Vector3(0.028, 0.037, 0.028), c, Kit.GLAZE, 20)
		for y: float in [-0.012, 0.012]:
			k.turn(Vector3(0, y, 0), [[0.0268, -0.0015], [0.0276, 0.0], [0.0268, 0.0015]], Color(0.97, 0.95, 0.88), Kit.GLAZE, 20)
		for j in 8:
			k.ball(Vector3(cos(j * TAU / 8.0) * 0.0278, 0.0, sin(j * TAU / 8.0) * 0.0278), Vector3.ONE * 0.0032, Color(0.97, 0.95, 0.88), Kit.GLAZE, 6)
		k.at_ = Transform3D()


static func _barszcz(k: Kit) -> void:                   # clear and red, five little ears
	_soup(k, Color(0.52, 0.03, 0.10))
	for i in 5:
		var a := i * 1.26
		var p := Vector3(cos(a) * 0.050, 0.066, sin(a) * 0.050)
		k.ball(p, Vector3(0.018, 0.012, 0.015), Color(0.95, 0.86, 0.72), Kit.SOFT, 14)
		for e: float in [-1.0, 1.0]:
			k.ball(p + Vector3(cos(a + e * 0.9), 0.1, sin(a + e * 0.9)) * 0.019, Vector3(0.008, 0.007, 0.008), Color(0.93, 0.82, 0.68), Kit.SOFT, 9)


static func _makowki(k: Kit) -> void:                   # a glass bowl: white, black, white, black; nuts on top
	k.turn(Vector3.ZERO, [[0.055, 0.0], [0.092, 0.010], [0.100, 0.050], [0.102, 0.098], [0.096, 0.098], [0.094, 0.050], [0.0001, 0.012]], Color(0.84, 0.90, 0.93), Kit.GLAZE, 32)
	for i in 4:
		k.turn(Vector3(0, 0.014 + i * 0.020, 0), [[0.100, 0.0], [0.1035, 0.010], [0.1005, 0.020], [0.0001, 0.020]], Color(0.95, 0.92, 0.84) if i % 2 == 0 else Color(0.14, 0.13, 0.17), Kit.SOFT, 30, Vector2.ONE, 0.01)
	for i in 11:
		var a := i * 2.4
		k.ball(Vector3(cos(a) * 0.022 * sqrt(i), 0.098, sin(a) * 0.022 * sqrt(i)), Vector3(0.010, 0.006, 0.007), [Color(0.74, 0.50, 0.28), Color(0.92, 0.82, 0.62), Color(0.30, 0.12, 0.10)][i % 3], Kit.BAKED, 9)


static func _moczka(k: Kit) -> void:                    # dark and thick, in a brown bowl, almonds and plums in it
	_soup(k, Color(0.24, 0.11, 0.06), Color(0.66, 0.44, 0.26))
	for i in 13:
		var a := i * 2.4
		var p := Vector3(cos(a) * 0.024 * sqrt(i), 0.067, sin(a) * 0.024 * sqrt(i))
		if i % 3 == 0:
			k.ball(p, Vector3(0.016, 0.009, 0.013), Color(0.14, 0.05, 0.10), Kit.GLAZE, 12)
		else:
			k.at_ = Transform3D(Basis(Vector3.UP, a), p)
			k.ball(Vector3.ZERO, Vector3(0.012, 0.004, 0.006), Color(0.93, 0.84, 0.66), Kit.SOFT, 10)
			k.at_ = Transform3D()


static func _jar(k: Kit, amber: Color, check: Color) -> void:                    # a fat jar with a cloth over the lid
	k.turn(Vector3.ZERO, [[0.060, 0.0], [0.072, 0.006], [0.078, 0.022], [0.078, 0.118], [0.072, 0.136], [0.060, 0.146], [0.060, 0.154]], amber, Kit.GLAZE, 30)
	k.turn(Vector3(0, 0.148, 0), [[0.080, -0.012], [0.078, -0.008], [0.064, 0.006], [0.065, 0.016], [0.058, 0.024], [0.0001, 0.026]], Color(0.95, 0.93, 0.86), Kit.CLOTH, 30, Vector2.ONE, 0.03)
	for i in 10:                                                # red checks on it
		var a := TAU * i / 10.0
		k.tube([Vector3(cos(a) * 0.079, 0.1395, sin(a) * 0.079), Vector3(cos(a) * 0.0655, 0.156, sin(a) * 0.0655), Vector3(cos(a) * 0.056, 0.1735, sin(a) * 0.056), Vector3(cos(a) * 0.012, 0.1745, sin(a) * 0.012)], 0.0026, check, Kit.CLOTH, 6)
	k.turn(Vector3(0, 0.151, 0), [[0.0655, -0.003], [0.069, 0.0], [0.0655, 0.003]], Color(0.70, 0.56, 0.32), Kit.CLOTH, 26)
	k.turn(Vector3(0, 0.050, 0), [[0.0783, 0.0], [0.0788, 0.003], [0.0788, 0.060], [0.0783, 0.063]], Color(0.98, 0.93, 0.78), Kit.PAINT, 30)


static func _krowki(k: Kit) -> void:                    # fudge in twisted papers, in a glass bowl
	k.turn(Vector3.ZERO, [[0.050, 0.0], [0.056, 0.004], [0.040, 0.014], [0.082, 0.032], [0.106, 0.062], [0.110, 0.074], [0.105, 0.074], [0.076, 0.038], [0.0001, 0.028]], Color(0.70, 0.86, 0.90), Kit.GLAZE, 30)
	for q: Array in [[-0.05, 0.062, 0.03, 0.2], [0.045, 0.062, 0.04, 1.2], [0.0, 0.062, -0.05, 2.3], [0.06, 0.066, -0.025, 0.7], [-0.058, 0.066, -0.03, 1.9], [0.0, 0.096, 0.018, 0.5], [0.030, 0.092, -0.016, 2.0], [-0.022, 0.094, -0.022, 1.3]]:
		k.at_ = Transform3D(Basis.from_euler(Vector3(q[2] * 5.0, q[3], q[0] * 6.0)), Vector3(q[0], q[1], q[2]))
		k.box(Vector3(0, -0.011, 0), Vector3(0.050, 0.022, 0.026), Color(0.98, 0.90, 0.62), Kit.PAINT, 0.006)
		k.box(Vector3(0, -0.0115, 0), Vector3(0.022, 0.023, 0.027), Color(0.80, 0.16, 0.14), Kit.PAINT, 0.004)
		for s: float in [-1.0, 1.0]:
			k.turn_side(Vector3(s * 0.025, 0, 0), s, Color(0.98, 0.92, 0.70))
	k.at_ = Transform3D()


static func _pierogi(k: Kit) -> void:                   # (the plate; model() puts them on it)
	k.turn(Vector3.ZERO, [[0.07, 0.0], [0.108, 0.005], [0.140, 0.018], [0.143, 0.022], [0.137, 0.022], [0.104, 0.011], [0.0001, 0.010]], Color(0.95, 0.95, 0.96), Kit.GLAZE, 36)
	k.turn(Vector3.ZERO, [[0.1255, 0.0185], [0.1300, 0.0210], [0.1330, 0.0225]], Color(0.20, 0.36, 0.66), Kit.GLAZE, 36)


static func _challah(k: Kit) -> void:                   # three strands over and under each other, shiny with egg
	var c := Color(0.72, 0.40, 0.14)
	for s in 3:
		var pts: Array = []
		var r: Array = []
		for i in 25:
			var f := i / 24.0
			var a := f * TAU * 2.0 + s * TAU / 3.0
			var fat := sin(PI * clampf(f * 0.94 + 0.03, 0.0, 1.0))
			pts.append(Vector3(lerpf(-0.135, 0.135, f), 0.043 + 0.024 * sin(a * 2.0) * fat + 0.012 * fat, 0.040 * sin(a) * (0.35 + 0.65 * fat)))
			r.append(0.010 + 0.024 * fat)
		k.tube(pts, r, c.lightened(0.05 * s), Kit.SOFT, 14)
	for i in 40:                                                # poppy seeds
		var x := -0.11 + 0.22 * fposmod(i * 0.618, 1.0)
		k.ball(Vector3(x, 0.092 + 0.004 * sin(i * 3.0) - absf(x) * 0.18, 0.030 * sin(i * 2.4)), Vector3(0.0022, 0.0018, 0.0022), Color(0.14, 0.15, 0.20), Kit.PAINT, 5)


static func _bagel(k: Kit) -> void:                     # three rings, one leaning on the others
	for q: Array in [[Vector3(-0.055, 0.014, 0.0), Vector3.ZERO], [Vector3(0.062, 0.014, 0.018), Vector3(0, 0.5, 0)], [Vector3(0.0, 0.072, -0.020), Vector3(1.05, 0.1, 0.1)]]:
		k.at_ = Transform3D(Basis.from_euler(q[1]), q[0])
		for s in 2:
			var pts: Array = []
			for i in 41:
				var a := TAU * i / 40.0
				var t := a * 6.0 + s * PI
				pts.append(Vector3(cos(a) * (0.055 + 0.0085 * cos(t)), 0.0085 * sin(t), sin(a) * (0.055 + 0.0085 * cos(t))))
			k.tube(pts, 0.0125, Color(0.80, 0.50, 0.20).darkened(0.06 * s), Kit.BAKED, 10)
		for i in 26:
			var a := i * 2.4
			k.ball(Vector3(cos(a) * 0.057, 0.0215, sin(a) * 0.057), Vector3(0.0032, 0.0018, 0.0022), Color(0.96, 0.90, 0.72), Kit.PAINT, 5)
	k.at_ = Transform3D()


static func _poppyroll(k: Kit) -> void:                 # three round rolls blue with poppy seed
	for q: Array in [[-0.062, 0.0, 0.02], [0.062, 0.0, 0.025], [0.0, 0.0, -0.058]]:
		var o := Vector3(q[0], q[1], q[2])
		k.turn(o, [[0.040, 0.0], [0.056, 0.012], [0.060, 0.030], [0.050, 0.050], [0.030, 0.062], [0.0001, 0.066]], Color(0.80, 0.52, 0.22), Kit.BAKED, 22)
		for i in 70:
			var f := (i + 0.5) / 70.0
			var a := i * 2.39996
			var r := 0.050 * sqrt(f)
			k.ball(o + Vector3(cos(a) * r, 0.0665 - r * r * 6.2, sin(a) * r), Vector3(0.0024, 0.0018, 0.0024), Color(0.16, 0.18, 0.26), Kit.PAINT, 5)


static func _applecake(k: Kit) -> void:                 # a square piece on a plate: crust, apples, crumble, sugar
	k.turn(Vector3.ZERO, [[0.07, 0.0], [0.108, 0.005], [0.135, 0.016], [0.138, 0.020], [0.132, 0.020], [0.104, 0.010], [0.0001, 0.009]], Color(0.96, 0.95, 0.92), Kit.GLAZE, 32)
	k.at_ = Transform3D(Basis(Vector3.UP, 0.35), Vector3(0, 0.010, 0))
	k.box(Vector3.ZERO, Vector3(0.135, 0.020, 0.125), Color(0.78, 0.52, 0.26), Kit.BAKED, 0.005)
	k.box(Vector3(0, 0.020, 0), Vector3(0.130, 0.040, 0.120), Color(0.88, 0.70, 0.34), Kit.SOFT, 0.006)
	for i in 14:
		var side := i % 2
		k.ball(Vector3(-0.055 + (i / 2) * 0.018, 0.034 + 0.012 * (i % 3), 0.060) if side == 0 else Vector3(0.065, 0.034 + 0.012 * (i % 3), -0.050 + (i / 2) * 0.017), Vector3(0.012, 0.007, 0.006) if side == 0 else Vector3(0.006, 0.007, 0.012), Color(0.95, 0.80, 0.44), Kit.SOFT, 9)
	k.box(Vector3(0, 0.060, 0), Vector3(0.135, 0.014, 0.125), Color(0.80, 0.54, 0.27), Kit.BAKED, 0.006)
	for i in 60:
		var h := absi(hash(i))
		var x := -0.060 + 0.12 * float(h % 97) / 96.0
		var z := -0.055 + 0.11 * float((h / 97) % 89) / 88.0
		k.ball(Vector3(x, 0.076, z), Vector3.ONE * (0.006 + 0.004 * float(h % 3)), Color(0.86, 0.64, 0.36).lightened(0.18 * float(i % 4 == 0)), Kit.BAKED, 7)
	k.at_ = Transform3D()


static func _basket(k: Kit) -> void:                    # a wicker one, flat, with a handle
	var w := Color(0.70, 0.50, 0.27)
	k.box(Vector3(0, 0, 0), Vector3(0.17, 0.012, 0.13), w.darkened(0.2), Kit.WOOD, 0.004)
	for y in 5:
		var pts: Array = []
		for i in 25:
			var a := TAU * i / 24.0
			pts.append(Vector3(cos(a) * (0.105 + y * 0.0055), 0.010 + y * 0.015, sin(a) * (0.082 + y * 0.0045)))
		k.tube(pts, 0.009 if y < 4 else 0.012, w.darkened(0.12 * float(y % 2)), Kit.WOOD, 7)
	k.limb([Vector3(-0.125, 0.07, 0), Vector3(-0.10, 0.17, 0), Vector3(0, 0.215, 0), Vector3(0.10, 0.17, 0), Vector3(0.125, 0.07, 0)], 0.009, w, Kit.WOOD, 8)


static func _cep(k: Kit) -> void: _basket(k)
static func _bay(k: Kit) -> void: _basket(k)
static func _chanterelle(k: Kit) -> void: _basket(k)


static func _bowl(k: Kit, col: Color, what: Color, r: float, kind: float, long := 1.0) -> void:
	k.turn(Vector3.ZERO, [[0.050, 0.0], [0.055, 0.006], [0.085, 0.034], [0.108, 0.072], [0.112, 0.080], [0.106, 0.080], [0.080, 0.040], [0.0001, 0.030]], col, Kit.GLAZE, 32)
	for i in 120:
		var f := (i + 0.5) / 120.0
		var a := i * 2.39996
		var d := 0.096 * sqrt(f)
		k.ball(Vector3(cos(a) * d, 0.074 + 0.036 * (1.0 - f) + 0.004 * float(absi(hash(i)) % 3), sin(a) * d), Vector3(r, r * long, r), what.lightened(0.07 * float(i % 4)), kind, 9)


static func _blueberries(k: Kit) -> void: _bowl(k, Color(0.94, 0.94, 0.92), Color(0.15, 0.17, 0.38), 0.0115, Kit.SOFT)
static func _hazelnuts(k: Kit) -> void: _bowl(k, Color(0.36, 0.52, 0.42), Color(0.68, 0.43, 0.20), 0.0135, Kit.WOOD, 1.15)


static func _strawberries(k: Kit) -> void:
	_bowl(k, Color(0.30, 0.46, 0.70), Color(0.84, 0.09, 0.08), 0.0125, Kit.SOFT, 1.2)
	for i in 14:                                                # some still have their little green caps
		var a := i * 2.4
		var d := 0.090 * sqrt((i + 0.5) / 14.0)
		k.ball(Vector3(cos(a) * d, 0.092 + 0.034 * (1.0 - d / 0.096), sin(a) * d), Vector3(0.009, 0.003, 0.009), Color(0.30, 0.52, 0.18), Kit.SOFT, 7)


static func _gingerbread(k: Kit) -> void:               # a heart, iced, with a ribbon: made of balls and a point, standing against a little prop
	var c := Color(0.46, 0.25, 0.11)
	var edge: Array = []
	for i in 41:
		var t := TAU * i / 40.0
		edge.append(Vector2(16.0 * pow(sin(t), 3.0), 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)) * 0.0066)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, -0.22), Vector3(0, 0.116, 0))
	for z: float in [-0.010, 0.010]:
		for i in 40:
			var a := Vector3(edge[i].x, edge[i].y, z)
			var b := Vector3(edge[i + 1].x, edge[i + 1].y, z)
			var n := Vector3(0, 0, signf(z))
			k.st.set_color(Color(c.r, c.g, c.b, Kit.BAKED))
			k._tri([Vector3(0, 0.01, z * 1.25), n, Vector2.ZERO], [a, n, Vector2(a.x, a.y)], [b, n, Vector2(b.x, b.y)])
	var rim: Array = edge.map(func(q: Vector2) -> Vector3: return Vector3(q.x, q.y, 0))
	k.tube(rim, 0.0115, c, Kit.BAKED, 9)
	k.tube(edge.map(func(q: Vector2) -> Vector3: return Vector3(q.x * 0.84, q.y * 0.84 + 0.002, 0.0125)), 0.0030, Color(0.98, 0.97, 0.95), Kit.SOFT, 6)
	for i in 6:
		var a := TAU * i / 6.0
		k.ball(Vector3(cos(a) * 0.020, 0.012 + sin(a) * 0.020, 0.0135), Vector3(0.010, 0.010, 0.003), Color(0.86, 0.14, 0.18), Kit.SOFT, 9)
	k.ball(Vector3(0, 0.012, 0.0150), Vector3(0.009, 0.009, 0.004), Color(0.98, 0.82, 0.24), Kit.SOFT, 9)
	for e: float in [-1.0, 1.0]:
		k.limb([Vector3(e * 0.034, -0.036, 0.0125), Vector3(e * 0.018, -0.046, 0.0125), Vector3(0, -0.060, 0.0125)], 0.0030, Color(0.28, 0.56, 0.26), Kit.SOFT, 6)
	k.at_ = Transform3D()
	k.box(Vector3(0, 0, -0.045), Vector3(0.07, 0.012, 0.11), Color(0.70, 0.50, 0.30), Kit.WOOD, 0.004)


static func _cherries(k: Kit) -> void:
	_jar(k, Color(0.50, 0.04, 0.08), Color(0.24, 0.52, 0.24))


static func _kompot(k: Kit) -> void:                    # a glass jug of it, cherries and apple at the bottom
	k.turn(Vector3.ZERO, [[0.0001, 0.004], [0.052, 0.004], [0.066, 0.020], [0.072, 0.070], [0.064, 0.130], [0.0001, 0.131]], Color(0.78, 0.16, 0.20), Kit.GLAZE, 32)
	k.turn(Vector3.ZERO, [[0.056, 0.0], [0.070, 0.016], [0.076, 0.070], [0.066, 0.138], [0.056, 0.165], [0.064, 0.195], [0.060, 0.195], [0.052, 0.165], [0.062, 0.136]], Color(0.86, 0.90, 0.92), Kit.GLAZE, 32)
	k.limb([Vector3(0.062, 0.170, 0), Vector3(0.112, 0.165, 0), Vector3(0.118, 0.105, 0), Vector3(0.074, 0.070, 0)], 0.0085, Color(0.86, 0.90, 0.92), Kit.GLAZE, 10)
	for i in 8:
		var a := i * 2.4
		k.ball(Vector3(cos(a) * 0.035, 0.130, sin(a) * 0.035), Vector3.ONE * 0.012, Color(0.46, 0.04, 0.09) if i % 3 else Color(0.94, 0.80, 0.42), Kit.SOFT, 10)


static func _wafers(k: Kit) -> void:                    # a little stack, and one leaning on it
	for i in 5:
		k.at_ = Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.0)), Vector3(0, i * 0.030, 0))
		for j in 4:
			k.box(Vector3(0, j * 0.0072, 0), Vector3(0.150, 0.0034, 0.056), Color(0.92, 0.74, 0.44), Kit.BAKED, 0.001)
			if j < 3:
				k.box(Vector3(0, j * 0.0072 + 0.0034, 0), Vector3(0.146, 0.0038, 0.053), Color(0.38, 0.21, 0.12), Kit.SOFT, 0.001)
	k.at_ = Transform3D(Basis(Vector3.BACK, 1.05), Vector3(0.098, 0.006, 0.0))
	for j in 4:
		k.box(Vector3(0.07, j * 0.0072, 0), Vector3(0.150, 0.0034, 0.056), Color(0.92, 0.74, 0.44), Kit.BAKED, 0.001)
		if j < 3:
			k.box(Vector3(0.07, j * 0.0072 + 0.0034, 0), Vector3(0.146, 0.0038, 0.053), Color(0.38, 0.21, 0.12), Kit.SOFT, 0.001)
	k.at_ = Transform3D()


static func _paczki(k: Kit) -> void:                    # on a plate, iced, with a bit of candied peel
	k.turn(Vector3.ZERO, [[0.0001, 0.004], [0.070, 0.004], [0.125, 0.016], [0.128, 0.020], [0.070, 0.010], [0.0001, 0.010]], Color(0.94, 0.94, 0.92), Kit.GLAZE, 36)
	for q: Array in [[-0.056, 0.012, 0.03], [0.056, 0.012, 0.026], [0.002, 0.012, -0.054], [0.0, 0.062, 0.006]]:
		var o := Vector3(q[0], q[1], q[2])
		k.turn(o, [[0.0001, 0.0], [0.034, 0.003], [0.049, 0.016], [0.0505, 0.024, Color(0.95, 0.80, 0.50)], [0.0505, 0.031, Color(0.95, 0.80, 0.50)], [0.048, 0.040], [0.032, 0.055], [0.0001, 0.060]], Color(0.62, 0.32, 0.12), Kit.BAKED, 26)
		k.turn(o + Vector3(0, 0.0015, 0), [[0.044, 0.044], [0.032, 0.0555], [0.0001, 0.0605]], Color(0.97, 0.94, 0.88), Kit.GLAZE, 24, Vector2.ONE, 0.10)
		for i in 4:
			k.box(o + Vector3(cos(i * 2.4) * 0.014, 0.058, sin(i * 2.4) * 0.014), Vector3(0.007, 0.004, 0.003), Color(0.95, 0.56, 0.12), Kit.SOFT, 0.001)


static func _plums(k: Kit) -> void:
	_jar(k, Color(0.20, 0.05, 0.12), Color(0.44, 0.22, 0.56))


static func _cheesecake(k: Kit) -> void:                # a slice, golden on top, with a lattice
	k.turn(Vector3.ZERO, [[0.0001, 0.004], [0.070, 0.004], [0.125, 0.016], [0.128, 0.020], [0.070, 0.010], [0.0001, 0.010]], Color(0.94, 0.94, 0.92), Kit.GLAZE, 36)
	k.box(Vector3(0, 0.012, 0), Vector3(0.150, 0.012, 0.085), Color(0.70, 0.46, 0.22), Kit.BAKED, 0.003)
	k.box(Vector3(0, 0.024, 0), Vector3(0.148, 0.050, 0.083), Color(0.97, 0.90, 0.68), Kit.SOFT, 0.004)
	k.box(Vector3(0, 0.073, 0), Vector3(0.150, 0.007, 0.085), Color(0.80, 0.54, 0.22), Kit.BAKED, 0.003)
	for i in 4:
		k.tube([Vector3(-0.070 + i * 0.046, 0.082, -0.040), Vector3(-0.045 + i * 0.030, 0.082, 0.040)], 0.0045, Color(0.86, 0.62, 0.30), Kit.BAKED, 7)
		k.tube([Vector3(0.070 - i * 0.046, 0.083, -0.040), Vector3(0.045 - i * 0.030, 0.083, 0.040)], 0.0045, Color(0.86, 0.62, 0.30), Kit.BAKED, 7)


static func _cucumbers(k: Kit) -> void:                 # a jar of them, with dill
	k.turn(Vector3.ZERO, [[0.0001, 0.004], [0.058, 0.004], [0.066, 0.014], [0.066, 0.150], [0.050, 0.168], [0.0001, 0.168]], Color(0.66, 0.70, 0.34), Kit.GLAZE, 32)
	k.turn(Vector3(0, 0.166, 0), [[0.054, 0.0], [0.056, 0.004], [0.056, 0.020], [0.050, 0.024], [0.0001, 0.024]], Color(0.20, 0.50, 0.26), Kit.METAL, 30)
	for i in 7:
		var a := TAU * i / 7.0
		k.limb([Vector3(cos(a) * 0.052, 0.022 + 0.004 * (i % 3), sin(a) * 0.052), Vector3(cos(a) * 0.056, 0.080, sin(a) * 0.056), Vector3(cos(a + 0.1) * 0.052, 0.138, sin(a + 0.1) * 0.052)], [0.010, 0.0155, 0.009], Color(0.32, 0.42, 0.14).lightened(0.05 * (i % 3)), Kit.GLAZE, 10)
	for i in 5:
		k.limb([Vector3(cos(i * 1.3) * 0.066, 0.100, sin(i * 1.3) * 0.066), Vector3(cos(i * 1.3 + 0.2) * 0.067, 0.150, sin(i * 1.3 + 0.2) * 0.067)], 0.0022, Color(0.24, 0.42, 0.12), Kit.SOFT, 5)


static func _zurek(k: Kit) -> void:                     # in a bowl, half an egg and slices of white sausage
	k.turn(Vector3.ZERO, [[0.050, 0.0], [0.055, 0.006], [0.092, 0.040], [0.112, 0.074], [0.118, 0.082], [0.110, 0.082], [0.086, 0.046], [0.0001, 0.034]], Color(0.62, 0.36, 0.20), Kit.GLAZE, 36)
	k.turn(Vector3(0, 0.064, 0), [[0.0985, 0.0], [0.0001, 0.001]], Color(0.90, 0.84, 0.68), Kit.SOFT, 36)
	for q: Array in [[-0.030, 0.020], [0.038, -0.022]]:
		k.ball(Vector3(q[0], 0.064, q[1]), Vector3(0.024, 0.013, 0.031), Color(0.98, 0.98, 0.96), Kit.SOFT, 16)
		k.ball(Vector3(q[0], 0.0735, q[1]), Vector3(0.012, 0.006, 0.013), Color(0.98, 0.72, 0.16), Kit.SOFT, 12)
	for q: Array in [[0.030, 0.034], [-0.040, -0.030], [0.004, -0.052], [-0.006, 0.058]]:
		k.turn(Vector3(q[0], 0.060, q[1]), [[0.017, 0.0], [0.018, 0.008], [0.0001, 0.010]], Color(0.86, 0.74, 0.66), Kit.SOFT, 16)
	for i in 14:
		k.ball(Vector3(cos(i * 2.4) * 0.018 * sqrt(i), 0.067, sin(i * 2.4) * 0.018 * sqrt(i)), Vector3(0.004, 0.0015, 0.003), Color(0.26, 0.44, 0.14), Kit.SOFT, 6)


static func _crispbread(k: Kit) -> void:                # a stack of thin slices full of little holes
	for i in 7:
		k.at_ = Transform3D(Basis(Vector3.UP, 0.10 * sin(i * 2.2)), Vector3(0.003 * sin(i * 3.0), i * 0.0105, 0))
		k.box(Vector3.ZERO, Vector3(0.150, 0.0085, 0.085), Color(0.80, 0.62, 0.38).darkened(0.04 * (i % 2)), Kit.BAKED, 0.002)
	k.at_ = Transform3D(Basis(Vector3.UP, 0.10 * sin(13.2)), Vector3(0, 0.0720, 0))
	for x in 7:
		for z in 4:
			k.ball(Vector3(-0.060 + x * 0.020, 0.0, -0.030 + z * 0.020), Vector3(0.0050, 0.0012, 0.0050), Color(0.58, 0.42, 0.24), Kit.BAKED, 7)
	k.at_ = Transform3D()


static func _plate(k: Kit, r := 1.0) -> void:
	k.turn(Vector3.ZERO, [[0.0001, 0.004], [0.070 * r, 0.004], [0.125 * r, 0.016], [0.128 * r, 0.020], [0.070 * r, 0.010], [0.0001, 0.010]], Color(0.94, 0.94, 0.92), Kit.GLAZE, 36)


static func _pancakes(k: Kit) -> void:                  # a stack, crisp at the edges, with cream on top
	_plate(k)
	for i in 5:
		k.turn(Vector3(0.010 * sin(i * 2.1), 0.012 + i * 0.0095, 0.010 * cos(i * 1.7)), [[0.0001, 0.0], [0.066, 0.001], [0.074, 0.005, Color(0.50, 0.28, 0.10)], [0.066, 0.009], [0.0001, 0.0095]], Color(0.80, 0.56, 0.24), Kit.BAKED, 30, Vector2(1.0, 0.92), 0.10)
	k.ball(Vector3(0.006, 0.064, 0.0), Vector3(0.030, 0.012, 0.028), Color(0.98, 0.98, 0.96), Kit.SOFT, 18, 0.06)
	for i in 6:
		k.ball(Vector3(cos(i * 2.4) * 0.016, 0.076, sin(i * 2.4) * 0.016), Vector3(0.004, 0.0015, 0.003), Color(0.30, 0.52, 0.18), Kit.SOFT, 6)


static func _rolada(k: Kit) -> void:                    # two roulades in gravy, one cut so that you see what's inside
	_plate(k)
	k.turn(Vector3(0, 0.011, 0), [[0.092, 0.0], [0.090, 0.004], [0.0001, 0.005]], Color(0.32, 0.17, 0.08), Kit.GLAZE, 34, Vector2.ONE, 0.06)
	k.limb([Vector3(-0.060, 0.036, -0.028), Vector3(0, 0.038, -0.034), Vector3(0.060, 0.036, -0.028)], [0.022, 0.027, 0.022], Color(0.36, 0.20, 0.12), Kit.BAKED, 18)
	k.tube([Vector3(-0.050, 0.036, 0.034), Vector3(0.026, 0.036, 0.034)], 0.026, Color(0.36, 0.20, 0.12), Kit.BAKED, 20)
	k.at_ = Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(0.0265, 0.036, 0.034))
	k.turn(Vector3.ZERO, [[0.024, 0.0], [0.019, 0.001, Color(0.62, 0.38, 0.28)], [0.013, 0.0015, Color(0.90, 0.80, 0.70)], [0.008, 0.002, Color(0.40, 0.50, 0.20)], [0.0001, 0.0022, Color(0.46, 0.56, 0.24)]], Color(0.36, 0.20, 0.12), Kit.SOFT, 20)
	k.at_ = Transform3D()


static func _kluski(k: Kit) -> void:                    # with their hollows, and gravy in them
	_plate(k)
	for i in 8:
		var a := TAU * i / 7.0
		var o := Vector3(cos(a) * 0.056, 0.012, sin(a) * 0.056) if i < 7 else Vector3(0, 0.013, 0)
		if i == 7:
			o.y = 0.020
		k.turn(o, [[0.0001, 0.0], [0.019, 0.002], [0.0255, 0.012], [0.023, 0.022], [0.014, 0.025], [0.008, 0.019], [0.0001, 0.017]], Color(0.95, 0.91, 0.76), Kit.SOFT, 20)
		k.turn(o + Vector3(0, 0.0185, 0), [[0.0115, 0.0], [0.0001, 0.001]], Color(0.38, 0.20, 0.10), Kit.GLAZE, 14)


static func _modra(k: Kit) -> void:                     # shredded, in a bowl
	k.turn(Vector3.ZERO, [[0.050, 0.0], [0.055, 0.006], [0.085, 0.034], [0.108, 0.072], [0.112, 0.080], [0.106, 0.080], [0.080, 0.040], [0.0001, 0.030]], Color(0.92, 0.91, 0.86), Kit.GLAZE, 32)
	for i in 90:
		var a := i * 2.39996
		var d := 0.090 * sqrt((i + 0.5) / 90.0)
		var o := Vector3(cos(a) * d, 0.070 + 0.026 * (1.0 - d / 0.09), sin(a) * d)
		var g := i * 1.7
		k.limb([o, o + Vector3(cos(g) * 0.014, 0.005, sin(g) * 0.014), o + Vector3(cos(g + 0.7) * 0.026, 0.001, sin(g + 0.7) * 0.026)], [0.0026, 0.0032, 0.0018], Color(0.44, 0.14, 0.38).lightened(0.10 * float(i % 4)), Kit.GLAZE, 5, 2)


static func _bigos(k: Kit) -> void:                     # in an iron pot
	k.turn(Vector3.ZERO, [[0.070, 0.0], [0.092, 0.010], [0.100, 0.050], [0.100, 0.092], [0.106, 0.096], [0.094, 0.096], [0.090, 0.050], [0.0001, 0.040]], Color(0.20, 0.34, 0.52), Kit.GLAZE, 34)
	for e: float in [-1.0, 1.0]:
		k.limb([Vector3(e * 0.098, 0.072, -0.022), Vector3(e * 0.124, 0.078, 0.0), Vector3(e * 0.098, 0.072, 0.022)], 0.007, Color(0.20, 0.34, 0.52), Kit.GLAZE, 9)
	k.turn(Vector3(0, 0.080, 0), [[0.092, 0.0], [0.0001, 0.006]], Color(0.52, 0.34, 0.16), Kit.SOFT, 32)
	for i in 60:
		var a := i * 2.39996
		var d := 0.084 * sqrt((i + 0.5) / 60.0)
		var o := Vector3(cos(a) * d, 0.086, sin(a) * d)
		if i % 6 == 0:
			k.turn(o, [[0.013, 0.0], [0.013, 0.007], [0.0001, 0.009]], Color(0.60, 0.26, 0.16), Kit.SOFT, 14)
		elif i % 7 == 0:
			k.ball(o, Vector3(0.012, 0.007, 0.010), Color(0.26, 0.15, 0.08), Kit.SOFT, 10)
		else:
			k.limb([o, o + Vector3(cos(i * 1.9) * 0.016, 0.004, sin(i * 1.9) * 0.016), o + Vector3(cos(i * 1.9 + 0.6) * 0.028, 0.0, sin(i * 1.9 + 0.6) * 0.028)], [0.003, 0.0035, 0.002], Color(0.72, 0.54, 0.26).darkened(0.08 * float(i % 3)), Kit.SOFT, 5, 2)


static func _kolocz(k: Kit) -> void:                    # squares of it, crumbs on top, powdered with sugar
	_plate(k, 1.1)
	for q: Array in [[-0.045, 0.012, 0.012, 0.15], [0.046, 0.012, 0.0, -0.2], [0.002, 0.058, 0.006, 0.5]]:
		k.at_ = Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], q[1], q[2]))
		k.box(Vector3.ZERO, Vector3(0.080, 0.012, 0.074), Color(0.86, 0.64, 0.34), Kit.BAKED, 0.003)
		k.box(Vector3(0, 0.012, 0), Vector3(0.078, 0.014, 0.072), Color(0.97, 0.91, 0.72), Kit.SOFT, 0.003)
		k.box(Vector3(0, 0.026, 0), Vector3(0.080, 0.009, 0.074), Color(0.84, 0.60, 0.30), Kit.BAKED, 0.003)
		for i in 26:
			k.ball(Vector3(-0.036 + 0.072 * fposmod(i * 0.618, 1.0), 0.037, -0.033 + 0.066 * fposmod(i * 0.377, 1.0)), Vector3.ONE * (0.0050 + 0.0018 * float(i % 3)), Color(0.93, 0.80, 0.52) if i % 3 else Color(0.98, 0.97, 0.94), Kit.BAKED, 8)
	k.at_ = Transform3D()
