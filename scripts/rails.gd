extends Node3D
## Rudy's little railway (/root/Town/Rails, the northern map; asked: "the little railway"): a loop of narrow track through the forest, the station with its engine shed, two halts, a small steam engine with three open carriages (train_game.gd: drive it, or only ride), and a handcar (handcar_game.gd).
## True: 785 mm between the rails, opened in 1899 between Gliwice and Rudy, the last trains of the old line about 1992, trips for visitors to Paproć and Stanica, the engine's kind (Las49), the handcar. The loop is made up: the real line goes there and back (tools/north.py head["rail"]).

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Folk := preload("res://scripts/folk.gd")
const GAUGE := 0.785
const TOP := 0.24                                  # the rails' tops, over the ground
const STATION := Vector2(228.0, 40.0)
const SHED := Vector2(232.0, 84.0)
const HALTS := [["Paproć", Vector2(402.0, -268.0)], ["Stanica", Vector2(500.0, 182.0)]]
const CROSSINGS := [Vector2(269.0, -98.0), Vector2(411.0, 252.0)]
const CARS := [0.0, 5.3, 10.6, 15.9]               # how far behind the engine's middle each one's middle is
const BRICK := Color(0.58, 0.27, 0.19)
const GREEN := Color(0.10, 0.30, 0.18)
var town: Node3D
var blocks: Array = []
var pts: PackedVector3Array = []
var far: PackedFloat32Array = []                   # how far along each of them is
var long := 0.0
var home_s := 0.0
var halts: Array = []                              # [name, how far along]
var crossings: Array = []
var train: Array[Node3D] = []
var seats: Array = []                              # who's in the carriages
var waiting: Array = []                            # at each halt: [people]
var trolley: Node3D
var lever: Node3D
var s_ := 0.0                                      # where the engine is
var busy := false
var smoke: CPUParticles3D
var steam: CPUParticles3D
var _wheels: Array[Node3D] = []
var _rods: Array[Node3D] = []
var _solids: Array = []
var _body: StaticBody3D
var _t := 0.0


func floor_in(_x: float, _z: float) -> float:
	return -999.0


func build() -> void:
	for q: Array in town.head["rail"]:
		pts.append(Vector3(q[0], q[1], q[2]))
	far.append(0.0)
	for i in pts.size():
		long += pts[i].distance_to(pts[(i + 1) % pts.size()])
		far.append(long)
	home_s = nearest(Vector2(262.0, 34.0))
	for h: Array in HALTS:
		halts.append([h[0], nearest(h[1])])
	for c: Vector2 in CROSSINGS:
		crossings.append(nearest(c))
	_track()
	_station()
	_shed()
	_halts()
	_crossing_signs()
	_engine()
	for i in 3:
		_carriage(i)
	_handcar()
	_body = StaticBody3D.new()
	for q: Array in _solids:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.transform = q[0]
		_body.add_child(c)
	add_child(_body)
	park()
	for i in 14:                                                             # (nobody's led through the parked train)
		var p := at(home_s + 3.5 - i * 1.7).origin
		blocks.append([p.x, p.z, 1.0])


func nearest(p: Vector2) -> float:
	var best := 0
	for i in pts.size():
		if Vector2(pts[i].x, pts[i].z).distance_squared_to(p) < Vector2(pts[best].x, pts[best].z).distance_squared_to(p):
			best = i
	return far[best]


## The track, so many metres along: its middle on the rails' tops, -z the way it goes
func at(s: float) -> Transform3D:
	s = fposmod(s, long)
	var i := clampi(int(s / long * pts.size()), 0, pts.size() - 1)
	while i > 0 and far[i] > s:
		i -= 1
	while i < pts.size() - 1 and far[i + 1] < s:
		i += 1
	var a := pts[i]
	var b := pts[(i + 1) % pts.size()]
	var c := pts[(i + 2) % pts.size()]
	var z0 := pts[(i - 1 + pts.size()) % pts.size()]
	var f := (s - far[i]) / maxf(0.001, far[i + 1] - far[i])
	var d := (b - z0).normalized().slerp((c - a).normalized(), f)
	return Transform3D(Basis.looking_at(d, Vector3.UP), a.lerp(b, f) + Vector3.UP * TOP)


func _track() -> void:
	var sl := Kit.new()
	sl.box(Vector3(0, -0.20, 0), Vector3(1.36, 0.12, 0.20), Color(0.27, 0.20, 0.15), Kit.WOOD, 0.012)
	var m := sl.mesh()
	var n := int(long / 0.68)
	const PART := 60
	for c in range(0, n, PART):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = m
		mm.instance_count = mini(PART, n - c)
		var mid := at((c + PART * 0.5) * 0.68).origin
		for i in mm.instance_count:
			var t := at((c + i) * 0.68)
			t.origin -= mid
			mm.set_instance_transform(i, t)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.position = mid
		mi.visibility_range_end = 170.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	var steel := Color(0.42, 0.36, 0.32)
	for c in range(0, int(long / 2.0), 30):
		var k := Kit.new()
		for i in 30:
			var a := at((c + i) * 2.0)
			var b := at((c + i + 1) * 2.0)
			for e: float in [-1.0, 1.0]:
				var x := e * GAUGE * 0.5
				var p := func(t: Transform3D, u: float, v: float) -> Vector3: return t * Vector3(x + u, v, 0)
				k.pane(p.call(a, -0.026, 0.0), p.call(a, 0.026, 0.0), p.call(b, 0.026, 0.0), p.call(b, -0.026, 0.0), a.basis.y, Color(0.72, 0.71, 0.70), Kit.METAL)
				for s: float in [-1.0, 1.0]:
					k.pane(p.call(a, 0.026 * s, 0.0), p.call(a, 0.030 * s, -0.09), p.call(b, 0.030 * s, -0.09), p.call(b, 0.026 * s, 0.0), a.basis.x * s, steel, Kit.METAL)
		k.put(self).visibility_range_end = 420.0


# ------------------------------------------------------------------ houses
func _win(k: Kit, p: Vector3, out: Vector3, wide: float, high: float) -> void:
	var side := out.cross(Vector3.UP)
	var sz := func(w: float, h: float, d: float) -> Vector3: return Vector3(absf(side.x) * w + absf(out.x) * d, h, absf(side.z) * w + absf(out.z) * d)
	k.box(p + out * 0.03 - Vector3.UP * 0.08, sz.call(wide + 0.24, 0.10, 0.16), Color(0.72, 0.68, 0.60), Kit.BAKED, 0.01)
	k.box(p + out * 0.01, sz.call(wide, high, 0.07), Color(0.93, 0.92, 0.88), Kit.PAINT, 0.01)
	for e: float in [-0.25, 0.25]:
		for r in 2:
			k.box(p + out * 0.03 + side * e * wide + Vector3.UP * (0.06 + r * high * 0.5), sz.call(wide * 0.42, high * 0.42, 0.05), Color(0.17, 0.23, 0.29), Kit.GLAZE, 0.006)
	k.box(p + out * 0.02 + Vector3.UP * (high + 0.02), sz.call(wide + 0.30, 0.16, 0.10), BRICK.darkened(0.25), Kit.BAKED, 0.01)


func _roof(k: Kit, o: Vector3, half: Vector2, high: float, col: Color) -> void:          # a saddle roof, its ridge along z
	var run := Vector2(half.x + 0.5, high).length()
	var a := atan2(high, half.x + 0.5)
	for e: float in [-1.0, 1.0]:
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * a), o + Vector3(e * (half.x + 0.5) * 0.5, high * 0.5, 0))
		k.box(Vector3.ZERO, Vector3(run + 0.05, 0.14, half.y * 2.0 + 1.0), col, Kit.BAKED, 0.02)
		for i in int(half.y * 2.0 / 0.5):
			k.box(Vector3(0, 0.13, -half.y + i * 0.5), Vector3(run, 0.035, 0.05), col.darkened(0.15), Kit.BAKED, 0.01)
		k.at_ = Transform3D()
	for e: float in [-1.0, 1.0]:                                              # the gables
		for i in 8:
			var f := i / 8.0
			k.box(o + Vector3(0, high * f - 0.02, e * (half.y - 0.12)), Vector3(half.x * 2.0 * (1.0 - f), high / 8.0 + 0.02, 0.2), BRICK if i % 2 == 0 else BRICK.lightened(0.04), Kit.BAKED, 0.006)


func _word(t: String, p: Vector3, way: float, px: float, col: Color, size_ := 64) -> void:
	var l := Label3D.new()
	l.text = t
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = size_
	l.pixel_size = px
	l.outline_size = 0
	l.modulate = col
	l.position = p
	l.rotation.y = way
	l.visibility_range_end = 90.0
	add_child(l)


func _station() -> void:
	var k := Kit.new()
	var y: float = town.height(STATION.x, STATION.y)
	var o := Vector3(STATION.x, y, STATION.y)
	k.box(o + Vector3(0, -0.6, 0), Vector3(10.6, 1.0, 25.6), Color(0.48, 0.46, 0.43), Kit.BAKED, 0.03)
	k.box(o + Vector3(0, 0.4, 0), Vector3(10.2, 3.6, 25.2), BRICK, Kit.BAKED, 0.02)
	for i in 5:                                                              # courses of darker brick
		k.box(o + Vector3(0, 0.9 + i * 0.72, 0), Vector3(10.26, 0.07, 25.26), BRICK.darkened(0.14), Kit.BAKED, 0.004)
	for e: float in [-1.0, 1.0]:
		for i in 7:
			if i == 3:
				k.box(o + Vector3(e * 5.12, 0.4, -10.8 + i * 3.6), Vector3(0.12, 2.5, 1.7), Color(0.20, 0.30, 0.22), Kit.WOOD, 0.02)
				k.box(o + Vector3(e * 5.5, 0.05, -10.8 + i * 3.6), Vector3(0.9, 0.35, 2.4), Color(0.55, 0.54, 0.50), Kit.BAKED, 0.02)
			else:
				_win(k, o + Vector3(e * 5.1, 1.35, -10.8 + i * 3.6), Vector3(e, 0, 0), 1.15, 1.7)
	for i in 2:
		_win(k, o + Vector3(-2.4 + i * 4.8, 1.35, 12.6), Vector3(0, 0, 1), 1.15, 1.7)
		_win(k, o + Vector3(-2.4 + i * 4.8, 1.35, -12.6), Vector3(0, 0, -1), 1.15, 1.7)
	_roof(k, o + Vector3(0, 4.0, 0), Vector2(5.1, 12.6), 3.1, Color(0.52, 0.24, 0.17))
	for z: float in [-6.0, 5.0]:
		k.box(o + Vector3(0.9, 6.2, z), Vector3(0.8, 1.9, 0.8), BRICK.darkened(0.1), Kit.BAKED, 0.02)
	for i in 6:                                                              # a wooden roof over the platform's side
		k.box(o + Vector3(8.4, 0.0, -10.0 + i * 4.0), Vector3(0.18, 3.1, 0.18), Color(0.30, 0.38, 0.28), Kit.WOOD, 0.02)
		k.tube([o + Vector3(8.4, 2.3, -10.0 + i * 4.0), o + Vector3(7.5, 3.1, -10.0 + i * 4.0)], 0.05, Color(0.30, 0.38, 0.28), Kit.WOOD, 7)
		_solids.append([Transform3D(Basis(), o + Vector3(8.4, 1.5, -10.0 + i * 4.0)), Vector3(0.2, 3.0, 0.2)])
		blocks.append([o.x + 8.4, o.z - 10.0 + i * 4.0, 0.4])
	k.at_ = Transform3D(Basis(Vector3.BACK, -0.14), o + Vector3(7.0, 3.35, 0))
	k.box(Vector3.ZERO, Vector3(4.0, 0.10, 21.6), Color(0.44, 0.40, 0.36), Kit.WOOD, 0.01)
	k.at_ = Transform3D()
	var c := at(home_s - 9.0).origin                                           # the platform: a low edge of stone along the track
	for i in 17:
		var t := at(home_s + 7.0 - i * 2.0)
		k.at_ = Transform3D(t.basis, t.origin)
		k.box(Vector3(-1.55, -0.36, -1.0), Vector3(0.45, 0.44, 2.02), Color(0.66, 0.65, 0.61), Kit.BAKED, 0.015)
		k.at_ = Transform3D()
	for z: float in [-4.0, 7.0]:                                              # benches
		for i in 4:
			k.box(o + Vector3(6.0 + i * 0.12, 0.44, z), Vector3(0.10, 0.04, 2.0), Color(0.56, 0.40, 0.24), Kit.WOOD, 0.008)
		for e: float in [-0.8, 0.8]:
			k.box(o + Vector3(6.18, 0.0, z + e), Vector3(0.44, 0.44, 0.08), Color(0.22, 0.24, 0.24), Kit.METAL, 0.01)
		_solids.append([Transform3D(Basis(), o + Vector3(6.18, 0.25, z)), Vector3(0.5, 0.5, 2.0)])
		blocks.append([o.x + 6.2, o.z + z, 0.9])
	for q: Array in [[13.0, -12.0], [13.0, 2.0], [13.0, 16.0], [-9.0, -9.0]]:          # tubs of flowers, lamps, and somebody's luggage
		var f := o + Vector3(q[0], 0.0, q[1])
		k.turn(f, [[0.34, 0.0], [0.42, 0.42], [0.38, 0.42], [0.0001, 0.36, Color(0.22, 0.15, 0.10)]], Color(0.52, 0.36, 0.22), Kit.WOOD, 20)
		for i in 9:
			var a := i * 2.4
			k.ball(f + Vector3(cos(a) * 0.045 * i, 0.50 + 0.05 * float(i % 3), sin(a) * 0.045 * i), Vector3(0.075, 0.06, 0.075), [Color(0.88, 0.20, 0.26), Color(0.97, 0.90, 0.92), Color(0.92, 0.56, 0.72)][i % 3], Kit.SOFT, 9)
			k.ball(f + Vector3(cos(a + 1.0) * 0.045 * i, 0.44, sin(a + 1.0) * 0.045 * i), Vector3(0.09, 0.05, 0.09), Color(0.22, 0.42, 0.18), Kit.SOFT, 8)
		_solids.append([Transform3D(Basis(), f + Vector3(0, 0.25, 0)), Vector3(0.75, 0.5, 0.75)])
		blocks.append([f.x, f.z, 0.6])
	for z: float in [-5.0, 9.0]:
		var f := o + Vector3(15.5, 0, z)
		k.tube([f, f + Vector3(0, 3.3, 0)], [0.07, 0.045], Color(0.10, 0.14, 0.12), Kit.METAL, 12)
		k.turn(f + Vector3(0, 3.3, 0), [[0.05, 0.0], [0.17, 0.10], [0.17, 0.34], [0.0001, 0.36]], Color(1.0, 0.93, 0.74), Kit.GLOW, 16)
		k.turn(f + Vector3(0, 3.64, 0), [[0.26, 0.0], [0.10, 0.14], [0.0001, 0.20]], Color(0.10, 0.14, 0.12), Kit.METAL, 16)
		_solids.append([Transform3D(Basis(), f + Vector3(0, 1.5, 0)), Vector3(0.18, 3.0, 0.18)])
		blocks.append([f.x, f.z, 0.4])
	for i in 4:
		k.at_ = Transform3D(Basis(Vector3.UP, 0.2 * i), o + Vector3(6.4 + 0.12 * i, 0.0, 9.6 + 0.62 * i))
		k.box(Vector3.ZERO, Vector3(0.34 + 0.05 * i, 0.42 + 0.06 * float(i % 2), 0.55), [Color(0.44, 0.26, 0.15), Color(0.20, 0.30, 0.44), Color(0.60, 0.44, 0.26), Color(0.34, 0.16, 0.16)][i], Kit.CLOTH, 0.03)
		k.at_ = Transform3D()
	blocks.append([o.x + 6.6, o.z + 10.5, 1.2])
	k.put(self)
	_word("RUDY", o + Vector3(8.98, 2.98, 0), PI * 0.5, 0.0085, Color(0.96, 0.94, 0.86))
	_word("RUDY", o + Vector3(-5.22, 3.55, 0), -PI * 0.5, 0.0085, Color(0.96, 0.94, 0.86))
	_word("Zabytkowa stacja kolei wąskotorowej, 1899", o + Vector3(-5.22, 3.12, 0), -PI * 0.5, 0.0024, Color(0.96, 0.94, 0.86))
	_solids.append([Transform3D(Basis(), o + Vector3(0, 2.5, 0)), Vector3(10.6, 6.0, 25.6)])
	for x in range(-3, 4):
		for z in range(-8, 9):
			blocks.append([o.x + x * 1.7, o.z + z * 1.55, 0.8])
	c = c


func _shed() -> void:
	var k := Kit.new()
	var y: float = town.height(SHED.x, SHED.y)
	var o := Vector3(SHED.x, y, SHED.y)
	k.box(o + Vector3(0, -0.6, 0), Vector3(13.4, 5.2, 25.4), BRICK.darkened(0.12), Kit.BAKED, 0.03)
	for e: float in [-1.0, 1.0]:
		for i in 5:
			_win(k, o + Vector3(e * 6.7, 1.6, -9.6 + i * 4.8), Vector3(e, 0, 0), 1.6, 2.0)
	for i in 2:                                                              # two big doors to the north
		var x := -3.1 + i * 6.2
		for s: float in [-0.95, 0.95]:
			k.box(o + Vector3(x + s, -0.1, -12.75), Vector3(1.85, 3.7, 0.12), Color(0.22, 0.32, 0.24), Kit.WOOD, 0.02)
			for h: float in [0.4, 1.9, 3.2]:
				k.box(o + Vector3(x + s, h, -12.83), Vector3(1.75, 0.10, 0.05), Color(0.12, 0.13, 0.13), Kit.METAL, 0.01)
	_roof(k, o + Vector3(0, 4.6, 0), Vector2(6.7, 12.7), 3.0, Color(0.36, 0.33, 0.31))
	k.put(self)
	_word("PAROWOZOWNIA", o + Vector3(0, 4.15, -12.84), PI, 0.0065, Color(0.96, 0.94, 0.86))
	_solids.append([Transform3D(Basis(), o + Vector3(0, 3.0, 0)), Vector3(13.6, 7.0, 25.6)])
	for x in range(-4, 5):
		for z in range(-8, 9):
			blocks.append([o.x + x * 1.65, o.z + z * 1.55, 0.8])


func _halts() -> void:
	for h: Array in halts:
		var t := at(h[1])
		var k := Kit.new()
		k.at_ = Transform3D(t.basis, t.origin)
		k.box(Vector3(2.1, -0.40, 6.0), Vector3(2.0, 0.42, 17.0), Color(0.60, 0.57, 0.50), Kit.BAKED, 0.03)          # a strip of gravel with an edge, on the inside of the loop
		for e: float in [-1.6, 1.6]:                                            # a shelter
			for z: float in [5.0, 8.4]:
				k.box(Vector3(4.3 + e * 0.6, -0.3, z), Vector3(0.14, 2.6, 0.14), Color(0.48, 0.35, 0.22), Kit.WOOD, 0.01)
		k.box(Vector3(5.2, 0.0, 6.7), Vector3(0.06, 2.2, 3.5), Color(0.54, 0.40, 0.26), Kit.WOOD, 0.01)
		k.box(Vector3(4.2, 2.25, 6.7), Vector3(2.6, 0.08, 4.2), Color(0.34, 0.30, 0.26), Kit.WOOD, 0.01)
		k.box(Vector3(4.85, 0.35, 6.7), Vector3(0.40, 0.06, 3.0), Color(0.56, 0.42, 0.26), Kit.WOOD, 0.01)
		for e: float in [-1.05, 1.05]:
			k.box(Vector3(2.9 + e, -0.3, -1.6), Vector3(0.09, 2.7, 0.09), Color(0.85, 0.85, 0.83), Kit.PAINT, 0.01)          # the board with the name: stop here
		k.box(Vector3(2.9, 1.75, -1.6), Vector3(2.0, 0.50, 0.06), Color(0.96, 0.95, 0.91), Kit.PAINT, 0.01)
		k.at_ = Transform3D()
		k.put(self)
		for f: float in [0.0, PI]:
			var l := Label3D.new()
			l.text = h[0]
			l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			l.font_size = 64
			l.pixel_size = 0.0055
			l.outline_size = 0
			l.modulate = Color(0.08, 0.10, 0.12)
			add_child(l)
			l.transform = t * Transform3D(Basis(Vector3.UP, f), Vector3(2.9, 2.0, -1.6 + (0.035 if f == 0.0 else -0.035)))
			l.visibility_range_end = 90.0
		_solids.append([t * Transform3D(Basis(), Vector3(5.1, 1.0, 6.7)), Vector3(0.4, 2.2, 3.5)])
		_solids.append([t * Transform3D(Basis(), Vector3(2.1, -0.20, 6.0)), Vector3(2.0, 0.42, 17.0)])
		for z: float in [5.2, 6.7, 8.2]:
			var p := t * Vector3(5.0, 0, z)
			blocks.append([p.x, p.z, 0.7])
		var who: Array = []
		for i in 3:
			var f := Folk.new()
			f.setup("today_w" if (i + waiting.size()) % 2 == 0 else "today", [14, 52, 33, 21, 46, 8][i + waiting.size() * 3], "old" if i == 1 else "")
			f.hold("")
			if i == 2:
				town.Playground.small(f)
				town.Playground.dress(f, i + waiting.size(), waiting.size() == 0, true)
			add_child(f)
			f.global_transform = t * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(2.4, 0.02, 1.6 + i * 1.5))
			f.scale = Vector3.ONE * (0.72 if i == 2 else 1.0)
			f.state = "talk"
			who.append(f)
		waiting.append(who)


func _crossing_signs() -> void:
	for s: float in crossings:
		var k := Kit.new()
		for e: float in [-1.0, 1.0]:
			var t := at(s + e * 3.2)
			k.at_ = Transform3D(t.basis, t.origin) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(e * 2.4, 0, 0))
			k.box(Vector3(0, -0.5, 0), Vector3(0.09, 3.1, 0.09), Color(0.90, 0.90, 0.88), Kit.PAINT, 0.01)
			for r: float in [-1.0, 1.0]:                                          # St Andrew's cross
				var b := k.at_
				k.at_ = b * Transform3D(Basis(Vector3.BACK, r * 0.62), Vector3(0, 2.45, 0.06 * r))
				k.box(Vector3(0, -0.07, 0), Vector3(1.15, 0.15, 0.03), Color(0.95, 0.94, 0.90), Kit.PAINT, 0.01)
				for x: float in [-0.48, 0.48]:
					k.box(Vector3(x, -0.072, 0), Vector3(0.19, 0.154, 0.034), Color(0.82, 0.12, 0.12), Kit.PAINT, 0.006)
				k.at_ = b
			k.at_ = Transform3D()
		for i in 7:                                                              # boards between the rails, to walk over
			var t := at(s - 1.5 + i * 0.5)
			k.at_ = Transform3D(t.basis, t.origin)
			k.box(Vector3(0, -0.10, 0), Vector3(GAUGE - 0.12, 0.09, 0.46), Color(0.42, 0.32, 0.22), Kit.WOOD, 0.01)
			for e: float in [-0.9, 0.9]:
				k.box(Vector3(e, -0.12, 0), Vector3(0.80, 0.09, 0.46), Color(0.42, 0.32, 0.22), Kit.WOOD, 0.01)
			k.at_ = Transform3D()
		var w := at(s - 62.0)                                                    # and before it, for the driver: "W", whistle
		k.at_ = Transform3D(w.basis, w.origin)
		k.box(Vector3(1.9, -0.4, 0), Vector3(0.08, 2.0, 0.08), Color(0.90, 0.90, 0.88), Kit.PAINT, 0.01)
		k.box(Vector3(1.9, 1.35, 0.06), Vector3(0.62, 0.62, 0.05), Color(0.97, 0.96, 0.92), Kit.PAINT, 0.01)
		k.at_ = Transform3D()
		k.put(self)
		var l := Label3D.new()
		l.text = "W"
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 96
		l.pixel_size = 0.0052
		l.outline_size = 0
		l.modulate = Color(0.06, 0.07, 0.08)
		add_child(l)
		l.transform = w * Transform3D(Basis(), Vector3(1.9, 1.66, 0.092))
		l.visibility_range_end = 80.0


# ------------------------------------------------------------------ the train: each one's middle on the rails' tops, its front to -z
func _axle(on: Node3D, z: float, r: float, col: Color, spokes := true) -> void:
	for e: float in [-1.0, 1.0]:
		var h := Node3D.new()
		on.add_child(h)
		h.position = Vector3(e * (GAUGE * 0.5 + 0.02), r, z)
		var k := Kit.new()
		k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
		k.turn(Vector3(0, -0.035, 0), [[r * 0.86, 0.0], [r, 0.012], [r, 0.058], [r * 0.86, 0.07]], Color(0.52, 0.52, 0.54), Kit.METAL, 30)
		k.turn(Vector3(0, -0.028, 0), [[0.0001, 0.0], [r * 0.24, 0.0], [r * 0.24, 0.056], [0.0001, 0.056]], col, Kit.GLAZE, 18)
		if not spokes:
			k.turn(Vector3(0, -0.02, 0), [[0.0001, 0.0], [r * 0.9, 0.0], [r * 0.9, 0.03], [0.0001, 0.03]], col, Kit.GLAZE, 26)
		k.at_ = Transform3D()
		if spokes:
			for i in 9:
				var a := TAU * i / 9.0
				k.tube([Vector3(0, cos(a), sin(a)) * r * 0.2, Vector3(0, cos(a), sin(a)) * r * 0.9], 0.016, col, Kit.GLAZE, 6)
		k.put(h)
		h.set_meta("r", r)
		_wheels.append(h)


func _engine() -> void:
	var n := Node3D.new()
	add_child(n)
	train.append(n)
	var k := Kit.new()
	var black := Color(0.075, 0.080, 0.085)
	var red := Color(0.74, 0.12, 0.10)
	var brass := Color(0.86, 0.66, 0.26)
	k.box(Vector3(0, 0.42, 0.0), Vector3(1.10, 0.20, 4.9), red, Kit.GLAZE, 0.02)                    # the frame, the buffer beams
	for z: float in [-2.46, 2.46]:
		k.box(Vector3(0, 0.36, z), Vector3(1.62, 0.32, 0.10), red, Kit.GLAZE, 0.02)
		k.box(Vector3(0, 0.42, z * 1.045), Vector3(0.24, 0.18, 0.18), black, Kit.METAL, 0.03)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 1.22, 0.75))                       # the boiler
	k.turn(Vector3.ZERO, [[0.44, 0.0], [0.47, 0.02], [0.47, 2.52], [0.50, 2.54], [0.50, 3.05], [0.44, 3.08], [0.0001, 3.10]], black, Kit.GLAZE, 36)
	for y: float in [0.5, 1.2, 1.9]:
		k.turn(Vector3(0, y, 0), [[0.475, 0.0], [0.480, 0.01], [0.480, 0.05], [0.475, 0.06]], brass, Kit.METAL, 36)
	k.turn(Vector3(0, 3.10, 0), [[0.33, 0.0], [0.30, 0.03], [0.0001, 0.05]], Color(0.12, 0.125, 0.13), Kit.GLAZE, 30)
	k.at_ = Transform3D()
	k.turn(Vector3(0, 1.62, -1.92), [[0.17, 0.0], [0.13, 0.12], [0.12, 0.62], [0.17, 0.72], [0.19, 0.84], [0.15, 0.86], [0.10, 0.80]], black, Kit.GLAZE, 26)          # chimney, dome, sandbox
	k.turn(Vector3(0, 1.62, -0.70), [[0.24, 0.0], [0.23, 0.18], [0.17, 0.32], [0.0001, 0.38]], brass, Kit.METAL, 28)
	k.turn(Vector3(0, 1.62, -1.28), [[0.16, 0.0], [0.16, 0.16], [0.10, 0.24], [0.0001, 0.26]], black, Kit.GLAZE, 22)
	for e: float in [-1.0, 1.0]:
		k.box(Vector3(e * 0.66, 0.66, -0.35), Vector3(0.36, 0.62, 2.35), GREEN, Kit.GLAZE, 0.03)          # water tanks, lined in yellow
		for y: float in [0.70, 1.22]:
			k.box(Vector3(e * 0.845, y, -0.35), Vector3(0.006, 0.018, 2.2), brass, Kit.PAINT, 0.001)
		k.box(Vector3(e * 0.62, 0.40, -1.95), Vector3(0.30, 0.32, 0.62), black, Kit.GLAZE, 0.03)          # cylinders
		k.tube([Vector3(e * 0.56, 1.52, -1.7), Vector3(e * 0.60, 1.58, 0.6)], 0.016, brass, Kit.METAL, 7)
		k.turn(Vector3(e * 0.44, 0.95, -2.36), [[0.09, 0.0], [0.10, 0.02], [0.09, 0.14], [0.0001, 0.14]], black, Kit.GLAZE, 16)          # lamps
		k.ball(Vector3(e * 0.44, 1.02, -2.46), Vector3(0.07, 0.07, 0.03), Color(1.0, 0.94, 0.72), Kit.GLOW, 16)
	k.ball(Vector3(0, 1.86, -2.20), Vector3(0.09, 0.09, 0.05), Color(1.0, 0.94, 0.72), Kit.GLOW, 16)
	for e: float in [-1.0, 1.0]:                                              # the cab: open sides, a roof
		k.box(Vector3(e * 0.80, 0.52, 1.55), Vector3(0.05, 0.85, 1.45), GREEN, Kit.GLAZE, 0.015)
		for z: float in [0.86, 2.24]:
			k.box(Vector3(e * 0.80, 1.37, z), Vector3(0.06, 0.98, 0.09), GREEN, Kit.GLAZE, 0.012)
		k.box(Vector3(e * 0.80, 1.36, 1.55), Vector3(0.09, 0.04, 1.40), brass, Kit.METAL, 0.01)
	k.box(Vector3(0, 0.52, 2.28), Vector3(1.60, 0.95, 0.05), GREEN, Kit.GLAZE, 0.015)
	for e: float in [-1.0, 1.0]:
		k.box(Vector3(e * 0.62, 1.40, 0.84), Vector3(0.36, 0.95, 0.05), GREEN, Kit.GLAZE, 0.012)
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * 0.20), Vector3(e * 0.46, 2.36, 1.56))
		k.box(Vector3.ZERO, Vector3(0.98, 0.05, 1.86), black, Kit.GLAZE, 0.015)
		k.at_ = Transform3D()
	k.box(Vector3(0, 0.62, 0.92), Vector3(0.90, 0.95, 0.14), Color(0.13, 0.13, 0.14), Kit.METAL, 0.02)          # what the driver has before him
	k.ball(Vector3(0, 0.98, 1.0), Vector3(0.14, 0.12, 0.03), Color(1.0, 0.55, 0.16), Kit.GLOW, 16)
	for i in 3:
		k.turn(Vector3(-0.28 + i * 0.28, 1.50, 0.98), [[0.055, 0.0], [0.055, 0.02]], brass, Kit.METAL, 16)
	k.tube([Vector3(0.34, 1.30, 0.98), Vector3(0.42, 1.50, 1.14)], 0.014, Color(0.7, 0.7, 0.72), Kit.METAL, 7)
	k.put(n)
	for t: Array in [["Las49", Vector3(0.856, 0.96, -0.35), PI * 0.5], ["Las49", Vector3(-0.856, 0.96, -0.35), -PI * 0.5]]:
		var l := Label3D.new()
		l.text = t[0]
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 64
		l.pixel_size = 0.0036
		l.outline_size = 0
		l.modulate = brass.lightened(0.2)
		n.add_child(l)
		l.position = t[1]
		l.rotation.y = t[2]
		l.visibility_range_end = 40.0
	for z: float in [-1.25, -0.45, 0.35, 1.15]:
		_axle(n, z, 0.29, red)
	for e: float in [-1.0, 1.0]:                                              # the rods between the wheels
		var r := Node3D.new()
		n.add_child(r)
		var q := Kit.new()
		q.box(Vector3(0, -0.03, -0.05), Vector3(0.035, 0.06, 2.55), Color(0.72, 0.72, 0.74), Kit.METAL, 0.01)
		q.tube([Vector3(0.0, 0.0, 0.35), Vector3(0.0, 0.02, -1.75)], 0.022, Color(0.72, 0.72, 0.74), Kit.METAL, 7)
		q.put(r)
		r.set_meta("x", e * (GAUGE * 0.5 + 0.085))
		_rods.append(r)
	smoke = _cloud(Vector3(0, 2.55, -1.92), 34, 2.6, 0.55, Color(0.80, 0.80, 0.82, 0.42), Vector3(0, 1, 0))
	n.add_child(smoke)
	steam = _cloud(Vector3(0.7, 0.45, -2.1), 16, 0.8, 0.3, Color(0.96, 0.97, 0.98, 0.5), Vector3(1, 0.1, -0.2))
	steam.emitting = false
	n.add_child(steam)


func _cloud(p: Vector3, many: int, secs: float, big: float, col: Color, way: Vector3) -> CPUParticles3D:
	var c := CPUParticles3D.new()
	c.amount = many
	c.lifetime = secs
	c.local_coords = false
	c.position = p
	c.direction = way
	c.spread = 14.0
	c.gravity = Vector3(0.15, 0.6, 0)
	c.initial_velocity_min = 1.0
	c.initial_velocity_max = 1.8
	c.scale_amount_min = 0.5
	c.scale_amount_max = 1.0
	var cu := Curve.new()
	cu.add_point(Vector2(0, 0.25))
	cu.add_point(Vector2(1, 1.0))
	c.scale_amount_curve = cu
	var g := Gradient.new()
	g.colors = PackedColorArray([col, Color(col, 0.0)])
	c.color_ramp = g
	var m := QuadMesh.new()                                                   # soft round puffs, always facing you
	m.size = Vector2.ONE * big * 2.6
	var s := StandardMaterial3D.new()
	var gt := GradientTexture2D.new()
	var gg := Gradient.new()
	gg.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	gg.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gt.gradient = gg
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	s.albedo_texture = gt
	s.vertex_color_use_as_albedo = true
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	s.billboard_keep_scale = true
	m.material = s
	c.mesh = m
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return c


## An open summer carriage: benches across, a roof on thin posts
func _carriage(i: int) -> void:
	var n := Node3D.new()
	add_child(n)
	train.append(n)
	var k := Kit.new()
	var col: Color = [Color(0.72, 0.16, 0.13), Color(0.90, 0.68, 0.20), Color(0.16, 0.38, 0.62)][i]
	k.box(Vector3(0, 0.40, 0), Vector3(1.50, 0.12, 4.6), Color(0.40, 0.30, 0.20), Kit.WOOD, 0.012)
	k.box(Vector3(0, 0.24, 0), Vector3(0.50, 0.18, 4.7), Color(0.15, 0.15, 0.16), Kit.METAL, 0.02)
	for e: float in [-1.0, 1.0]:
		for z in 3:
			k.box(Vector3(e * 0.74, 0.52, -1.52 + z * 1.52), Vector3(0.05, 0.62, 0.86), col, Kit.GLAZE, 0.015)
			k.box(Vector3(e * 0.768, 0.80, -1.52 + z * 1.52), Vector3(0.006, 0.03, 0.70), Color(0.95, 0.92, 0.80), Kit.PAINT, 0.001)
		for z: float in [-2.24, -0.76, 0.76, 2.24]:
			k.box(Vector3(e * 0.72, 0.52, z), Vector3(0.06, 1.62, 0.06), col.darkened(0.15), Kit.WOOD, 0.01)
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * 0.12), Vector3(e * 0.42, 2.16, 0))
		k.box(Vector3.ZERO, Vector3(0.88, 0.05, 4.9), Color(0.90, 0.88, 0.80), Kit.PAINT, 0.012)
		k.at_ = Transform3D()
	for z: float in [-2.27, 2.27]:
		k.box(Vector3(0, 0.52, z), Vector3(1.46, 0.75, 0.05), col, Kit.GLAZE, 0.015)
	for r in 4:                                                               # benches, all looking ahead
		var z := -1.55 + r * 1.05
		k.box(Vector3(0, 0.90, z), Vector3(1.36, 0.05, 0.38), Color(0.60, 0.44, 0.27), Kit.WOOD, 0.01)
		k.box(Vector3(0, 0.95, z + 0.21), Vector3(1.36, 0.48, 0.04), Color(0.60, 0.44, 0.27), Kit.WOOD, 0.01)
		k.box(Vector3(0, 0.52, z), Vector3(1.2, 0.38, 0.05), Color(0.44, 0.32, 0.20), Kit.WOOD, 0.01)
	k.put(n)
	for z: float in [-1.5, 1.5]:
		_axle(n, z, 0.20, Color(0.13, 0.13, 0.14), false)
	for j in 2:                                                               # some who came for the day, and room for those who wait at the halts
		for r in 3:
			var f := Folk.new()
			var g := i * 6 + j * 3 + r
			f.setup("today_w" if g % 2 == 0 else "today", 9 + g * 11, "old" if g % 5 == 3 else "")
			f.hold("")
			n.add_child(f)
			var kid := g % 4 == 2
			if kid:
				town.Playground.small(f)
				town.Playground.dress(f, g, g % 2 == 0, true)
			f.position = Vector3(-0.34 + 0.68 * j, 0.52, -0.46 + r * 1.05 - 1.05)
			f.seated = true
			f.position.y = 0.95 + 0.05 - f._leg[0].position.y * f.scale.y
			f.state = "talk"
			f.visible = (g * 7) % 3 != 0
			seats.append(f)


func _handcar() -> void:
	trolley = Node3D.new()
	add_child(trolley)
	var k := Kit.new()
	k.box(Vector3(0, 0.34, 0), Vector3(1.15, 0.08, 1.9), Color(0.52, 0.38, 0.24), Kit.WOOD, 0.012)
	k.box(Vector3(0, 0.22, 0), Vector3(0.8, 0.12, 1.7), Color(0.20, 0.21, 0.23), Kit.METAL, 0.02)
	for e: float in [-0.14, 0.14]:
		k.tube([Vector3(e, 0.42, 0.25), Vector3(e * 0.4, 1.12, 0.0)], 0.035, Color(0.80, 0.16, 0.12), Kit.GLAZE, 9)
		k.tube([Vector3(e, 0.42, -0.25), Vector3(e * 0.4, 1.12, 0.0)], 0.035, Color(0.80, 0.16, 0.12), Kit.GLAZE, 9)
	k.put(trolley)
	lever = Node3D.new()
	trolley.add_child(lever)
	lever.position = Vector3(0, 1.12, 0)
	k = Kit.new()
	k.tube([Vector3(0, 0, -0.85), Vector3(0, 0, 0.85)], 0.032, Color(0.62, 0.64, 0.66), Kit.METAL, 10)
	for z: float in [-0.85, 0.85]:
		k.tube([Vector3(-0.36, 0, z), Vector3(0.36, 0, z)], 0.026, Color(0.55, 0.40, 0.26), Kit.WOOD, 10)
	k.put(lever)
	for z: float in [-0.62, 0.62]:
		_axle(trolley, z, 0.20, Color(0.80, 0.16, 0.12))


## Everything where it stands when nobody's driving
func park() -> void:
	busy = false
	s_ = home_s
	place(s_)
	put_trolley(home_s + 17.0)
	var i := 0
	for who: Array in waiting:
		for f: Node3D in who:
			f.visible = true
		i += 1
	for j in seats.size():
		seats[j].visible = (j * 7) % 3 != 0
	if _body:
		for c in _body.get_children():
			if c.has_meta("train"):
				c.queue_free()
		for j in train.size():                                                  # (you can't walk through it)
			var c := CollisionShape3D.new()
			var x := BoxShape3D.new()
			x.size = Vector3(1.7, 2.4, 5.0)
			c.shape = x
			c.set_meta("train", true)
			_body.add_child(c)
			c.global_transform = train[j].global_transform * Transform3D(Basis(), Vector3(0, 1.1, 0))


func free_line() -> void:                                                      # it's moving: nothing solid stays behind
	busy = true
	for c in _body.get_children():
		if c.has_meta("train"):
			c.queue_free()


func place(s: float) -> void:
	var d := s - s_
	s_ = s
	for i in train.size():
		var a := at(s - float(CARS[i]) + 1.6)
		var b := at(s - float(CARS[i]) - 1.6)
		var p := (a.origin + b.origin) * 0.5
		train[i].global_transform = Transform3D(Basis.looking_at(a.origin - b.origin, Vector3.UP), p)
	for w in _wheels:
		if w.get_parent() != trolley:
			w.rotate_x(-d / float(w.get_meta("r")))
	var turn := s / 0.29
	for i in 2:
		_rods[i].position = Vector3(_rods[i].get_meta("x"), 0.29 + 0.13 * sin(turn + i * PI * 0.5), 0.13 * cos(turn + i * PI * 0.5))


func put_trolley(s: float) -> void:
	trolley.global_transform = at(s)


func whistle() -> void:
	Sfx.near("whistle", 3.0)
	if steam:
		steam.restart()
		steam.emitting = true
		get_tree().create_timer(0.9, false).timeout.connect(func() -> void: steam.emitting = false)


# ------------------------------------------------------------------ what there is to do
func offer(p: Vector3) -> Array:
	if busy:
		return []
	if trolley.global_position.distance_to(p) < 3.0:
		return ["rails:handcar", "Try the handcar", "Wypróbuj drezynę"]
	for n in train.slice(1):
		if n.global_position.distance_to(p) < 3.4:
			return ["rails:ride", "Get into the carriage", "Wsiądź do wagonika"]
	return []


func use(what: String) -> void:
	match what:
		"ride": game("train", 0)
		"handcar": town.hud.how("handcar", game.bind("handcar"))


func talk(_who: String) -> void:
	var h: CanvasLayer = town.hud
	var s := int(town.life.stars.get("ksawery", 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	h.ask(["Pan Ksawery's engine", "Parowóz pana Ksawerego"], ["She's under steam! A little more than three quarters of a metre between the rails, that's all she needs. Up you get: the lever's yours, and I'll shovel the coal.", "Para jest! Trochę ponad trzy czwarte metra między szynami i więcej jej nie trzeba. Wskakuj: dźwignia jest twoja, a ja dorzucam do pieca."], [
		[mark.call(1) + "Once round, stop at both halts", mark.call(1) + "Jedno okrążenie i dwa przystanki", h.how.bind("train", game.bind("train", 1))], [mark.call(2) + "And whistle before the crossings", mark.call(2) + "I gwizd przed przejazdami", h.how.bind("train", game.bind("train", 2))],
		[mark.call(3) + "Like a real driver", mark.call(3) + "Jak zawodowy maszynista", h.how.bind("train", game.bind("train", 3))], ["I'd rather sit in a carriage and look out", "Wolę usiąść w wagoniku i patrzeć", game.bind("train", 0)]])


func game(which: String, level := 1) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % which.trim_suffix(".gd").trim_suffix("_game")).new()
	g.level = level
	town.life.alight()
	town.hud.play(g, true)


func season(_s: String) -> void:
	pass


func _process(dt: float) -> void:
	_t += dt
	if train.is_empty() or town.walker == null:
		return
	var near_: bool = town.walker.global_position.distance_squared_to(train[0].global_position) < 40000.0 or busy
	smoke.emitting = near_
	if not busy:
		smoke.speed_scale = 0.5
