extends "res://scripts/builder.gd"
## The science centre (/root/Town/Sowa; asked): Racibórz has a real one, a SOWA, with exhibits made by the Copernicus Science Centre, in Primary School No. 18. That's half a kilometre past the edge of the map, so here it stands on an empty field
## on this side of it, and both the house and what's in it are made up. Five exhibits, three levels each (puzzle.gd): mirrors, a circuit, scales, owls to remember, a wall of lights. Pani Iga keeps count: 4, 9 and 15 levels make her stars.

const Kit := preload("res://scripts/kit.gd")
const Lido := preload("res://scripts/lido.gd")
const Words := preload("res://scripts/data/words.gd")
const C := Vector2(-1024.0, 868.0)
const HALF := Vector2(13.0, 10.0)
const F := 11.35                            # the floor
const HIGH := 5.2
const STOP := ["Centrum Nauki SOWA", -1043.0, 884.0, -PI * 0.5]
const EX := {"mirrors": [Vector2(-1015.5, 861.5), "mirror", "The light table", "Stół ze światłem"], "circuit": [Vector2(-1015.5, 875.0), "pipes", "The circuit", "Obwód elektryczny"], "balance": [Vector2(-1025.0, 861.0), "balance", "The great scales", "Wielka waga"],
	"memory": [Vector2(-1025.0, 875.4), "memory", "The hooting owls", "Hukające sowy"], "react": [Vector2(-1012.0, 868.2), "react", "The wall of lights", "Ściana świateł"]}
var _swing: Node3D
var _planets: Array = []
var _lamps: Array = []
var _bulbs: Array = []
var _t := 0.0


static func prepare(t: Node3D) -> void:
	var poly := Rect2(C - HALF - Vector2(4.5, 1.5), HALF * 2.0 + Vector2(6.0, 3.0))
	for j in range(int((C.y - 30.0 + t.half) / t.cell), int((C.y + 30.0 + t.half) / t.cell)):
		for i in range(int((C.x - 32.0 + t.half) / t.cell), int((C.x + 32.0 + t.half) / t.cell)):
			var p := Vector2(i * t.cell - t.half, j * t.cell - t.half)
			var d := p.distance_to(p.clamp(poly.position, poly.end))
			if d < 9.0:
				var k: int = j * t.n + i
				t.hgt[k] = lerpf(F - 0.06, t.hgt[k], smoothstep(0.0, 9.0, d))
	var im: Image = t._pics[0]
	var s: float = im.get_width() / (float(t.half) * 2.0)
	for q: Rect2 in [Rect2(-1049.0, 865.6, 12.5, 4.8), Rect2(-1049.0, 869.0, 3.5, 18.0), Rect2(C - HALF - Vector2.ONE * 0.6, HALF * 2.0 + Vector2.ONE * 1.2)]:              # paving to the road and the stop; and no grass indoors
		for y in range(int((q.position.y + t.half) * s), int((q.end.y + t.half) * s) + 1):
			for x in range(int((q.position.x + t.half) * s), int((q.end.x + t.half) * s) + 1):
				im.set_pixel(x, y, Color(0, 1, 0, im.get_pixel(x, y).a))


func holds(p: Vector3) -> bool:
	return absf(p.x - C.x) < HALF.x - 0.1 and absf(p.z - C.y) < HALF.y - 0.1 and p.y > F - 1.0 and p.y < F + HIGH


func doorway(y: float) -> Array:
	return [Vector3(C.x - HALF.x - 3.0, y, C.y), Vector3(C.x - HALF.x + 2.0, y, C.y)]


func floor_in(x: float, z: float) -> float:
	return F if absf(x - C.x) < HALF.x + 0.2 and absf(z - C.y) < HALF.y + 0.2 else -999.0


func _wall(k: Kit, boxes: Array, at_: Vector3, size: Vector3, col: Color) -> void:
	k.box(at_, size, col, Kit.PAINT, 0.01)
	boxes.append([at_ + Vector3.UP * size.y * 0.5, size])


func build() -> void:
	var k := Kit.new()
	var boxes: Array = []
	var o := Vector3(C.x, F, C.y)
	var white := Color(0.90, 0.91, 0.92)
	var navy := Color(0.10, 0.16, 0.34)
	k.box(o - Vector3.UP * 0.35, Vector3(HALF.x * 2.0, 0.35, HALF.y * 2.0), Color(0.34, 0.37, 0.44), Kit.PAINT, 0.01)
	boxes.append([o - Vector3.UP * 0.2, Vector3(HALF.x * 2.0 + 0.4, 0.4, HALF.y * 2.0 + 0.4)])
	for i in 13:                                                    # light and dark floor, big squares
		for j in 10:
			if (i + j) % 2 == 0:
				k.box(o + Vector3(-12.0 + i * 2.0, 0.0, -9.0 + j * 2.0), Vector3(1.99, 0.008, 1.99), Color(0.44, 0.48, 0.56), Kit.GLAZE, 0.002)
	_wall(k, boxes, o + Vector3(0, 0, -HALF.y), Vector3(HALF.x * 2.0, HIGH, 0.3), white)
	_wall(k, boxes, o + Vector3(0, 0, HALF.y), Vector3(HALF.x * 2.0, HIGH, 0.3), white)
	_wall(k, boxes, o + Vector3(HALF.x, 0, 0), Vector3(0.3, HIGH, HALF.y * 2.0), white)
	for q: Array in [[-HALF.y, -5.5], [-1.7, 1.7], [5.5, HALF.y]]:         # the front: glass to both sides of the door
		if q[0] == -1.7:
			_wall(k, boxes, o + Vector3(-HALF.x, 2.9, 0), Vector3(0.3, HIGH - 2.9, 3.4), white)
		else:
			_wall(k, boxes, o + Vector3(-HALF.x, 0, (q[0] + q[1]) * 0.5), Vector3(0.3, HIGH, q[1] - q[0]), navy)
	for z: float in [-3.6, 3.6]:
		_wall(k, boxes, o + Vector3(-HALF.x, 4.3, z), Vector3(0.3, HIGH - 4.3, 3.8), white)
		boxes.append([o + Vector3(-HALF.x, 2.1, z), Vector3(0.2, 4.3, 3.8)])
		for e: float in [-1.9, 0.0, 1.9]:
			k.box(o + Vector3(-HALF.x, 0, z + e), Vector3(0.12, 4.3, 0.10), Color(0.30, 0.33, 0.38), Kit.METAL, 0.01)
	k.box(o + Vector3(0, HIGH, 0), Vector3(HALF.x * 2.0 + 1.2, 0.35, HALF.y * 2.0 + 1.2), Color(0.26, 0.29, 0.34), Kit.PAINT, 0.03)
	k.box(o + Vector3(0, HIGH - 0.06, 0), Vector3(HALF.x * 2.0 - 0.3, 0.05, HALF.y * 2.0 - 0.3), Color(0.10, 0.13, 0.27), Kit.PAINT, 0.01)          # a night sky for a ceiling
	for i in 150:
		k.ball(o + Vector3(-12.5 + 25.0 * fposmod(i * 0.618, 1.0), HIGH - 0.07, -9.5 + 19.0 * fposmod(i * 0.377, 1.0)), Vector3.ONE * (0.015 + 0.02 * fposmod(i * 0.23, 1.0)), Color(1.0, 0.97, 0.85), Kit.GLOW, 5)
	for i in 13:                                                      # a wave of colours along the walls
		for s: float in [-1.0, 1.0]:
			var c := Color.from_hsv(fposmod(0.52 + i * 0.028, 1.0), 0.62, 0.80)
			var h := 0.9 + 0.5 * sin(i * 0.9 + s)
			k.box(o + Vector3(-12.0 + i * 2.0, 0.0, s * (HALF.y - 0.16)), Vector3(2.0, h, 0.03), c, Kit.PAINT, 0.004)
			k.box(o + Vector3(-12.0 + i * 2.0, h + 0.10, s * (HALF.y - 0.16)), Vector3(2.0, 0.10, 0.03), c.lightened(0.35), Kit.PAINT, 0.004)
	for i in 10:
		var c := Color.from_hsv(fposmod(0.88 + i * 0.03, 1.0), 0.60, 0.84)
		k.box(o + Vector3(HALF.x - 0.16, 0.0, -9.0 + i * 2.0), Vector3(0.03, 0.9 + 0.5 * sin(i * 0.9), 2.0), c, Kit.PAINT, 0.004)
	boxes.append([o + Vector3(0, HIGH + 0.2, 0), Vector3(HALF.x * 2.0 + 1.2, 0.4, HALF.y * 2.0 + 1.2)])
	k.box(o + Vector3(-HALF.x - 1.4, 3.1, 0), Vector3(2.8, 0.14, 5.0), navy, Kit.PAINT, 0.02)                    # a roof over the door
	for z: float in [-2.2, 2.2]:
		k.tube([o + Vector3(-HALF.x - 2.5, -0.1, z), o + Vector3(-HALF.x - 2.5, 3.1, z)], 0.06, Color(0.75, 0.77, 0.80), Kit.METAL, 10)
	_owl(k, o + Vector3(-HALF.x - 0.35, 3.4, -7.6), 1.0, Color(0.98, 0.76, 0.20), -PI * 0.5)                       # the owl on the front
	k.put(self)
	var g := MeshInstance3D.new()
	var gb := BoxMesh.new()
	gb.size = Vector3(0.05, 4.3, 10.8)
	gb.material = Lido._shine(Color(0.62, 0.76, 0.86, 0.22), 0.05)
	(gb.material as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for z: float in [-3.6, 3.6]:
		var p := MeshInstance3D.new()
		var b := gb.duplicate() as BoxMesh
		b.size.z = 3.7
		p.mesh = b
		p.position = o + Vector3(-HALF.x, 2.15, z)
		add_child(p)
	g.free()
	_label("CENTRUM NAUKI  SOWA", o + Vector3(-HALF.x - 0.18, 4.72, 0.6), -PI * 0.5, 0.0088, Color(0.10, 0.20, 0.44))
	for q: Array in [["CZY WIESZ, ŻE...", -6.6, 3.55, 0.0062], ["...na Księżycu ważysz sześć razy mniej?", -6.6, 3.05, 0.0036], ["PYTAJ. SPRAWDZAJ. PRÓBUJ JESZCZE RAZ.", 5.0, 3.35, 0.0050]]:
		_label(q[0], o + Vector3(q[1], q[2], -HALF.y + 0.17), 0.0, q[3], Color(0.14, 0.22, 0.46))
	for q: Array in [["Wahadło pokazuje,", -4.0, 3.5, 0.0044], ["że Ziemia się obraca.", -4.0, 3.05, 0.0044]]:
		_label(q[0], o + Vector3(q[1], q[2], HALF.y - 0.17), PI, q[3], Color(0.14, 0.22, 0.46))
	_exhibits(o, boxes)
	var body := StaticBody3D.new()
	for q: Array in boxes:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		body.add_child(c)
	add_child(body)
	for q: Vector3 in [Vector3(-7, 4.7, -4.5), Vector3(-7, 4.7, 4.5), Vector3(2, 4.7, -5), Vector3(2, 4.7, 5), Vector3(9, 4.7, 0)]:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.95, 0.88)
		l.light_energy = 1.5
		l.omni_range = 10.0
		l.omni_attenuation = 0.8
		l.position = o + q
		add_child(l)
		_lamps.append(l)
	for i in 14:                                                    # (nobody's led through it from outside: in and out by the door, ways.gd)
		for j in 11:
			blocks.append([C.x - HALF.x + i * 2.0, C.y - HALF.y + j * 2.0, 0.5])


func _label(s: String, at_: Vector3, turn: float, px: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = s
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 72
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = at_
	l.rotation.y = turn
	add_child(l)


func _owl(k: Kit, at_: Vector3, s: float, col: Color, turn: float) -> void:
	k.at_ = Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * s), at_)
	k.ball(Vector3(0, 0.42, 0), Vector3(0.36, 0.44, 0.28), col, Kit.GLAZE, 24)
	k.ball(Vector3(0, 0.92, 0), Vector3(0.31, 0.27, 0.25), col, Kit.GLAZE, 24)
	for e: float in [-1.0, 1.0]:
		k.turn(Vector3(e * 0.20, 1.08, 0), [[0.09, 0.0], [0.05, 0.12], [0.0001, 0.22]], col.darkened(0.15), Kit.GLAZE, 12)
		k.ball(Vector3(e * 0.125, 0.95, -0.205), Vector3(0.120, 0.120, 0.05), Color(0.97, 0.97, 0.95), Kit.GLAZE, 18)
		k.ball(Vector3(e * 0.120, 0.95, -0.250), Vector3(0.060, 0.060, 0.02), Color(0.06, 0.06, 0.09), Kit.GLAZE, 14)
		k.ball(Vector3(e * 0.34, 0.45, 0.02), Vector3(0.08, 0.30, 0.18), col.darkened(0.25), Kit.GLAZE, 14)
		for i in 3:
			k.ball(Vector3(e * 0.13 + (i - 1) * 0.05, 0.03, -0.16), Vector3(0.022, 0.03, 0.05), Color(0.95, 0.55, 0.12), Kit.GLAZE, 8)
	k.ball(Vector3(0, 0.86, -0.26), Vector3(0.04, 0.07, 0.05), Color(0.95, 0.55, 0.12), Kit.GLAZE, 10)
	k.at_ = Transform3D()


func _exhibits(o: Vector3, boxes: Array) -> void:
	var k := Kit.new()
	var steel := Color(0.74, 0.76, 0.79)
	var at_ := func(id: String) -> Vector3: return Vector3(EX[id][0].x, F, EX[id][0].y)
	for id: String in EX:                                             # its name on a stand
		var p: Vector3 = at_.call(id)
		var d := (Vector3(o.x - 3.0, F, o.z) - p).normalized()
		var s := p + d * 1.9 + d.cross(Vector3.UP) * 1.35
		k.tube([s, s + Vector3.UP * 1.0], 0.03, steel, Kit.METAL, 10)
		k.at_ = Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)) * Basis(Vector3.RIGHT, -0.6), s + Vector3.UP * 1.05)
		k.box(Vector3.ZERO, Vector3(0.72, 0.42, 0.03), Color(0.10, 0.20, 0.44), Kit.PAINT, 0.01)
		k.at_ = Transform3D()
		_label(EX[id][3], s + Vector3.UP * 1.24 + Vector3(d.x, 0, d.z) * -0.05, atan2(d.x, d.z), 0.0011, Color(1, 1, 1))
		blocks.append([p.x, p.z, 1.2])
	var m: Vector3 = at_.call("mirrors")                               # a black table with mirrors, two beams on it
	k.box(m + Vector3(0, 0.0, 0), Vector3(2.6, 0.80, 1.5), Color(0.24, 0.26, 0.31), Kit.PAINT, 0.03)
	k.box(m + Vector3(0, 0.80, 0), Vector3(2.8, 0.06, 1.7), Color(0.06, 0.07, 0.09), Kit.GLAZE, 0.02)
	boxes.append([m + Vector3.UP * 0.45, Vector3(2.8, 0.9, 1.7)])
	var zig := [Vector3(-1.25, 0.95, -0.5), Vector3(-0.4, 0.95, -0.5), Vector3(-0.4, 0.95, 0.5), Vector3(0.6, 0.95, 0.5), Vector3(0.6, 0.95, -0.3), Vector3(1.2, 0.95, -0.3)]
	k.tube(zig.map(func(q: Vector3) -> Vector3: return m + q), 0.012, Color(1.0, 0.16, 0.12), Kit.GLOW, 6)
	for i in range(1, 5):
		k.at_ = Transform3D(Basis(Vector3.UP, PI * 0.25 if i in [1, 2] else -PI * 0.25), m + zig[i] - Vector3.UP * 0.09)
		k.box(Vector3(0, 0, 0), Vector3(0.26, 0.20, 0.02), Color(0.90, 0.94, 0.98), Kit.METAL, 0.004)
	k.at_ = Transform3D()
	k.ball(m + zig[5], Vector3.ONE * 0.08, Color(1.0, 0.30, 0.25), Kit.GLOW, 16)
	var c: Vector3 = at_.call("circuit")                                # a board with wires and bulbs
	k.box(c + Vector3(0, 0, 0), Vector3(2.8, 0.75, 0.7), Color(0.24, 0.26, 0.31), Kit.PAINT, 0.03)
	k.box(c + Vector3(0, 0.75, 0.15), Vector3(2.8, 1.65, 0.10), Color(0.14, 0.20, 0.34), Kit.PAINT, 0.02)
	boxes.append([c + Vector3.UP * 1.2, Vector3(2.8, 2.4, 0.8)])
	for i in 3:
		var y := 1.15 + i * 0.42
		k.tube([c + Vector3(-1.2, 1.55, 0.08), c + Vector3(-0.7, 1.55, 0.08), c + Vector3(-0.5, y, 0.08), c + Vector3(1.0, y, 0.08)], 0.016, Color(0.90, 0.56, 0.24), Kit.METAL, 7)
		k.ball(c + Vector3(1.12, y, 0.02), Vector3.ONE * 0.10, Color(1.0, 0.88, 0.48), Kit.GLOW, 16)
	k.box(c + Vector3(-1.22, 1.42, 0.05), Vector3(0.22, 0.26, 0.14), Color(0.20, 0.62, 0.34), Kit.GLAZE, 0.02)
	var b: Vector3 = at_.call("balance")                                # the great scales
	k.turn(b, [[0.62, 0.0], [0.60, 0.08], [0.16, 0.20], [0.09, 0.5], [0.07, 2.2], [0.10, 2.3], [0.0001, 2.36]], Color(0.78, 0.60, 0.28), Kit.METAL, 26)
	k.tube([b + Vector3(-1.25, 2.34, 0), b + Vector3(0, 2.24, 0), b + Vector3(1.25, 2.14, 0)], 0.045, Color(0.86, 0.68, 0.32), Kit.METAL, 10)
	boxes.append([b + Vector3.UP * 1.0, Vector3(1.2, 2.0, 1.2)])
	for q: Array in [[-1.25, 2.34], [1.25, 2.14]]:
		for i in 3:
			var a := TAU * i / 3.0
			k.tube([b + Vector3(q[0], q[1], 0), b + Vector3(q[0] + cos(a) * 0.40, q[1] - 1.05, sin(a) * 0.40)], 0.006, steel, Kit.METAL, 5)
		k.turn(b + Vector3(q[0], q[1] - 1.10, 0), [[0.0001, 0.0], [0.34, 0.02], [0.44, 0.07], [0.42, 0.07], [0.0001, 0.03]], Color(0.86, 0.68, 0.32), Kit.METAL, 26)
	for i in 3:
		k.turn(b + Vector3(1.10 + i * 0.16, 1.08, 0.05 * i), [[0.06 + i * 0.012, 0.0], [0.06 + i * 0.012, 0.11 + i * 0.03], [0.02, 0.13 + i * 0.03], [0.025, 0.17 + i * 0.03], [0.0001, 0.18 + i * 0.03]], Color(0.40, 0.43, 0.48), Kit.METAL, 16)
	var w: Vector3 = at_.call("memory")                                  # six owls on steps
	for i in 6:
		var p := w + Vector3((i % 3 - 1) * 0.95, 0.35 + 0.55 * (i / 3), 0.0 + 0.7 * (i / 3))
		k.box(Vector3(p.x, F, p.z), Vector3(0.90, p.y - F, 0.66), Color(0.24, 0.26, 0.31), Kit.PAINT, 0.02)
		_owl(k, p, 0.62, preload("res://scripts/memory_game.gd").COLS[i], 0.0)
	boxes.append([w + Vector3(0, 0.7, 0.35), Vector3(3.0, 1.5, 1.5)])
	var r: Vector3 = at_.call("react")                                   # the wall of lights
	k.box(r + Vector3(0.55, 0.4, 0), Vector3(0.16, 2.5, 3.6), Color(0.16, 0.18, 0.24), Kit.PAINT, 0.03)
	boxes.append([r + Vector3(0.55, 1.6, 0), Vector3(0.3, 2.9, 3.6)])
	k.put(self)
	for i in 12:
		var q := Kit.new()
		var lit := i in [2, 7, 9]
		q.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
		q.turn(Vector3.ZERO, [[0.24, 0.0], [0.24, 0.04], [0.20, 0.05], [0.0001, 0.07]], Color(0.25, 0.92, 0.45) if lit else Color(0.30, 0.34, 0.42), Kit.GLOW if lit else Kit.GLAZE, 24)
		q.at_ = Transform3D()
		var n := Node3D.new()
		q.put(n)
		add_child(n)
		n.position = r + Vector3(0.47, 0.95 + 0.72 * (i / 4), (i % 4 - 1.5) * 0.82)
		_bulbs.append(n)
	k = Kit.new()                                                      # the pendulum in the middle, over a ring of pegs
	var mid := o + Vector3(-3.6, 0, 0)
	k.turn(mid, [[1.7, 0.0], [1.7, 0.10], [1.5, 0.12], [1.5, 0.02], [0.0001, 0.02]], Color(0.16, 0.24, 0.46), Kit.GLAZE, 48)
	for i in 24:
		var a := TAU * i / 24.0
		k.turn(mid + Vector3(cos(a) * 1.60, 0.12, sin(a) * 1.60), [[0.03, 0.0], [0.028, 0.10], [0.0001, 0.12]], Color(0.95, 0.76, 0.22), Kit.GLAZE, 10)
	boxes.append([mid + Vector3.UP * 0.4, Vector3(3.2, 0.8, 3.2)])
	for q: Vector2 in [Vector2.ZERO, Vector2(1.6, 0), Vector2(-1.6, 0), Vector2(0, 1.6), Vector2(0, -1.6)]:
		blocks.append([mid.x + q.x, mid.z + q.y, 0.6])
	k.box(o + Vector3(-10.4, 0, -6.6), Vector3(1.0, 1.05, 3.4), Color(0.86, 0.60, 0.24), Kit.WOOD, 0.03)             # Pani Iga's desk
	k.box(o + Vector3(-10.4, 1.05, -6.6), Vector3(1.2, 0.05, 3.6), white_(), Kit.GLAZE, 0.02)
	boxes.append([o + Vector3(-10.4, 0.55, -6.6), Vector3(1.2, 1.1, 3.6)])
	k.put(self)
	_swing = Node3D.new()
	_swing.position = mid + Vector3.UP * (HIGH - 0.05)
	add_child(_swing)
	k = Kit.new()
	k.tube([Vector3.ZERO, Vector3(0, -4.65, 0)], 0.008, steel, Kit.METAL, 6)
	k.ball(Vector3(0, -4.72, 0), Vector3.ONE * 0.17, Color(0.86, 0.66, 0.26), Kit.METAL, 26)
	k.turn(Vector3(0, -4.98, 0), [[0.0001, 0.0], [0.022, 0.10]], Color(0.86, 0.66, 0.26), Kit.METAL, 10)
	k.put(_swing)
	for q: Array in [[0.0, 0.55, Color(1.0, 0.80, 0.24), Kit.GLOW], [1.1, 0.10, Color(0.62, 0.56, 0.50), Kit.BAKED], [1.6, 0.16, Color(0.90, 0.74, 0.46), Kit.BAKED], [2.2, 0.17, Color(0.22, 0.48, 0.84), Kit.GLAZE], [2.8, 0.13, Color(0.82, 0.36, 0.20), Kit.BAKED], [3.7, 0.38, Color(0.84, 0.66, 0.48), Kit.GLAZE], [4.7, 0.32, Color(0.90, 0.80, 0.56), Kit.GLAZE]]:
		var n := Node3D.new()                                         # the planets under the ceiling, going round the sun
		var p := Kit.new()
		p.ball(Vector3(q[0], 0, 0), Vector3.ONE * float(q[1]), q[2], q[3], 26)
		if q[0] == 4.7:
			p.turn(Vector3(q[0], 0, 0), [[0.44, 0.0], [0.62, 0.002], [0.62, -0.002], [0.44, 0.0]], Color(0.80, 0.70, 0.50), Kit.GLAZE, 40)
		p.put(n)
		n.position = o + Vector3(4.6, HIGH - 1.0, 0)
		add_child(n)
		_planets.append([n, 0.0 if q[0] == 0.0 else 0.5 / pow(float(q[0]), 1.3), q[0] * 2.1])


## From one place in the hall to another, round the pendulum
func inner(from: Vector3, to: Vector3) -> Array:
	var m := Vector2(C.x - 3.6, C.y)
	var a := Vector2(from.x, from.z)
	var b := Vector2(to.x, to.z)
	if Geometry2D.get_closest_point_to_segment(m, a, b).distance_to(m) > 2.3:
		return [from, to]
	var side := 1.0 if (a.y + b.y) * 0.5 >= m.y else -1.0
	return [from, Vector3(m.x - 2.6 * signf(m.x - a.x), from.y, m.y + 2.7 * side), Vector3(m.x + 2.6 * signf(m.x - a.x), from.y, m.y + 2.7 * side), to]


static func white_() -> Color:
	return Color(0.95, 0.95, 0.94)


func _process(dt: float) -> void:
	if town.walker == null:
		return
	var near_: bool = Vector2(town.walker.global_position.x - C.x, town.walker.global_position.z - C.y).length() < 70.0
	for l: OmniLight3D in _lamps:
		l.visible = near_
	if not near_:
		return
	_t += dt
	var a := 0.30 * sin(_t * 1.45)
	var turn := _t * 0.012
	_swing.rotation = Vector3(a * cos(turn), 0, a * sin(turn))
	for p: Array in _planets:
		p[0].rotation.y = p[2] + _t * p[1]


# ------------------------------------------------------------------ what you do here
func offer(p: Vector3) -> Array:
	if not holds(p):
		return []
	for id: String in EX:
		if Vector2(p.x, p.z).distance_to(EX[id][0]) < 2.9:
			return ["sowa:" + id, "Try it: %s" % (EX[id][2] as String).to_lower(), "Wypróbuj: %s" % (EX[id][3] as String).to_lower()]
	return []


func done(id: String) -> int:
	var d: Variant = town.life.told.get("ex", {})
	return clampi(int(d.get(id, 0)), 0, 3) if d is Dictionary else 0


func all_done() -> int:
	return EX.keys().reduce(func(a: int, k: String) -> int: return a + done(k), 0)


func use(id: String) -> void:
	var s := done(id)
	var ways: Array = []
	for i in range(1, 4):
		ways.append([("★  " if s >= i else "☆  ") + ["Easy", "Harder", "For experts"][i - 1], ("★  " if s >= i else "☆  ") + ["Łatwe", "Trudniejsze", "Dla mistrzów"][i - 1], town.hud.how.bind(id, play.bind(id, i))])
	town.hud.ask([EX[id][2], EX[id][3]], ["Which one would you like to try?", "Od czego zaczniesz?"], ways)


func play(id: String, level: int) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % EX[id][1]).new()
	g.level = level
	if id == "circuit":
		g.theme_ = "wire"
	town.hud.play(g, true)


## A level's been solved: what it pays (called by puzzle.gd)
func solved(id: String, level: int) -> int:
	var life: Node = town.life
	var d: Dictionary = life.told.get("ex", {}) if life.told.get("ex") is Dictionary else {}
	d[id] = maxi(int(d.get(id, 0)), level)
	life.told["ex"] = d
	var n := all_done()
	return life.won("iga", 3 if n >= 15 else (2 if n >= 9 else (1 if n >= 4 else 0)), 4 + 2 * level)


func talk(_who: String) -> void:
	var n := all_done()
	town.hud.say("Pani Iga", [["Touch everything here! Five exhibits, three levels each. Go up to one and press F.", "Tu wszystkiego wolno dotykać! Mamy pięć eksponatów, każdy ma trzy poziomy. Podejdź i naciśnij F."], ["That's %d of 15 solved. Real scientists don't give up either!" % n, "Rozwiązane: %d z 15. Prawdziwi naukowcy też się nie poddają!" % n], ["All fifteen! I'll have to invent new ones.", "Wszystkie piętnaście! Muszę wymyślić nowe."]][0 if n == 0 else (2 if n >= 15 else 1)])
