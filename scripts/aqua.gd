extends "res://scripts/hall.gd"
## The indoor part of H2Ostróg (/root/Town/Aqua; asked: "the pool should be open all year, because it is"): inside the real hall north of the Oder. True, from the pages of OSiR: it opened on 1 May 2014, it has a slide, a jacuzzi, a snow grotto and saunas,
## and since 2026 a pool you swim out of, into the open air. How it's laid out in here is made up. The water's the same as outside: lido.gd swim() asks wet() and deck().
## x to the right as you come in, z towards the door (all of it's further in: minus). Beata's rings: dive_game.gd; the slide: slide_game.gd, level 5.

const Made := preload("res://scripts/data/made.gd")
const Look := preload("res://scripts/battle/look.gd")
const AT := Vector2(-10.13, -659.33)
const AL := Vector2(0.99908, -0.0429)
const Y := 3.90
const W := 3.80
const ROOM := Rect2(-5.7, -36.2, 17.6, 35.9)
const HIGH := 6.3
## [where, how deep]: those that touch are one pool
const POOLS := {"lanes": [Rect2(3.4, -34.6, 7.6, 25.0), 1.80], "fun": [Rect2(-4.4, -23.4, 6.0, 11.4), 1.30], "hot": [Rect2(-4.7, -28.6, 2.8, 2.8), 0.80], "out": [Rect2(-1.6, -38.4, 3.2, 9.6), 1.30], "sky": [Rect2(-3.4, -46.6, 7.0, 8.2), 1.30]}
const OUTSIDE := Rect2(-5.0, -48.2, 10.2, 11.8)          # the deck round the pool in the open
const GROTTO := Rect2(6.9, -7.4, 4.9, 4.6)
const TUBE := [Vector3(-3.4, 8.45, -9.2), Vector3(-3.5, 8.35, -10.6), Vector3(-3.7, 7.9, -13.5), Vector3(-3.8, 7.2, -17.0), Vector3(-3.3, 6.6, -20.2), Vector3(-1.7, 6.15, -21.9), Vector3(0.0, 5.7, -20.9), Vector3(0.6, 5.2, -18.4), Vector3(0.5, 4.6, -16.2), Vector3(0.3, 4.25, -14.6), Vector3(0.2, 4.2, -12.6)]
var snow_t := 0.0
var _steam: Array = []
var _bubbles: CPUParticles3D
var _deck: ShaderMaterial
var _said := {}


static func world(x: float, z: float) -> Vector2:
	return AT + AL * x + Vector2(-AL.y, AL.x) * z


static func here(p: Vector2) -> Vector2:
	return Vector2((p - AT).dot(AL), (p - AT).dot(Vector2(-AL.y, AL.x)))


## The door, four tall windows to the slides outside, and where the water goes out
static func holes() -> Array:
	var west := (Vector2(-17.73, -695.56) - Vector2(-16.07, -659.07)).normalized()
	var out: Array = [[world(0, 0), AL, 1.9, 2.7], [world(0, -36.55), AL, 3.4, 2.45, Y + 2.2]]
	for i in 4:
		out.append([Vector2(-16.07, -659.07) + west * (10.6 + i * 6.8), west, 5.4, 4.7])
	return out


static func prepare(t: Node3D) -> void:
	for j in range(int((-712.0 + t.half) / t.cell), int((-656.0 + t.half) / t.cell)):
		for i in range(int((-22.0 + t.half) / t.cell), int((8.0 + t.half) / t.cell)):
			var p := here(Vector2(i * t.cell - t.half, j * t.cell - t.half))
			var k: int = j * t.n + i
			if ROOM.grow(-0.1).has_point(p):
				t.hgt[k] = minf(t.hgt[k], Y - 0.32)
			var far := p.distance_to(p.clamp(OUTSIDE.position, OUTSIDE.end))
			if far < 4.0 and p.y < -36.9:
				t.hgt[k] = lerpf(Y - 0.10, t.hgt[k], smoothstep(0.0, 4.0, far))
			for q: Array in POOLS.values():
				if (q[0] as Rect2).grow(0.9).has_point(p):
					t.hgt[k] = Y - 2.8
	for what: String in ["trees", "cars", "lamps"]:
		if t.head.get(what) is Array:
			t.head[what] = (t.head[what] as Array).filter(func(q: Array) -> bool: return not OUTSIDE.grow(1.5).has_point(here(Vector2(q[0], q[1]))))
	for i in 3:                                                    # no grass through the deck
		var im: Image = t._pics[i]
		var s: float = im.get_width() / (float(t.half) * 2.0)
		for y in range(int((-712.0 + t.half) * s), int((-694.0 + t.half) * s) + 1):
			for x in range(int((-20.0 + t.half) * s), int((-3.0 + t.half) * s) + 1):
				if OUTSIDE.grow(0.6).has_point(here(Vector2(x / s - t.half, y / s - t.half))):
					im.set_pixel(x, y, Color(0, 1 if i == 0 else 0, 0, im.get_pixel(x, y).a))


func build() -> void:
	kind = "aqua"
	who = "beata"
	F = Y
	position = Vector3(AT.x, F, AT.y)
	rotation.y = -atan2(AL.y, AL.x)
	room = ROOM
	high = HIGH
	door = Vector2(0, -0.1)
	looks = {"look_board": [Vector2(-4.6, -4.0), ["What's what here", "Co tu jest"], ["This hall opened on 1 May 2014. A lady from the town thought of the name: H2O is water, and Ostróg is this part of Racibórz. In 2026 came the slides outside, and a pool you swim out of into the open air. In winter, too: the water's warm!", "Hala działa od 1 maja 2014 roku. Nazwę wymyśliła mieszkanka miasta: H2O to woda, a Ostróg to ta część Raciborza. W 2026 roku doszły zjeżdżalnie na dworze i basen, z którego wypływa się na zewnątrz. Zimą też: woda jest ciepła!"]]}
	_basins()
	_walls()
	_things()
	_grotto()
	_tube()
	_open_air()
	close_up()


# ------------------------------------------------------------------ where the water is
func floor_in(x: float, z: float) -> float:
	var q := here(Vector2(x, z))
	if not (ROOM.grow(0.3).has_point(q) or OUTSIDE.has_point(q) or absf(q.x) < 1.1 and absf(q.y + 0.1) < 0.7 or absf(q.x) < 1.6 and q.y < -36.0 and q.y > -38.5):
		return -999.0
	for d: Array in POOLS.values():
		if (d[0] as Rect2).has_point(q):
			return Y - float(d[1])
	return Y


func deck(p: Vector3) -> bool:
	return floor_in(p.x, p.z) == Y


func wet(p: Vector3) -> bool:
	if p.y > W - 0.60:
		return false
	var q := here(Vector2(p.x, p.z))
	return POOLS.values().any(func(d: Array) -> bool: return (d[0] as Rect2).grow(0.1).has_point(q))


func holds(p: Vector3) -> bool:
	var q := here(Vector2(p.x, p.z))
	return ROOM.has_point(q) and p.y > Y - 2.5 and p.y < Y + HIGH


func warm(p: Vector3) -> bool:                    # outside, in the pool under the sky
	return OUTSIDE.has_point(here(Vector2(p.x, p.z)))


## From the door to the middle of the way through, and only then on
func inner(from: Vector3, to: Vector3) -> Array:
	var a := _local(from)
	var b := _local(to)
	var out: Array = [from]
	if (a.z > -7.6) != (b.z > -7.6):
		var by := [at(3.0, from.y - F, -6.6), at(3.0, from.y - F, -8.7)]
		if a.z < b.z:
			by.reverse()
		out.append_array(by)
	return out + [to]


# ------------------------------------------------------------------ building it
func _mat(which: String) -> ShaderMaterial:
	return Lido._mat(which)


func _quad(st: SurfaceTool, n: Vector3, p: Array) -> void:
	for i: int in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.add_vertex(p[i])


## The floor with the pools in it: every pool's edges cut the floor into squares, each is water or tiles; where they meet there's a wall under and a pale rim above. In the town's own metres: the tiles count from there
func _basins() -> void:
	var tile := SurfaceTool.new()
	var pave := SurfaceTool.new()
	var water := SurfaceTool.new()
	for st: SurfaceTool in [tile, pave, water]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k := Kit.new()
	var xs: Array = []
	var zs: Array = []
	var all: Array = [ROOM.grow(0.25), OUTSIDE]
	for r: Rect2 in all + POOLS.values().map(func(d: Array) -> Rect2: return d[0]):
		xs.append_array([r.position.x, r.end.x])
		zs.append_array([r.position.y, r.end.y])
	xs.sort()
	zs.sort()
	var deep := func(p: Vector2) -> float:                         # 0 the floor, more a pool, -1 nothing
		for d: Array in POOLS.values():
			if (d[0] as Rect2).has_point(p):
				return d[1]
		return 0.0 if all.any(func(r: Rect2) -> bool: return r.has_point(p)) else -1.0
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			var x0: float = xs[i]
			var x1: float = xs[i + 1]
			var z0: float = zs[j]
			var z1: float = zs[j + 1]
			if x1 - x0 < 0.01 or z1 - z0 < 0.01:
				continue
			var m := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
			var d: float = deep.call(m)
			if d < 0.0:
				continue
			var y := -d
			_quad(tile if d > 0.0 else pave, Vector3.UP, [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)])
			block(Vector3(m.x, y - 0.25, m.y), Vector3(x1 - x0 + 0.02, 0.5, z1 - z0 + 0.02))
			if d == 0.0:
				continue
			_quad(water, Vector3.UP, [Vector3(x0, W - Y, z0), Vector3(x1, W - Y, z0), Vector3(x1, W - Y, z1), Vector3(x0, W - Y, z1)])
			for e: Array in [[Vector2(x0 - 0.05, m.y), Vector3.RIGHT, Vector3(x0, y, z1), Vector3(x0, y, z0)], [Vector2(x1 + 0.05, m.y), Vector3.LEFT, Vector3(x1, y, z0), Vector3(x1, y, z1)],
					[Vector2(m.x, z0 - 0.05), Vector3.BACK, Vector3(x0, y, z0), Vector3(x1, y, z0)], [Vector2(m.x, z1 + 0.05), Vector3.FORWARD, Vector3(x1, y, z1), Vector3(x0, y, z1)]]:
				if deep.call(e[0]) > 0.0:
					continue
				var a: Vector3 = e[2]
				var b: Vector3 = e[3]
				_quad(tile, e[1], [a, b, Vector3(b.x, 0, b.z), Vector3(a.x, 0, a.z)])
				var mid := (a + b) * 0.5
				var l := (b - a).abs()
				block(Vector3(mid.x, y * 0.5 - 0.02, mid.z) - e[1] * 0.2, Vector3(maxf(l.x, 0.4), d - 0.04, maxf(l.z, 0.4)))
				k.box(Vector3(mid.x, -0.05, mid.z) - e[1] * 0.10, Vector3(maxf(l.x + 0.08, 0.24), 0.062, maxf(l.z + 0.08, 0.24)), Color(0.88, 0.90, 0.90), Kit.PAINT, 0.01)
	for q: Array in [[tile, "pooltile"], [pave, "paving"], [water, "poolwater"]]:
		var mi := MeshInstance3D.new()
		mi.mesh = (q[0] as SurfaceTool).commit()
		var m := _mat(q[1])
		if q[1] == "paving":
			m.set_shader_parameter("c", Vector3(0.60, 0.63, 0.62))
			m.set_shader_parameter("size", Vector2(0.30, 0.30))
			_deck = m
		mi.material_override = m
		if q[1] == "poolwater":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	for i in 3:                                                    # ropes between the lanes
		var x := 3.4 + 7.6 * (i + 1) / 4.0
		for j in 49:
			k.ball(Vector3(x, W - Y + 0.01, -34.3 + j * 0.507), Vector3(0.065, 0.065, 0.17), Color(0.10, 0.36, 0.72) if j / 4 % 2 == 0 else Color(0.95, 0.95, 0.93), Kit.GLAZE, 8)
	for i in 4:                                                    # starting blocks with their numbers
		var x := 3.4 + 7.6 * (i + 0.5) / 4.0
		k.box(Vector3(x, 0, -34.98), Vector3(0.62, 0.55, 0.56), Color(0.92, 0.93, 0.94), Kit.PAINT, 0.03)
		k.box(Vector3(x, 0.55, -34.94), Vector3(0.64, 0.05, 0.60), Color(0.14, 0.40, 0.72), Kit.PAINT, 0.02)
		block(Vector3(x, 0.3, -34.98), Vector3(0.62, 0.6, 0.56))
		text(str(i + 1), Vector3(x, 0.42, -34.69), 0.0, 0.0045, Color(0.12, 0.34, 0.62))
	var steel := Color(0.76, 0.78, 0.80)
	for e: Array in [[Vector2(3.4, -11.0), 0.0], [Vector2(3.4, -32.5), 0.0], [Vector2(1.6, -13.4), PI], [Vector2(1.6, -30.2), PI], [Vector2(-3.4, -42.0), 0.0], [Vector2(-1.9, -27.2), PI]]:          # ladders
		var d := Vector3(cos(e[1]), 0, 0)
		for s: float in [-0.28, 0.28]:
			var o := Vector3(e[0].x, 0, e[0].y + s)
			k.tube([o + d * 0.10 + Vector3.DOWN * 0.7, o + d * 0.10 + Vector3.UP * 0.55, o + Vector3.UP * 0.82 - d * 0.12, o - d * 0.45 + Vector3.UP * 0.70, o - d * 0.52], 0.022, steel, Kit.METAL, 10)
	k.put(self)
	_bubbles = _jet(Vector3(-3.3, W - Y, -27.2), Vector3.UP, 1.1, 60)
	_bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_bubbles.emission_box_extents = Vector3(1.1, 0.02, 1.1)
	_jet(Vector3(-4.3, 0.7, -20.0), Vector3(1, -0.3, 0), 2.6, 20)
	_jet(Vector3(-1.2, W - Y, -17.5), Vector3.UP, 3.0, 24)


func _jet(p: Vector3, dir: Vector3, speed: float, n: int) -> CPUParticles3D:
	var j: CPUParticles3D = town.lido._jet(Vector3.ZERO, dir, speed, n)
	j.reparent(self, false)
	j.position = p
	return j


## White walls with a blue band, tall glass to the slides, a wooden roof on beams
func _walls() -> void:
	var k := Kit.new()
	var white := Color(0.93, 0.95, 0.95)
	var x0 := ROOM.position.x
	var x1 := ROOM.end.x
	var z0 := ROOM.position.y
	var z1 := ROOM.end.y
	var full := func(a: Vector2, b: Vector2, y0: float, y1: float, thick := 0.16) -> void:          # a piece of wall between two corners
		var m := (a + b) * 0.5
		var l := (b - a).abs()
		wall(k, Vector3(m.x, y0, m.y), Vector3(maxf(l.x, thick), y1 - y0, maxf(l.y, thick)), white)
	full.call(Vector2(x1 + 0.08, z0), Vector2(x1 + 0.08, z1), 0.0, HIGH)
	full.call(Vector2(x0, z1 + 0.08), Vector2(-0.95, z1 + 0.08), 0.0, HIGH)
	full.call(Vector2(0.95, z1 + 0.08), Vector2(x1, z1 + 0.08), 0.0, HIGH)
	full.call(Vector2(-0.95, z1 + 0.08), Vector2(0.95, z1 + 0.08), 2.7, HIGH)
	full.call(Vector2(x0, z0 - 0.08), Vector2(-1.6, z0 - 0.08), 0.0, HIGH)
	full.call(Vector2(1.6, z0 - 0.08), Vector2(x1, z0 - 0.08), 0.0, HIGH)
	full.call(Vector2(-1.6, z0 - 0.08), Vector2(1.6, z0 - 0.08), 2.2, HIGH)
	var wests: Array = []
	for h: Array in holes().slice(2):
		wests.append(here(h[0]).y)
	var last := z1
	for z: float in wests:                                         # the glass side
		full.call(Vector2(x0 - 0.08, last), Vector2(x0 - 0.08, z + 2.6), 0.0, HIGH)
		full.call(Vector2(x0 - 0.08, z + 2.6), Vector2(x0 - 0.08, z - 2.6), 0.0, 0.45)
		full.call(Vector2(x0 - 0.08, z + 2.6), Vector2(x0 - 0.08, z - 2.6), 4.35, HIGH)
		pane(Vector3(x0 - 0.10, 2.4, z), Vector3(0.03, 3.9, 5.2), Color(0.76, 0.90, 0.96, 0.13))
		block(Vector3(x0 - 0.10, 2.4, z), Vector3(0.12, 3.9, 5.2))
		for e in 5:
			k.box(Vector3(x0 - 0.08, 0.45, z - 2.6 + e * 1.3), Vector3(0.09, 3.9, 0.07), Color(0.34, 0.38, 0.42), Kit.METAL, 0.01)
		k.box(Vector3(x0 - 0.08, 2.5, z), Vector3(0.08, 0.07, 5.2), Color(0.34, 0.38, 0.42), Kit.METAL, 0.01)
		last = z - 2.6
	full.call(Vector2(x0 - 0.08, last), Vector2(x0 - 0.08, z0), 0.0, HIGH)
	for a: Array in [[Vector2(x0, -7.6), Vector2(1.6, -7.6)], [Vector2(4.4, -7.6), Vector2(x1, -7.6)]]:          # between the entrance and the pools
		full.call(a[0], a[1], 0.0, 3.0, 0.14)
	k.box(Vector3((x0 + x1) * 0.5, 3.0, -7.6), Vector3(x1 - x0, 0.22, 0.22), Color(0.14, 0.42, 0.72), Kit.PAINT, 0.02)
	var blue := Color(0.16, 0.50, 0.76)
	for q: Array in [[Vector3(x1 - 0.005, 1.1, (z0 - 7.7) * 0.5), Vector3(0.012, 0.30, -7.7 - z0)], [Vector3((x1 + 1.7) * 0.5, 1.1, z0 + 0.005), Vector3(x1 - 1.7, 0.30, 0.012)], [Vector3((x0 - 1.7) * 0.5, 1.1, z0 + 0.005), Vector3(-1.7 - x0, 0.30, 0.012)]]:
		k.box(q[0], q[1], blue, Kit.GLAZE, 0.003)
		k.box(q[0] + Vector3.UP * 0.42, Vector3(q[1].x, 0.08, q[1].z), Color(0.52, 0.80, 0.86), Kit.GLAZE, 0.003)
	k.box(Vector3((x0 + x1) * 0.5, HIGH + 0.02, (z0 + z1) * 0.5), Vector3(x1 - x0 + 0.4, 0.12, z1 - z0 + 0.4), Color(0.80, 0.68, 0.50), Kit.WOOD, 0.01)
	block(Vector3((x0 + x1) * 0.5, HIGH + 0.1, (z0 + z1) * 0.5), Vector3(x1 - x0 + 0.4, 0.2, z1 - z0 + 0.4))
	for i in 9:
		var z := z1 - 2.0 - i * 4.0
		k.box(Vector3((x0 + x1) * 0.5, HIGH - 0.50, z), Vector3(x1 - x0, 0.52, 0.18), Color(0.70, 0.50, 0.30), Kit.WOOD, 0.02)
		if i % 2 == 1:
			for x: float in [-2.0, 7.2]:
				k.box(Vector3(x, HIGH - 0.58, z), Vector3(3.2, 0.06, 0.26), Color(1.0, 0.98, 0.92), Kit.GLOW, 0.01)
	for q: Array in [[Vector3(3.0, 4.6, -4.0), 1.0], [Vector3(7.2, 4.8, -14.0), 1.2], [Vector3(-1.6, 4.8, -16.0), 1.0], [Vector3(7.2, 4.8, -27.0), 1.2], [Vector3(-1.6, 4.6, -29.0), 1.0]]:
		lamp(q[0], q[1], 14.0, Color(1.0, 0.97, 0.90))
	for i in 9:                                                    # strips of soft plastic over the water, where you swim out
		k.box(Vector3(-1.42 + i * 0.355, 0.02, z0 - 0.08), Vector3(0.33, 2.2, 0.012), Color(0.80, 0.90, 0.94), Kit.GLAZE, 0.004)
	for s: float in [-1.0, 1.0]:                                    # the door: glass leaves, open
		k.box(Vector3(s * 0.98, -0.1, -0.12), Vector3(0.10, 2.8, 0.60), Color(0.34, 0.38, 0.42), Kit.METAL, 0.01)
		block(Vector3(s * 0.98, 1.3, -0.12), Vector3(0.10, 2.8, 0.60))
		pane(Vector3(s * 1.45, 1.3, 0.20), Vector3(0.86, 2.4, 0.03), Color(0.70, 0.86, 0.94, 0.35))
	k.box(Vector3(0, 2.80, 0.30), Vector3(5.4, 0.62, 0.10), Color(0.10, 0.46, 0.74), Kit.PAINT, 0.03)
	k.put(self)
	text("H2Ostróg  •  KRYTA PŁYWALNIA", Vector3(0, 3.11, 0.37), 0.0, 0.0050)
	text("BASENY  ↑", Vector3(3.0, 3.36, -7.40), 0.0, 0.0050, Color(0.12, 0.34, 0.62))
	text("BASEN NA DWORZE", Vector3(0, 2.55, z0 + 0.02), 0.0, 0.0046, Color(0.12, 0.34, 0.62))
	text("25 m", Vector3(x1 - 0.02, 2.4, -22.0), -PI * 0.5, 0.010, Color(0.14, 0.42, 0.72))


func _things() -> void:
	var k := Kit.new()
	k.box(Vector3(4.2, 0, -2.0), Vector3(3.4, 1.02, 0.7), Color(0.16, 0.50, 0.76), Kit.PAINT, 0.03)          # the desk
	k.box(Vector3(4.2, 1.02, -2.0), Vector3(3.6, 0.05, 0.85), Color(0.84, 0.70, 0.50), Kit.WOOD, 0.02)
	block(Vector3(4.2, 0.55, -2.0), Vector3(3.6, 1.1, 0.85))
	k.box(Vector3(5.2, 1.07, -2.0), Vector3(0.34, 0.26, 0.05), Color(0.12, 0.13, 0.15), Kit.PAINT, 0.01)
	for i in 5:                                                       # goggles and rubber ducks for sale
		k.ball(Vector3(2.9 + i * 0.22, 1.13, -1.85), Vector3(0.07, 0.06, 0.08), Color(0.98, 0.82, 0.12), Kit.GLAZE, 12)
		k.ball(Vector3(2.9 + i * 0.22, 1.22, -1.80), Vector3(0.045, 0.045, 0.045), Color(0.98, 0.82, 0.12), Kit.GLAZE, 12)
		k.ball(Vector3(2.9 + i * 0.22, 1.215, -1.75), Vector3(0.02, 0.012, 0.025), Color(0.95, 0.45, 0.10), Kit.GLAZE, 8)
	for i in 12:                                                      # lockers
		for j in 2:
			var c: Color = [Color(0.16, 0.50, 0.76), Color(0.96, 0.78, 0.20), Color(0.36, 0.68, 0.40)][i / 4]
			k.box(Vector3(-5.45, 0.08 + j * 0.92, -1.4 - i * 0.42), Vector3(0.48, 0.88, 0.39), c, Kit.PAINT, 0.015)
			k.ball(Vector3(-5.20, 0.55 + j * 0.92, -1.28 - i * 0.42), Vector3.ONE * 0.022, Color(0.85, 0.86, 0.88), Kit.METAL, 8)
	block(Vector3(-5.45, 0.95, -3.7), Vector3(0.52, 1.9, 5.1))
	k.box(Vector3(-3.6, 0.42, -3.0), Vector3(0.42, 0.05, 2.6), Color(0.84, 0.70, 0.50), Kit.WOOD, 0.015)
	for z: float in [-4.1, -1.9]:
		k.box(Vector3(-3.6, 0, z), Vector3(0.36, 0.42, 0.06), Color(0.55, 0.58, 0.60), Kit.METAL, 0.01)
	block(Vector3(-3.6, 0.24, -3.0), Vector3(0.44, 0.48, 2.6))
	k.box(Vector3(-4.6, 1.3, -7.50), Vector3(1.6, 1.1, 0.03), Color(0.12, 0.40, 0.66), Kit.PAINT, 0.01)          # the board
	for i in 4:                                                       # loungers by the glass, and rubber rings, swimming boards
		var z := -31.0 - i * 1.25
		if i < 3:
			k.box(Vector3(-4.7, 0.28, z), Vector3(1.5, 0.05, 0.6), Color(0.94, 0.94, 0.92), Kit.PAINT, 0.02)
			k.box(Vector3(-4.7, 0.33, z), Vector3(1.3, 0.02, 0.5), [Color(0.96, 0.80, 0.30), Color(0.36, 0.62, 0.84), Color(0.88, 0.40, 0.34)][i], Kit.CLOTH, 0.008)
			for x: float in [-5.3, -4.1]:
				k.box(Vector3(x, 0, z), Vector3(0.05, 0.28, 0.5), Color(0.94, 0.94, 0.92), Kit.PAINT, 0.01)
			block(Vector3(-4.7, 0.2, z), Vector3(1.5, 0.4, 0.6))
	for i in 7:
		k.box(Vector3(11.75, 0.35 + 0.0, -9.0 - i * 0.12), Vector3(0.05, 0.46, 0.30), [Color(0.96, 0.44, 0.16), Color(0.18, 0.58, 0.84), Color(0.98, 0.82, 0.16)][i % 3], Kit.SOFT, 0.02)
	k.put(self)
	text("SZAFKI", Vector3(-5.18, 2.05, -3.7), PI * 0.5, 0.0045, Color(0.12, 0.34, 0.62))
	text("KASA", Vector3(4.2, 0.72, -1.62), 0.0, 0.0050)
	text("H2Ostróg\nod 1 maja 2014", Vector3(-4.6, 2.05, -7.47), 0.0, 0.0034)


## The snow grotto: real snow, all year (true: there is one)
func _grotto() -> void:
	var k := Kit.new()
	var r := GROTTO
	var ice := Color(0.72, 0.86, 0.95)
	for q: Array in [[Vector2(r.position.x, r.position.y), Vector2(r.position.x, -5.75)], [Vector2(r.position.x, -4.45), Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y)]]:
		var m: Vector2 = (q[0] + q[1]) * 0.5
		var l: Vector2 = (q[1] - q[0]).abs()
		wall(k, Vector3(m.x, 0, m.y), Vector3(maxf(l.x, 0.22), 2.9, maxf(l.y, 0.22)), ice, Kit.GLAZE)
	k.box(Vector3(r.position.x, 2.2, -5.1), Vector3(0.22, 0.7, 1.3), ice, Kit.GLAZE, 0.02)
	k.box(Vector3(r.get_center().x, 2.9, r.get_center().y), Vector3(r.size.x + 0.2, 0.12, r.size.y + 0.2), ice, Kit.GLAZE, 0.02)
	block(Vector3(r.get_center().x, 2.95, r.get_center().y), Vector3(r.size.x + 0.2, 0.12, r.size.y + 0.2))
	var g := RandomNumberGenerator.new()
	g.seed = 5
	for i in 46:                                                      # snow lying about, icicles
		var p := Vector2(g.randf_range(r.position.x + 0.9, r.end.x - 0.1), g.randf_range(r.position.y + 0.2, r.end.y - 0.2))
		var far := minf(minf(p.x - r.position.x, r.end.x - p.x), minf(p.y - r.position.y, r.end.y - p.y))
		k.ball(Vector3(p.x, -0.03, p.y), Vector3(0.75, 0.10 + 0.35 * maxf(0.0, 0.8 - far), 0.7), Color(0.96, 0.98, 1.0), Kit.SOFT, 14)
	for i in 40:
		var p := Vector2(g.randf_range(r.position.x + 0.2, r.end.x - 0.1), g.randf_range(r.position.y + 0.1, r.end.y - 0.1))
		k.limb([Vector3(p.x, 2.9, p.y), Vector3(p.x, 2.9 - g.randf_range(0.15, 0.55), p.y)], [0.05, 0.004], Color(0.84, 0.94, 1.0), Kit.GLAZE, 7)
	k.ball(Vector3(10.9, 0.45, -6.6), Vector3(0.42, 0.40, 0.42), Color(0.97, 0.98, 1.0), Kit.SOFT, 20)          # a snowman lives here
	k.ball(Vector3(10.9, 1.02, -6.6), Vector3(0.30, 0.29, 0.30), Color(0.97, 0.98, 1.0), Kit.SOFT, 20)
	k.ball(Vector3(10.9, 1.44, -6.6), Vector3(0.20, 0.20, 0.20), Color(0.97, 0.98, 1.0), Kit.SOFT, 20)
	k.limb([Vector3(10.74, 1.44, -6.47), Vector3(10.56, 1.41, -6.32)], [0.03, 0.004], Color(0.95, 0.46, 0.10), Kit.SOFT, 8)
	for e: float in [-0.07, 0.07]:
		k.ball(Vector3(10.76 + e, 1.51, -6.46 + e), Vector3.ONE * 0.024, Color(0.06, 0.06, 0.07), Kit.GLAZE, 8)
	k.turn(Vector3(10.9, 1.58, -6.6), [[0.0001, 0.0], [0.24, 0.0], [0.24, 0.03], [0.15, 0.04], [0.15, 0.20], [0.0001, 0.20]], Color(0.88, 0.16, 0.14), Kit.CLOTH, 18)
	block(Vector3(10.9, 0.8, -6.6), Vector3(0.8, 1.6, 0.8))
	k.put(self)
	lamp(Vector3(9.4, 2.4, -5.1), 1.1, 5.0, Color(0.62, 0.82, 1.0))
	text("GROTA ŚNIEŻNA", Vector3(r.position.x - 0.13, 2.55, -5.1), -PI * 0.5, 0.0040, Color(0.12, 0.34, 0.62))
	var f := CPUParticles3D.new()
	f.amount = 70
	f.lifetime = 3.0
	f.preprocess = 3.0
	f.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	f.emission_box_extents = Vector3(2.1, 0.05, 2.0)
	f.direction = Vector3.DOWN
	f.spread = 14.0
	f.gravity = Vector3(0, -0.05, 0)
	f.initial_velocity_min = 0.5
	f.initial_velocity_max = 0.9
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.03, 0.03)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.90, 0.93, 1.0, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = m
	f.mesh = mesh
	f.position = Vector3(9.4, 2.75, -5.1)
	f.visibility_range_end = 30.0
	add_child(f)


# ------------------------------------------------------------------ the slide
## Its line in the town's own metres (lido.gd curve("tube"))
func tube_points() -> Array:
	return TUBE.map(func(p: Vector3) -> Vector3:
		var q := world(p.x, p.z)
		return Vector3(q.x, p.y, q.y))


func _tube() -> void:
	var k := Kit.new()
	var steel := Color(0.72, 0.74, 0.76)
	var top := Vector3(-3.4, 4.40, -8.75)
	for x: float in [-4.6, -2.3]:
		for z: float in [-9.25, -7.95]:
			k.tube([Vector3(x, 0, z), Vector3(x, top.y, z)], 0.06, steel, Kit.METAL, 10)
			k.tube([Vector3(x, top.y, z), Vector3(x, top.y + 1.05, z)], 0.03, steel, Kit.METAL, 8)
	k.box(Vector3(-3.45, top.y - 0.1, -8.6), Vector3(2.5, 0.10, 1.5), Color(0.30, 0.52, 0.72), Kit.METAL, 0.02)
	for h: float in [0.55, 1.05]:
		k.tube([Vector3(-4.6, top.y + h, -9.25), Vector3(-4.6, top.y + h, -7.95), Vector3(-2.3, top.y + h, -7.95), Vector3(-2.3, top.y + h, -9.25)], 0.022, steel, Kit.METAL, 7)
	for i in 20:                                                     # up along the wall
		k.box(Vector3(-2.15 + i * 0.17, 0.2 + (19 - i) * 0.22, -8.2), Vector3(0.24, 0.05, 0.78), Color(0.55, 0.60, 0.64), Kit.METAL, 0.01)
	for z: float in [-8.58, -7.82]:
		k.tube([Vector3(1.15, 0.2, z), Vector3(-2.2, 4.40, z)], 0.035, steel, Kit.METAL, 8)
		k.tube([Vector3(1.15, 1.1, z), Vector3(-2.2, 5.35, z)], 0.022, steel, Kit.METAL, 8)
	block(Vector3(-3.45, 1.2, -8.55), Vector3(2.5, 2.4, 1.5))
	block(Vector3(-1.1, 1.2, -8.2), Vector3(2.4, 2.4, 0.8))
	k.put(self)
	text("ZJEŻDŻALNIA", Vector3(-3.45, 2.0, -9.32), PI, 0.0044, Color(0.12, 0.34, 0.62))


## Out in the open: a deck with a fence of glass, steam when it's cold
func _open_air() -> void:
	var k := Kit.new()
	var r := OUTSIDE
	var dark := Color(0.30, 0.34, 0.38)
	for q: Array in [[Vector2(r.position.x, -37.0), r.position], [r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), Vector2(r.end.x, -37.0)]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var n := int(a.distance_to(b) / 1.7)
		for i in n + 1:
			var p := a.lerp(b, float(i) / n)
			k.box(Vector3(p.x, -0.3, p.y), Vector3(0.07, 1.75, 0.07), dark, Kit.METAL, 0.01)
		var m := (a + b) * 0.5
		var l := (b - a).abs()
		pane(Vector3(m.x, 0.72, m.y), Vector3(maxf(l.x, 0.02), 1.3, maxf(l.y, 0.02)), Color(0.72, 0.88, 0.95, 0.22))
		k.box(Vector3(m.x, 1.40, m.y), Vector3(maxf(l.x, 0.09), 0.05, maxf(l.y, 0.09)), dark, Kit.METAL, 0.01)
		k.box(Vector3(m.x, -0.42, m.y), Vector3(maxf(l.x, 0.16), 0.42, maxf(l.y, 0.16)), Color(0.72, 0.73, 0.73), Kit.PAINT, 0.01)
		block(Vector3(m.x, 1.2, m.y), Vector3(maxf(l.x, 0.14), 3.0, maxf(l.y, 0.14)))
	for x: float in [-4.2, 4.4]:                                       # lamps, and a hook with a towel
		k.tube([Vector3(x, 0, -47.6), Vector3(x, 2.6, -47.6)], 0.045, dark, Kit.METAL, 10)
		k.ball(Vector3(x, 2.7, -47.6), Vector3.ONE * 0.16, Color(1.0, 0.94, 0.80), Kit.GLOW, 14)
	k.put(self)
	lamp(Vector3(0, 2.6, -46.0), 1.2, 10.0, Color(1.0, 0.86, 0.62))
	for q: Array in [[Vector3(0.1, W - Y, -42.5), Vector3(3.2, 0.05, 3.9), 26]]:
		var p := CPUParticles3D.new()
		p.amount = q[2]
		p.lifetime = 4.5
		p.preprocess = 4.0
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = q[1]
		p.direction = Vector3.UP
		p.spread = 18.0
		p.gravity = Vector3(0.05, 0.05, 0.0)
		p.initial_velocity_min = 0.25
		p.initial_velocity_max = 0.5
		p.scale_amount_min = 0.8
		p.scale_amount_max = 1.7
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.0))
		g.set_color(1, Color(1, 1, 1, 0.0))
		g.add_point(0.35, Color(1, 1, 1, 0.20))
		p.color_ramp = g
		var mesh := QuadMesh.new()
		mesh.size = Vector2(1.6, 1.6)
		mesh.material = _mist()
		p.mesh = mesh
		p.position = q[0]
		p.visibility_range_end = 90.0
		add_child(p)
		_steam.append(p)
	season("summer")


static func _mist() -> StandardMaterial3D:
	var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
			im.set_pixel(x, y, Color(1, 1, 1, pow(clampf(1.0 - d, 0.0, 1.0), 1.6)))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	return m


func season(s: String) -> void:
	for p: CPUParticles3D in _steam:
		p.visible = s != "summer"
		p.emitting = p.visible


# ------------------------------------------------------------------ what you do here
func offer(p: Vector3) -> Array:
	var q := here(Vector2(p.x, p.z))
	if not (ROOM.grow(0.2).has_point(q) or OUTSIDE.has_point(q)):
		return []
	if OUTSIDE.has_point(q) and not wet(p):
		return ["aqua:back", "Go back in where it's warm", "Wróć tam, gdzie ciepło"]
	if wet(p):
		return []
	if q.distance_to(Vector2(1.7, -8.4)) < 1.3:
		return ["aqua:tube", "Go up to the slide", "Wejdź na zjeżdżalnię"]
	if GROTTO.has_point(q):
		return ["aqua:snow", "Make a snowball", "Ulep śnieżkę"]
	return super(p)


func use(id: String) -> void:
	match id:
		"tube": town.lido.game("slide", 5)
		"back":
			var o := at(0.0, 0.05, -29.0 + 0.9)
			town.walker.place(o, 0.0 + rotation.y)
		"snow": _snowball()
		_: super(id)


## Snow in July: it flies, and bursts on the wall
func _snowball() -> void:
	if snow_t > 0.0:
		return
	snow_t = 0.9
	Sfx.near("step_snow")
	town.walker.hands.work("Give it", 0.5)
	var k := Kit.new()
	k.ball(Vector3.ZERO, Vector3.ONE * 0.055, Color(0.97, 0.98, 1.0), Kit.SOFT, 12)
	var mi: MeshInstance3D = k.put(town)
	var cam: Camera3D = town.walker.cam
	var from := cam.global_position - cam.global_basis.z * 0.5 - Vector3.UP * 0.12
	var dir := -cam.global_basis.z
	var r := PhysicsRayQueryParameters3D.create(from, from + dir * 12.0, 1)
	r.exclude = [town.walker.get_rid()]
	var hit := town.get_world_3d().direct_space_state.intersect_ray(r)
	var to: Vector3 = hit["position"] if not hit.is_empty() else from + dir * 12.0
	mi.global_position = from
	var t := create_tween()
	t.tween_property(mi, "global_position", to, maxf(0.08, from.distance_to(to) / 11.0))
	t.tween_callback(func() -> void:
		Sfx.at("step_snow", to)
		mi.queue_free()
		town.lido.splash(to, 0.4, false))
	if not _said.has("snow"):
		_said["snow"] = true
		town.hud.tell("Real snow! In here it's winter all year round.", "Prawdziwy śnieg! Tutaj zima trwa cały rok.")


func talk(_who: String) -> void:
	var s := int(town.life.stars.get("beata", 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	town.hud.ask(["Diving for rings", "Nurkowanie po krążki"], ["I've lost my rings again: they're at the bottom! Will you fetch them? Take a deep breath first.", "Znowu zgubiłam krążki, leżą na dnie! Przyniesiesz je? Tylko najpierw głęboki oddech."], [
		[mark.call(1) + "Five rings, all the time you like", mark.call(1) + "Pięć krążków, bez pośpiechu", game.bind("dive", 1)], [mark.call(2) + "Seven rings in a minute and a half", mark.call(2) + "Siedem krążków w półtorej minuty", game.bind("dive", 2)],
		[mark.call(3) + "In the colours of the rainbow", mark.call(3) + "W kolejności barw tęczy", game.bind("dive", 3)]])


func game(which: String, level := 1) -> void:
	var id := which + str(level)
	if not town.life.told.has("how_" + id) and not town.life.told.has("how_all"):
		town.hud.how(id, game.bind(which, level))
		return
	var g: Control = load("res://scripts/%s_game.gd" % which).new()
	g.level = level
	town.hud.play(g, true)


func _process(dt: float) -> void:
	snow_t = maxf(0.0, snow_t - dt)
	if not near_you():
		return
	var p: Vector3 = town.walker.global_position
	if not wet(p) or town.hud.paused():
		return
	var q := here(Vector2(p.x, p.z))
	if (POOLS["hot"][0] as Rect2).has_point(q) and not _said.has("hot"):
		_said["hot"] = true
		town.hud.tell("The bubbles tickle! 34 degrees, like a warm bath.", "Bąbelki łaskoczą! 34 stopnie, jak w ciepłej kąpieli.")
	if q.y < -37.4 and _said.get("sky", -1) != town.life.day:
		_said["sky"] = town.life.day
		if town.season == "winter":
			town.hud.tell("Snow on your nose, and the water's as warm as in a bath!", "Śnieg na nosie, a woda ciepła jak w wannie!")
		else:
			town.hud.tell("Under the open sky! You swam out all by yourself.", "Nad głową niebo! Tędy wypływa się z hali na dwór.")
