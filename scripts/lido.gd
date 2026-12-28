extends Node3D
## The pools at H2Ostróg, the Summer Zone (/root/Town/Lido; asked): behind the hall north of the Oder. Its outline comes from OpenStreetMap, what's in it and how it looks from the pages and photographs of the town and of OSiR:
## the big pool with its metal ring, jets, lily pads and two lanes at the north end, the pool with the red mushroom, the paddling pool, the water castle, four slides (green with four lanes, yellow Kamikaze, blue Duo Racer, red Boomerang).
## Sizes in between are read off the photographs. The surfing wave is made up. No logos.
##   prepare(town) flattens the ground before it's built; swim(): what the water does with you; offer/use/talk

const Kit := preload("res://scripts/kit.gd")
const Made := preload("res://scripts/data/made.gd")
const Words := preload("res://scripts/data/words.gd")
const Y := 3.90                        # the paving
const W := 3.80                        # the water
## [where, how deep]
const POOLS := {"big": [Rect2(-47, -667, 25, 19), 1.40], "lanes": [Rect2(-47, -672, 25, 5), 1.90], "rec": [Rect2(-64, -664, 13, 20), 1.35], "kids": [Rect2(-66, -681, 12, 9), 0.36]}
const FLAT := [Vector2(-14, -738), Vector2(-84, -738), Vector2(-84, -696), Vector2(-75, -668), Vector2(-70, -640), Vector2(-52, -629), Vector2(-4, -629), Vector2(-4, -656), Vector2(-17.4, -656), Vector2(-17.4, -697), Vector2(-14, -700)]
const DECKS := [Rect2(-70, -684, 52.7, 43), Rect2(-84, -705, 23.5, 21), Rect2(-29.5, -706, 12.2, 22), Rect2(-31, -722, 14, 16), Rect2(-72, -738, 56, 16)]
const TERRACE := Rect2(-17.3, -655.4, 13.0, 26.4)
const FENCED := [Rect2(-60.5, -704, 31, 21), Rect2(-78, -720, 47, 14)]      # the slides: nobody walks about under them
const TOWER := Vector2(-26.4, -690.0)
const TOWER2 := Vector2(-33.6, -713.0)
const FOOT := Vector2(-22.6, -689.0)           # where you go up: the three slides, and the Boomerang
const FOOT2 := Vector2(-28.4, -713.0)
const CASTLE := Vector2(-73.0, -691.0)
const WAVE := Vector2(-52.0, -731.0)
const KIOSK := Vector2(-9.0, -650.5)
const PADS_Z := -651.5
const PADS := 10
## Each slide: where it goes, half its width, its colour, lanes
const SLIDES := {
	"green": [[Vector3(-29, 9.4, -685.6), Vector3(-31.5, 9.3, -685.6), Vector3(-36, 7.4, -685.6), Vector3(-40, 6.9, -685.6), Vector3(-44.5, 4.9, -685.6), Vector3(-49, 4.35, -685.6), Vector3(-59, 4.2, -685.6)], 1.7, Color(0.22, 0.68, 0.14), 4],
	"yellow": [[Vector3(-29, 13.3, -690.0), Vector3(-31.4, 13.2, -690.0), Vector3(-34, 11.6, -690.0), Vector3(-40.4, 5.2, -690.0), Vector3(-43.5, 4.35, -690.0), Vector3(-48, 4.2, -690.0), Vector3(-59.6, 4.2, -690.0)], 0.55, Color(0.98, 0.80, 0.08), 1],
	"blue": [[Vector3(-29, 11.6, -694.4), Vector3(-32, 11.5, -694.4), Vector3(-39, 11.0, -694.2), Vector3(-45, 10.3, -696.2), Vector3(-46.6, 9.7, -699.6), Vector3(-43.6, 9.1, -702.4), Vector3(-38.6, 8.5, -701.8), Vector3(-36.2, 8.0, -698.6), Vector3(-38.6, 7.45, -695.8),
		Vector3(-43.5, 6.9, -696.2), Vector3(-49.5, 6.2, -699.4), Vector3(-54.0, 5.6, -699.4), Vector3(-55.6, 5.15, -696.6), Vector3(-53.0, 4.75, -694.2), Vector3(-49.0, 4.45, -694.6), Vector3(-46.4, 4.3, -697.6), Vector3(-48.6, 4.2, -701.4), Vector3(-53.0, 4.2, -702.4), Vector3(-59.6, 4.2, -702.4)], 1.15, Color(0.07, 0.30, 0.82), 2],
	"red": [[Vector3(-36.2, 17.6, -710.6), Vector3(-38.5, 17.5, -710.0), Vector3(-43.5, 17.0, -709.0), Vector3(-47.6, 16.6, -711.0), Vector3(-48.4, 16.2, -714.6), Vector3(-45.4, 15.8, -717.6), Vector3(-41.0, 15.4, -716.8), Vector3(-39.8, 14.9, -713.9), Vector3(-43.0, 14.1, -712.6),
		Vector3(-49.0, 12.6, -712.6), Vector3(-54.5, 7.6, -712.6), Vector3(-58.5, 5.0, -712.6), Vector3(-62.5, 4.3, -712.6), Vector3(-66.5, 5.0, -712.6), Vector3(-70.0, 7.4, -712.6), Vector3(-72.4, 10.6, -712.6), Vector3(-73.6, 14.0, -712.6)], 1.30, Color(0.90, 0.16, 0.08), 1],
}
var town: Node3D
var blocks: Array = []
var curves := {}
var pads: Array = []                   # [the body, where it lies, how long you've stood on it, how deep it's sunk]
var task := 0                          # the lily pads: which level, or 0
var clock := 0.0
var far := 0                           # how many pads you've got to
var _bathers: Array = []
var _bucket: Node3D
var _bucket_t := 0.0
var _pour: CPUParticles3D
var _edge := 0.0
var _was_wet := false
var _palms: MeshInstance3D
var _stroke := 0.0
var _told_run := 0.0
var _t := 0.0


# ------------------------------------------------------------------ before the ground is made
## The place is levelled, and dug out where the pools are; the pictures of the ground say "paved", so that no grass grows through
static func prepare(t: Node3D) -> void:
	var poly := PackedVector2Array(FLAT)
	for j in range(int((-752.0 + t.half) / t.cell), int((-612.0 + t.half) / t.cell)):
		for i in range(int((-100.0 + t.half) / t.cell), int((8.0 + t.half) / t.cell)):
			var p := Vector2(i * t.cell - t.half, j * t.cell - t.half)
			var k: int = j * t.n + i
			if Geometry2D.is_point_in_polygon(p, poly):
				t.hgt[k] = Y - 0.04
				for q: Array in POOLS.values():
					if (q[0] as Rect2).grow(1.4).has_point(p):
						t.hgt[k] = Y - 2.7
			else:
				var d := 1e9
				for e in poly.size():
					d = minf(d, Geometry2D.get_closest_point_to_segment(p, poly[e], poly[(e + 1) % poly.size()]).distance_to(p))
				if d < 7.0 and p.x < -4.5:
					t.hgt[k] = lerpf(Y - 0.04, t.hgt[k], smoothstep(0.0, 7.0, d))
	for what: String in ["trees", "cars", "lamps"]:                  # (nothing from the older map stands about in there)
		if t.head.get(what) is Array:
			t.head[what] = (t.head[what] as Array).filter(func(q: Array) -> bool: return not Geometry2D.is_point_in_polygon(Vector2(q[0], q[1]), poly))
	for i in 3:
		var im: Image = t._pics[i]
		var s: float = im.get_width() / (float(t.half) * 2.0)
		for r: Rect2 in DECKS + [TERRACE] + FENCED:
			for y in range(int((r.position.y + t.half) * s), int((r.end.y + t.half) * s) + 1):
				for x in range(int((r.position.x + t.half) * s), int((r.end.x + t.half) * s) + 1):
					var c := im.get_pixel(x, y)
					im.set_pixel(x, y, Color(0, 1 if i == 0 else 0, 0, c.a))


## Your feet: the paving, or the bottom of a pool; -999 when that isn't here
func floor_in(x: float, z: float) -> float:
	if x < -84.0 or x > -4.0 or z < -738.0 or z > -629.0:
		return -999.0
	var p := Vector2(x, z)
	for q: Array in POOLS.values():
		if (q[0] as Rect2).has_point(p):
			return Y - float(q[1])
	for r: Rect2 in DECKS + [TERRACE]:
		if r.has_point(p):
			return Y
	return -999.0


func inside(p: Vector3) -> bool:
	return Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), PackedVector2Array(FLAT))


func ground(x: float, z: float) -> Vector3:
	return Vector3(x, town.floor_at(x, z), z)


var _paved: Array[ShaderMaterial] = []
func season(s: String) -> void:                        # snow on the paving, and nobody's palm trees out in it
	for m in _paved:
		m.set_shader_parameter("snow", 1.0 if s == "winter" else 0.0)
	if _palms:
		_palms.visible = s in ["summer", "autumn"]


static func _mat(which: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Made.shader(which)
	if which in ["paving", "chute", "concrete", "wave"]:
		m.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
	return m


static func _shine(c: Color, rough := 0.2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


# ------------------------------------------------------------------ building it
func build() -> void:
	_pools()
	_slides()
	_fences()
	_castle()
	_things()
	_wave()
	_pads()
	_bathe()


func _body(boxes: Array) -> StaticBody3D:
	var b := StaticBody3D.new()
	for q: Array in boxes:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		b.add_child(c)
	add_child(b)
	return b


func _slab(st: SurfaceTool, r: Rect2, top: float, thick: float) -> void:
	var a := Vector3(r.position.x, top, r.position.y)
	var b := Vector3(r.end.x, top, r.end.y)
	var quad := func(n: Vector3, p: Array) -> void:
		for i: int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(n)
			st.add_vertex(p[i])
	quad.call(Vector3.UP, [a, Vector3(b.x, top, a.z), b, Vector3(a.x, top, b.z)])
	var d := Vector3.DOWN * thick
	quad.call(Vector3.FORWARD, [Vector3(b.x, top, a.z), a, a + d, Vector3(b.x, top, a.z) + d])
	quad.call(Vector3.BACK, [Vector3(a.x, top, b.z), b, b + d, Vector3(a.x, top, b.z) + d])
	quad.call(Vector3.LEFT, [a, Vector3(a.x, top, b.z), Vector3(a.x, top, b.z) + d, a + d])
	quad.call(Vector3.RIGHT, [b, Vector3(b.x, top, a.z), Vector3(b.x, top, a.z) + d, b + d])


func _pools() -> void:
	var st := SurfaceTool.new()                                   # the paving, with holes where the pools are
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var boxes: Array = []
	var holes: Array = POOLS.values().map(func(q: Array) -> Rect2: return q[0])
	for r: Rect2 in DECKS:
		var xs: Array = [r.position.x, r.end.x]
		var zs: Array = [r.position.y, r.end.y]
		for h: Rect2 in holes:
			if h.intersects(r):
				xs.append_array([h.position.x, h.end.x])
				zs.append_array([h.position.y, h.end.y])
		xs.sort()
		zs.sort()
		for i in xs.size() - 1:
			for j in zs.size() - 1:
				var q := Rect2(xs[i], zs[j], xs[i + 1] - xs[i], zs[j + 1] - zs[j])
				if q.size.x < 0.01 or q.size.y < 0.01 or holes.any(func(h: Rect2) -> bool: return h.has_point(q.get_center())):
					continue
				_slab(st, q, Y, 0.30)
				boxes.append([Vector3(q.get_center().x, Y - 0.2, q.get_center().y), Vector3(q.size.x, 0.4, q.size.y)])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	_paved.append(_mat("paving"))
	mi.material_override = _paved[0]
	add_child(mi)
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_slab(st, TERRACE, Y, 0.3)
	boxes.append([Vector3(TERRACE.get_center().x, Y - 0.2, TERRACE.get_center().y), Vector3(TERRACE.size.x, 0.4, TERRACE.size.y)])
	mi = MeshInstance3D.new()
	mi.mesh = st.commit()
	var grey := _mat("paving")
	grey.set_shader_parameter("c", Vector3(0.40, 0.41, 0.43))
	grey.set_shader_parameter("size", Vector2(0.4, 0.2))
	mi.material_override = grey
	_paved.append(grey)
	add_child(mi)
	st = SurfaceTool.new()                                        # the basins
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wt := SurfaceTool.new()
	wt.begin(Mesh.PRIMITIVE_TRIANGLES)
	var k := Kit.new()
	for id: String in POOLS:
		var r: Rect2 = POOLS[id][0]
		var bottom: float = Y - float(POOLS[id][1])
		var a := Vector3(r.position.x, bottom, r.position.y)
		var b := Vector3(r.end.x, bottom, r.end.y)
		var up := Vector3.UP * (Y - bottom)
		var quad := func(to: SurfaceTool, n: Vector3, p: Array) -> void:
			for i: int in [0, 1, 2, 0, 2, 3]:
				to.set_normal(n)
				to.add_vertex(p[i])
		quad.call(st, Vector3.UP, [a, Vector3(b.x, bottom, a.z), b, Vector3(a.x, bottom, b.z)])
		boxes.append([Vector3(r.get_center().x, bottom - 0.25, r.get_center().y), Vector3(r.size.x + 0.8, 0.5, r.size.y + 0.8)])
		quad.call(wt, Vector3.UP, [Vector3(a.x, W, a.z), Vector3(b.x, W, a.z), Vector3(b.x, W, b.z), Vector3(a.x, W, b.z)])
		for q: Array in [[Vector3.BACK, a, Vector3(b.x, bottom, a.z), id != "big"], [Vector3.FORWARD, Vector3(a.x, bottom, b.z), b, id != "lanes"], [Vector3.RIGHT, a, Vector3(a.x, bottom, b.z), true], [Vector3.LEFT, Vector3(b.x, bottom, a.z), b, true]]:
			if q[3]:
				quad.call(st, q[0], [q[1], q[2], q[2] + up, q[1] + up])
				var m: Vector3 = (q[1] + q[2]) * 0.5 + up * 0.5 - q[0] * 0.25
				boxes.append([m - Vector3.UP * 0.02, (q[2] - q[1]).abs() + Vector3(0.5 * absf(q[0].x), up.y - 0.04, 0.5 * absf(q[0].z))])
			elif id == "lanes":                                    # (a step down into the deeper lanes)
				var e: Array = [Vector3(a.x, bottom, b.z), b, b + Vector3.UP * 0.5, Vector3(a.x, bottom + 0.5, b.z)]
				quad.call(st, Vector3.FORWARD, e)
		for e: Array in [[Vector3(a.x, Y, a.z), Vector3(b.x, Y, a.z), id != "big"], [Vector3(a.x, Y, b.z), Vector3(b.x, Y, b.z), id != "lanes"], [Vector3(a.x, Y, a.z), Vector3(a.x, Y, b.z), true], [Vector3(b.x, Y, a.z), Vector3(b.x, Y, b.z), true]]:
			if e[2]:                                               # a pale rim
				var mid: Vector3 = (e[0] + e[1]) * 0.5
				var l: Vector3 = (e[1] - e[0]).abs()
				k.box(mid - Vector3.UP * 0.05, Vector3(maxf(l.x, 0.26), 0.062, maxf(l.z, 0.26)), Color(0.86, 0.87, 0.88), Kit.PAINT, 0.012)
	mi = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat("pooltile")
	add_child(mi)
	mi = MeshInstance3D.new()
	mi.mesh = wt.commit()
	mi.material_override = _mat("poolwater")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var steel := Color(0.74, 0.76, 0.78)
	k.turn(Vector3(-36.5, Y - 1.4, -659.5), [[2.35, 0.0], [2.35, 1.62], [2.40, 1.66], [2.22, 1.66], [2.25, 1.60], [2.25, 0.0]], steel, Kit.METAL, 40)          # the ring with waves in it
	boxes.append([Vector3(-36.5, Y - 0.6, -659.5), Vector3(4.3, 1.7, 4.3)])
	for z: float in [-666.9, -669.5]:                               # the lanes: ropes of red and white floats
		for i in 48:
			k.ball(Vector3(-46.6 + i * 0.515, W + 0.01, z), Vector3(0.17, 0.065, 0.065), Color(0.88, 0.14, 0.12) if i / 4 % 2 == 0 else Color(0.95, 0.95, 0.93), Kit.GLAZE, 9)
	for e: Array in [[Vector2(-22, -664), 0.0], [Vector2(-22, -655), 0.0], [Vector2(-47, -655), PI], [Vector2(-47, -669.5), PI], [Vector2(-51, -650), 0.0], [Vector2(-64, -658), PI]]:          # ladders
		var d := Vector3(cos(e[1]), 0, 0)
		for s: float in [-0.28, 0.28]:
			var o := Vector3(e[0].x, Y, e[0].y + s)
			k.tube([o - d * 0.10 + Vector3.DOWN * 0.9, o - d * 0.10 + Vector3.UP * 0.55, o + Vector3.UP * 0.82 + d * 0.12, o + d * 0.45 + Vector3.UP * 0.70, o + d * 0.52], 0.022, steel, Kit.METAL, 10)
	for i in 5:                                                    # jets along the east side
		var o := Vector3(-22.0, Y, -664.0 + i * 2.2 + (1.4 if i > 0 else -1.0))
		k.tube([o + Vector3(0.12, 0, 0), o + Vector3(0.10, 0.75, 0), o + Vector3(-0.15, 0.90, 0), o + Vector3(-0.42, 0.72, 0)], [0.045, 0.045, 0.045, 0.06], steel, Kit.METAL, 11)
		_jet(o + Vector3(-0.44, 0.66, 0), Vector3(-1, -0.4, 0), 2.6, 16)
	_jet(Vector3(-28.5, W, -663.0), Vector3.UP, 3.6, 24)              # bubbling up in the middle
	_jet(Vector3(-43.0, W, -661.0), Vector3.UP, 3.2, 24)
	k.turn(Vector3(-57.5, Y - 1.35, -648.5), [[0.16, 0.0], [0.14, 2.9], [1.5, 2.95], [1.35, 3.15], [0.7, 3.32], [0.12, 3.40], [0.0001, 3.42]], Color(0.85, 0.13, 0.10), Kit.GLAZE, 34)          # the red mushroom, and its curtain of water
	boxes.append([Vector3(-57.5, Y, -648.5), Vector3(0.4, 2.8, 0.4)])
	var fall := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 1.45
	cy.bottom_radius = 1.60
	cy.height = 1.65
	cy.cap_top = false
	cy.cap_bottom = false
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.85, 0.94, 1.0, 0.30)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.cull_mode = BaseMaterial3D.CULL_DISABLED
	wm.roughness = 0.1
	cy.material = wm
	fall.mesh = cy
	fall.position = Vector3(-57.5, W + 0.80, -648.5)
	add_child(fall)
	for z: float in [-661.0, -655.5]:                               # the red net over the water, between posts
		for x: float in [-60.5, -54.5]:
			k.tube([Vector3(x, Y - 1.3, z), Vector3(x, Y + 1.5, z)], 0.055, steel, Kit.METAL, 10)
			boxes.append([Vector3(x, Y, z), Vector3(0.12, 2.8, 0.12)])
	for i in 9:
		var a := i / 8.0
		var sag := func(u: float, v: float) -> Vector3: return Vector3(lerpf(-60.5, -54.5, u), Y + 1.42 - 0.55 * sin(PI * u) * (0.6 + 0.4 * sin(PI * v)), lerpf(-661.0, -655.5, v))
		var one: Array = []
		var two: Array = []
		for j in 9:
			one.append(sag.call(a, j / 8.0))
			two.append(sag.call(j / 8.0, a))
		k.tube(one, 0.014, Color(0.86, 0.13, 0.12), Kit.CLOTH, 6)
		k.tube(two, 0.014, Color(0.86, 0.13, 0.12), Kit.CLOTH, 6)
	for q: Array in [[Vector2(-63.0, -678.5), Color(0.98, 0.66, 0.10)], [Vector2(-57.0, -678.5), Color(0.98, 0.84, 0.14)]]:          # in the paddling pool: a flower and a bee that rain
		var o := Vector3(q[0].x, Y - 0.36, q[0].y)
		k.tube([o, o + Vector3(0.05, 1.5, 0), o + Vector3(0, 3.1, 0)], 0.07, Color(0.28, 0.66, 0.20) if q[1].g < 0.7 else q[1], Kit.GLAZE, 12)
		boxes.append([o + Vector3.UP * 1.5, Vector3(0.2, 3.0, 0.2)])
		for i in 5:
			var a := TAU * i / 5.0
			k.ball(o + Vector3(cos(a) * 0.55, 3.15, sin(a) * 0.55), Vector3(0.44, 0.05, 0.44), q[1] if i % 2 == 0 or q[1].g < 0.7 else Color(0.18, 0.24, 0.62), Kit.GLAZE, 16)
			_jet(o + Vector3(cos(a) * 0.9, 3.05, sin(a) * 0.9), Vector3(cos(a) * 0.3, -0.2, sin(a) * 0.3), 0.6, 7)
	k.put(self)
	_body(boxes)
	for id: String in POOLS:
		_shut(POOLS[id][0])


func _shut(r: Rect2) -> void:
	for i in int(ceilf(r.size.x / 1.4)) + 1:
		for j in int(ceilf(r.size.y / 1.4)) + 1:
			blocks.append([minf(r.position.x + i * 1.4, r.end.x), minf(r.position.y + j * 1.4, r.end.y), 0.5])


func _jet(at: Vector3, dir: Vector3, speed: float, n: int) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = 0.8
	p.preprocess = 0.8
	p.direction = dir.normalized()
	p.spread = 9.0
	p.initial_velocity_min = speed * 0.85
	p.initial_velocity_max = speed * 1.1
	p.gravity = Vector3(0, -9.0, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.5
	p.mesh = _drop()
	p.visibility_range_end = 60.0
	p.position = at
	add_child(p)
	return p


static var _drop_mesh: Mesh
static func _drop() -> Mesh:
	if _drop_mesh == null:
		var s := SphereMesh.new()
		s.radius = 0.045
		s.height = 0.09
		s.radial_segments = 6
		s.rings = 3
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.88, 0.95, 1.0, 0.75)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.1
		s.material = m
		_drop_mesh = s
	return _drop_mesh


## Something falls in
func splash(at: Vector3, big := 1.0, water := true) -> void:          # (water false: snow, or a puddle: just where it says)
	if water:
		Sfx.at("splash", at)
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = int(34 * big)
	p.lifetime = 0.9
	p.direction = Vector3.UP
	p.spread = 48.0
	p.initial_velocity_min = 1.4
	p.initial_velocity_max = 4.2 * sqrt(big)
	p.gravity = Vector3(0, -9.8, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.35
	p.mesh = _drop()
	add_child(p)
	p.global_position = Vector3(at.x, W + 0.05, at.z) if water else at
	p.emitting = true
	get_tree().create_timer(1.6).timeout.connect(p.queue_free)


# ------------------------------------------------------------------ the slides
func curve(id: String) -> Curve3D:
	if not curves.has(id):
		var c := Curve3D.new()
		c.bake_interval = 0.4
		var p: Array = SLIDES[id][0] if id != "tube" else town.aqua.tube_points()
		for i in p.size():
			var t: Vector3 = ((p[mini(p.size() - 1, i + 1)] as Vector3) - (p[maxi(0, i - 1)] as Vector3)) / 6.0
			c.add_point(p[i], -t, t)
		curves[id] = c
	return curves[id]


## Where you are, so far along: x to the side, y up, z backwards
func along(id: String, s: float) -> Transform3D:
	var c := curve(id)
	var l := c.get_baked_length()
	s = clampf(s, 0.0, l)
	var a := c.sample_baked(maxf(0.0, s - 0.35), true)
	var b := c.sample_baked(minf(l, s + 0.35), true)
	var d := (b - a).normalized()
	var side := d.cross(Vector3.UP).normalized()
	return Transform3D(Basis(side, side.cross(d), -d), c.sample_baked(s, true))


func _slides() -> void:                    # (after aqua.gd: town.gd)
	var steel := Color(0.62, 0.64, 0.66)
	var k := Kit.new()
	for id: String in SLIDES.keys() + ["tube"]:                        # (the last one's indoors: aqua.gd)
		var q: Array = SLIDES[id] if id != "tube" else [[], 0.62, Color(0.96, 0.46, 0.10), 1]
		var half: float = q[1]
		var high: float = {"red": 0.95, "tube": 0.70}.get(id, 0.55)
		var prof: Array = [Vector2(-half - 0.10, high - 0.03), Vector2(-half - 0.05, high), Vector2(-half, high - 0.03), Vector2(-half * 0.98, high * 0.35), Vector2(-half + 0.22, 0.03)]
		var lanes: int = q[3]
		for i in range(1, lanes):
			var x := -half + 2.0 * half * i / lanes
			prof.append_array([Vector2(x - 0.12, 0.0), Vector2(x - 0.03, 0.20), Vector2(x + 0.03, 0.20), Vector2(x + 0.12, 0.0)])
		for i in range(4, -1, -1):
			prof.append(Vector2(-prof[i].x, prof[i].y))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var l := curve(id).get_baked_length()
		var n := int(l / 0.55)
		for i in n:
			var a := along(id, l * i / n)
			var b := along(id, l * (i + 1) / n)
			for j in prof.size() - 1:
				var v := [a * Vector3(prof[j].x, prof[j].y, 0), a * Vector3(prof[j + 1].x, prof[j + 1].y, 0), b * Vector3(prof[j + 1].x, prof[j + 1].y, 0), b * Vector3(prof[j].x, prof[j].y, 0)]
				var uv := [Vector2(prof[j].x, l * i / n), Vector2(prof[j + 1].x, l * i / n), Vector2(prof[j + 1].x, l * (i + 1) / n), Vector2(prof[j].x, l * (i + 1) / n)]
				for m: int in [0, 2, 1, 0, 3, 2]:
					st.set_smooth_group(j)
					st.set_uv(uv[m])
					st.add_vertex(v[m])
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		var gel := _mat("chute")
		gel.set_shader_parameter("c", q[2])
		mi.material_override = gel
		add_child(mi)
		var gap := 6.5 if id != "green" else 5.0
		var s := gap * 0.9
		while s < l - 2.0:                                         # posts under it
			var o := along(id, s)
			if o.origin.y > Y + 1.2:
				var r := 0.10 if id != "red" else 0.17
				var out := o.basis.x * (half + 0.28) * (1.0 if id in ["red", "blue"] else 0.0)
				k.tube([Vector3(o.origin.x + out.x, Y - 0.1, o.origin.z + out.z), o.origin + out + Vector3.DOWN * 0.12], r, steel, Kit.METAL, 12)
				if out != Vector3.ZERO:
					k.tube([o.origin + out + Vector3.DOWN * 0.16, o.origin + Vector3.DOWN * 0.14], r * 0.7, steel, Kit.METAL, 8)
			s += gap
	# the steel tower of the three: platforms, stairs back and forth, railings
	var boxes: Array = []
	_tower(k, TOWER, [9.35, 11.55, 13.25], Vector2(2.6, 5.6), steel, 0.09)
	boxes.append([Vector3(TOWER.x, Y + 5.0, TOWER.y), Vector3(5.2, 10.0, 11.2)])
	var ck := Kit.new()
	_tower(ck, TOWER2, [6.6, 9.4, 12.2, 15.0, 17.4], Vector2(2.4, 3.2), Color(0.66, 0.65, 0.62), 0.24)          # the concrete one of the Boomerang
	boxes.append([Vector3(TOWER2.x, Y + 6.0, TOWER2.y), Vector3(4.8, 12.0, 6.4)])
	_concrete(ck, Color(0.56, 0.55, 0.52))
	for f: Array in [[FOOT, "ZJEŻDŻALNIE"], [FOOT2, "BOOMERANG"]]:
		var o := Vector3(f[0].x - 0.6, Y, f[0].y)
		for e: float in [-0.75, 0.75]:
			k.tube([o + Vector3(0, 0, e), o + Vector3(0, 2.5, e)], 0.05, steel, Kit.METAL, 10)
		k.box(o + Vector3(0, 2.0, 0), Vector3(0.05, 0.48, 1.7), Color(0.10, 0.36, 0.66), Kit.PAINT, 0.02)
		var t := Label3D.new()
		t.text = f[1]
		t.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		t.font_size = 72
		t.pixel_size = 0.0032
		t.outline_size = 0
		t.position = o + Vector3(0.032, 2.24, 0)
		t.rotation.y = PI * 0.5
		add_child(t)
	k.put(self)
	_body(boxes)


func _concrete(k: Kit, col: Color) -> void:
	var mi := k.put(self)
	var m := _mat("concrete")
	m.set_shader_parameter("c", col)
	mi.material_override = m


func _tower(k: Kit, c: Vector2, floors: Array, half: Vector2, col: Color, r: float) -> void:
	var top: float = floors[-1]
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 0.0, 1.0]:
			k.box(Vector3(c.x + x * half.x, Y - 0.1, c.y + z * half.y), Vector3(r * 2.0, top - Y + 0.1, r * 2.0), col, Kit.METAL if r < 0.2 else Kit.CLOTH, 0.02)
	var last := Y
	for i in floors.size():
		var y: float = floors[i]
		k.box(Vector3(c.x, y - 0.12, c.y), Vector3(half.x * 2.0 + 0.3, 0.12, half.y * 2.0 + 0.3), col.darkened(0.12), Kit.METAL if r < 0.2 else Kit.CLOTH, 0.02)
		for z: float in [-1.0, 1.0]:                                # railings: open to the west where the slides begin
			for h: float in [0.55, 1.05]:
				k.tube([Vector3(c.x - half.x, y + h, c.y + z * half.y), Vector3(c.x + half.x, y + h, c.y + z * half.y)], 0.022, Color(0.86, 0.87, 0.88), Kit.METAL, 6)
		for h: float in [0.55, 1.05]:
			k.tube([Vector3(c.x + half.x, y + h, c.y - half.y), Vector3(c.x + half.x, y + h, c.y + half.y)], 0.022, Color(0.86, 0.87, 0.88), Kit.METAL, 6)
		var n := int((y - last) / 0.22)
		for s in n:                                                 # a flight of steps on the east side
			var f := (s + 0.5) / n
			var zz := lerpf(-half.y * 0.8, half.y * 0.8, f if i % 2 == 0 else 1.0 - f)
			k.box(Vector3(c.x + half.x + 0.75, lerpf(last, y, f), c.y + zz), Vector3(1.1, 0.05, half.y * 1.6 / n + 0.06), col, Kit.METAL if r < 0.2 else Kit.CLOTH, 0.01)
		last = y


func _fences() -> void:
	var k := Kit.new()
	var dark := Color(0.16, 0.17, 0.19)
	var boxes: Array = []
	for r: Rect2 in FENCED:
		var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		for i in 4:
			var a: Vector2 = c[i]
			var b: Vector2 = c[(i + 1) % 4]
			var n := int(a.distance_to(b) / 2.6) + 1
			for j in n + 1:
				var p := a.lerp(b, float(j) / n)
				k.tube([Vector3(p.x, Y - 0.1, p.y), Vector3(p.x, Y + 1.05, p.y)], 0.028, dark, Kit.METAL, 8)
			for h: float in [0.35, 0.70, 1.02]:
				k.tube([Vector3(a.x, Y + h, a.y), Vector3(b.x, Y + h, b.y)], 0.013, dark, Kit.METAL, 6)
			var l := (b - a).abs()
			boxes.append([Vector3((a.x + b.x) * 0.5, Y + 1.2, (a.y + b.y) * 0.5), Vector3(maxf(l.x, 0.12), 2.6, maxf(l.y, 0.12))])
		_shut(r)
		var gm := MeshInstance3D.new()                               # blue wet floor under them
		var pm := PlaneMesh.new()
		pm.size = r.size - Vector2.ONE * 0.2
		gm.mesh = pm
		gm.material_override = _shine(Color(0.10, 0.42, 0.66), 0.35)
		gm.position = Vector3(r.get_center().x, Y + 0.012, r.get_center().y)
		add_child(gm)
	k.put(self)
	_body(boxes)
	_shut(Rect2(TOWER.x - 3.0, TOWER.y - 5.8, 5.6, 11.6))
	_shut(Rect2(TOWER2.x - 2.6, TOWER2.y - 3.4, 5.0, 6.8))


## The water castle for the small ones: a bucket that tips over, flowers that rain
func _castle() -> void:
	var k := Kit.new()
	var o := Vector3(CASTLE.x, Y, CASTLE.y)
	k.turn(o, [[8.2, 0.0], [8.2, 0.016], [0.0001, 0.018]], Color(0.12, 0.46, 0.72), Kit.PAINT, 56)
	k.turn(o + Vector3(3.6, 0.004, 3.0), [[3.0, 0.0], [3.0, 0.018], [0.0001, 0.020]], Color(0.36, 0.62, 0.32), Kit.PAINT, 40)
	var teal := Color(0.30, 0.58, 0.62)
	var blue := Color(0.09, 0.24, 0.66)
	var gold := Color(0.96, 0.70, 0.12)
	for x: float in [-1.5, 1.5]:
		for z: float in [-1.5, 1.5]:
			k.tube([o + Vector3(x, 0, z), o + Vector3(x, 4.6, z)], 0.07, Color(0.74, 0.76, 0.78), Kit.METAL, 10)
			k.ball(o + Vector3(x, 2.75, z), Vector3.ONE * 0.13, gold, Kit.GLAZE, 12)
	k.box(o + Vector3(0, 1.55, 0), Vector3(3.2, 0.12, 3.2), blue, Kit.PAINT, 0.03)
	for q: Array in [[Vector3(0, 1.67, -1.55), Vector3(3.0, 0.95, 0.07)], [Vector3(1.55, 1.67, 0.6), Vector3(0.07, 0.95, 1.8)], [Vector3(-1.55, 1.67, -0.6), Vector3(0.07, 0.95, 1.8)]]:
		k.box(o + q[0], q[1], teal, Kit.PAINT, 0.03)
	for i in 3:                                                    # battlements, or it wouldn't be a castle
		for s: float in [-1.55, 1.55]:
			k.box(o + Vector3((i - 1) * 1.05, 2.62, s), Vector3(0.5, 0.34, 0.09), teal, Kit.PAINT, 0.02)
	for i in 7:                                                    # its steps
		k.box(o + Vector3(-2.0 - i * 0.30, 1.40 - i * 0.22, 0.9), Vector3(0.36, 0.08, 1.0), teal.darkened(0.15), Kit.PAINT, 0.02)
	k.put(self)
	for q: Array in [[[Vector3(1.5, 1.72, 0.9), Vector3(2.4, 1.55, 0.9), Vector3(4.2, 0.55, 0.9), Vector3(5.6, 0.22, 0.9)], 0.36, blue.lightened(0.15)], [[Vector3(0.6, 1.72, 1.5), Vector3(0.6, 1.5, 2.3), Vector3(0.6, 0.6, 3.8), Vector3(0.6, 0.2, 5.0)], 0.40, Color(0.12, 0.34, 0.80)]]:
		var st := SurfaceTool.new()                                 # two little slides
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var p: Array = q[0]
		for i in p.size() - 1:
			var d: Vector3 = (p[i + 1] - p[i]).normalized()
			var s: Vector3 = d.cross(Vector3.UP).normalized() * float(q[1])
			for e: Array in [[p[i] - s, p[i] + s, p[i + 1] + s, p[i + 1] - s], [p[i] - s, p[i] - s + Vector3.UP * 0.3, p[i + 1] - s + Vector3.UP * 0.3, p[i + 1] - s], [p[i] + s, p[i] + s + Vector3.UP * 0.3, p[i + 1] + s + Vector3.UP * 0.3, p[i + 1] + s]]:
				for m: int in [0, 1, 2, 0, 2, 3]:
					st.add_vertex(o + e[m])
		st.generate_normals()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = _shine(q[2])
		add_child(mi)
	_bucket = Node3D.new()
	_bucket.position = o + Vector3(0, 4.55, 0)
	add_child(_bucket)
	k = Kit.new()
	k.turn(Vector3(0, -0.55, 0), [[0.0001, 0.0], [0.34, 0.0], [0.50, 0.80], [0.54, 0.82], [0.46, 0.80], [0.31, 0.05], [0.0001, 0.05]], gold, Kit.GLAZE, 26)
	k.put(_bucket)
	_pour = _jet(o + Vector3(0, 4.3, 0.5), Vector3(0, -0.4, 1), 1.2, 120)
	_pour.emitting = false
	k = Kit.new()
	k.tube([o + Vector3(-1.5, 4.55, 0), o + Vector3(1.5, 4.55, 0)], 0.05, Color(0.74, 0.76, 0.78), Kit.METAL, 10)
	for q: Array in [[Vector2(5.2, -3.4), Color(0.55, 0.86, 0.70)], [Vector2(3.6, -5.2), Color(0.96, 0.84, 0.16)], [Vector2(-3.4, -5.0), Color(0.96, 0.50, 0.10)], [Vector2(-5.0, 3.6), Color(0.72, 0.30, 0.66)]]:
		var b := o + Vector3(q[0].x, 0, q[0].y)
		k.limb([b, b + Vector3(0.12, 1.4, 0), b + Vector3(0, 2.7, 0.1)], 0.07, Color(0.28, 0.64, 0.22), Kit.GLAZE, 10)
		for i in 6:
			var a := TAU * i / 6.0
			k.at_ = Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 0.35), b + Vector3(cos(a) * 0.45, 2.85, 0.1 + sin(a) * 0.45))
			k.ball(Vector3.ZERO, Vector3(0.42, 0.04, 0.26), q[1], Kit.GLAZE, 14)
		k.at_ = Transform3D()
		_jet(b + Vector3(0, 2.75, 0.1), Vector3(0.2, -0.3, 0.2), 0.8, 12)
	for i in 4:                                                    # water toadstools
		var a := 0.9 + i * 0.5
		var b := o + Vector3(cos(a) * 6.2, 0, sin(a) * 6.2)
		k.turn(b, [[0.07, 0.0], [0.06, 0.5], [0.30, 0.55], [0.26, 0.68], [0.0001, 0.72]], [Color(0.34, 0.70, 0.24), Color(0.88, 0.22, 0.16)][i % 2], Kit.GLAZE, 18)
	k.put(self)
	_body([[o + Vector3(0, 1.4, 0), Vector3(3.2, 2.8, 3.2)], [o + Vector3(3.6, 0.6, 0.9), Vector3(4.2, 1.2, 0.8)], [o + Vector3(0.6, 0.6, 3.3), Vector3(0.9, 1.2, 3.6)], [o + Vector3(-2.9, 0.7, 0.9), Vector3(2.4, 1.4, 1.1)]])
	_shut(Rect2(CASTLE.x - 4.0, CASTLE.y - 2.0, 9.6, 7.0))


# ------------------------------------------------------------------ the white building, the kiosk, loungers, parasols, palms
func _things() -> void:
	var k := Kit.new()
	var boxes: Array = []
	var white := Color(0.92, 0.92, 0.90)
	var b := Rect2(-50, -640.6, 32.0, 7.4)                          # changing rooms
	var m := b.get_center()
	var ck := Kit.new()
	ck.box(Vector3(m.x, Y - 0.2, m.y), Vector3(b.size.x, 3.9, b.size.y), white, Kit.PAINT, 0.03)
	_concrete(ck, Color(0.80, 0.79, 0.75))
	k.box(Vector3(m.x, Y + 3.7, m.y), Vector3(b.size.x + 0.5, 0.16, b.size.y + 0.5), Color(0.62, 0.64, 0.66), Kit.PAINT, 0.02)
	boxes.append([Vector3(m.x, Y + 1.9, m.y), Vector3(b.size.x, 4.0, b.size.y)])
	_shut(b)
	for i in 40:                                                   # grey slats and doors
		k.box(Vector3(-46.0 + i * 0.32, Y + 0.25, b.position.y - 0.03), Vector3(0.12, 2.4, 0.06), Color(0.42, 0.44, 0.47), Kit.PAINT, 0.01)
	for i in 4:
		k.box(Vector3(-30.5 + i * 2.6, Y, b.position.y - 0.02), Vector3(1.0, 2.15, 0.06), Color(0.50, 0.56, 0.62), Kit.PAINT, 0.02)
	for q: Array in [["PRZEBIERALNIE", Vector3(-39.8, Y + 3.05, b.position.y - 0.03), 0.0036], ["PRYSZNICE   WC", Vector3(-26.6, Y + 2.75, b.position.y - 0.05), 0.0028]]:
		_text(q[0], q[1], PI, q[2], Color(0.10, 0.34, 0.62))
	var s := Vector3(KIOSK.x, Y, KIOSK.y)                           # the kiosk: ice cream, waffles, zapiekanki
	k.box(s + Vector3(0, 0, 0), Vector3(5.6, 1.05, 2.6), Color(0.80, 0.68, 0.52), Kit.WOOD, 0.02)
	k.box(s + Vector3(0, 1.05, -0.95), Vector3(5.6, 1.75, 0.7), white, Kit.PAINT, 0.02)
	for x: float in [-2.7, 2.7]:
		k.box(s + Vector3(x, 1.05, 0.0), Vector3(0.2, 1.75, 2.6), white, Kit.PAINT, 0.02)
	k.box(s + Vector3(0, 1.03, 0.9), Vector3(5.7, 0.06, 1.0), Color(0.40, 0.30, 0.22), Kit.WOOD, 0.02)
	k.box(s + Vector3(0, 2.80, 0.25), Vector3(6.0, 0.16, 3.4), Color(0.30, 0.22, 0.17), Kit.PAINT, 0.03)
	for i in 6:                                                    # tubs of ice cream
		k.turn(s + Vector3(-2.0 + i * 0.36, 1.09, 0.75), [[0.13, 0.0], [0.15, 0.12], [0.13, 0.17], [0.06, 0.21], [0.0001, 0.215]], [Color(0.96, 0.93, 0.80), Color(0.42, 0.24, 0.14), Color(0.94, 0.52, 0.60), Color(0.66, 0.84, 0.56), Color(0.98, 0.80, 0.36), Color(0.44, 0.30, 0.60)][i], Kit.SOFT, 18)
	boxes.append([s + Vector3(0, 1.4, 0), Vector3(5.7, 2.8, 2.7)])
	_text("LODY   GOFRY   ZAPIEKANKI", s + Vector3(0, 2.88, 1.96), 0.0, 0.0036, Color(0.98, 0.94, 0.84))
	_shut(Rect2(KIOSK.x - 2.8, KIOSK.y - 1.3, 5.6, 2.6))
	for q: Vector2 in [Vector2(-14.6, -645.0), Vector2(-9.8, -642.6), Vector2(-14.2, -639.6), Vector2(-7.4, -638.2)]:          # tables under parasols
		_parasol(k, q, Color(0.95, 0.93, 0.86), 1.7)
		var o := Vector3(q.x, Y, q.y)
		k.turn(o, [[0.42, 0.70], [0.42, 0.74], [0.0001, 0.74]], Color(0.22, 0.23, 0.25), Kit.PAINT, 24)
		for i in 3:
			var a := TAU * i / 3.0 + q.x
			var c := o + Vector3(cos(a) * 0.95, 0, sin(a) * 0.95)
			k.box(c + Vector3(0, 0.42, 0), Vector3(0.44, 0.04, 0.44), Color(0.22, 0.23, 0.25), Kit.PAINT, 0.02)
			for e: Vector2 in [Vector2(-0.18, -0.18), Vector2(0.18, -0.18), Vector2(-0.18, 0.18), Vector2(0.18, 0.18)]:
				k.tube([c + Vector3(e.x, 0, e.y), c + Vector3(e.x, 0.43, e.y)], 0.016, Color(0.22, 0.23, 0.25), Kit.PAINT, 6)
		boxes.append([o + Vector3.UP * 0.5, Vector3(0.9, 1.0, 0.9)])
	var pk := Kit.new()
	for q: Vector2 in [Vector2(-5.6, -634.0), Vector2(-15.8, -653.4), Vector2(-15.8, -632.0), Vector2(-69.0, -683.0)]:
		_palm(pk, q)
		boxes.append([Vector3(q.x, Y + 1.0, q.y), Vector3(0.7, 2.0, 0.7)])
	_palms = pk.put(self)
	for i in 7:                                                    # loungers by the big pool and by the other one
		_lounger(k, Vector2(-45.0 + i * 2.6, -644.6), PI, [Color(0.95, 0.95, 0.93), Color(0.96, 0.80, 0.30), Color(0.36, 0.62, 0.84)][i % 3])
	for i in 5:
		_lounger(k, Vector2(-67.4, -662.0 + i * 3.4), PI * 0.5, [Color(0.95, 0.95, 0.93), Color(0.88, 0.32, 0.26)][i % 2])
	for q: Vector2 in [Vector2(-43.7, -643.6), Vector2(-38.5, -643.6), Vector2(-33.3, -643.6), Vector2(-68.4, -656.8)]:
		_parasol(k, q, Color(0.84, 0.16, 0.12), 1.3)
	var g := Vector3(-19.6, Y, -661.0)                               # the lifeguard's high chair, a ring on it
	for x: float in [-0.45, 0.45]:
		for z: float in [-0.45, 0.45]:
			k.tube([g + Vector3(x * 1.3, 0, z * 1.3), g + Vector3(x, 1.9, z)], 0.04, Color(0.95, 0.95, 0.94), Kit.PAINT, 8)
	k.box(g + Vector3(0, 1.85, 0), Vector3(1.0, 0.06, 1.0), Color(0.86, 0.16, 0.13), Kit.PAINT, 0.02)
	k.box(g + Vector3(0.46, 1.9, 0), Vector3(0.06, 0.8, 1.0), Color(0.86, 0.16, 0.13), Kit.PAINT, 0.02)
	k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), g + Vector3(-0.62, 1.1, 0))
	for i in 8:
		var pts: Array = []
		for j in 4:
			var a := TAU * (i + j / 3.0) / 8.0
			pts.append(Vector3(cos(a) * 0.30, 0, sin(a) * 0.30))
		k.tube(pts, 0.065, Color(0.92, 0.22, 0.14) if i % 2 == 0 else Color(0.97, 0.97, 0.95), Kit.GLAZE, 12)
	k.at_ = Transform3D()
	boxes.append([g + Vector3.UP * 1.0, Vector3(1.2, 2.0, 1.2)])
	blocks.append([g.x, g.z, 0.8])
	k.put(self)
	_body(boxes)
	var sign_ := Vector3(-10.6, 0, -627.4)
	sign_.y = town.height(sign_.x, sign_.z)
	k = Kit.new()
	for x: float in [-1.7, 1.7]:
		k.tube([sign_ + Vector3(x, -0.3, 0), sign_ + Vector3(x, 3.1, 0)], 0.06, Color(0.74, 0.76, 0.78), Kit.METAL, 10)
	k.box(sign_ + Vector3(0, 2.3, 0), Vector3(3.6, 0.8, 0.08), Color(0.12, 0.50, 0.76), Kit.PAINT, 0.03)
	k.put(self)
	for f: float in [0.0, PI]:
		_text("H2Ostróg: baseny", sign_ + Vector3(0, 2.7, 0.05 if f == 0.0 else -0.05), f, 0.0044, Color(1, 1, 1))


func _text(t: String, at: Vector3, turn: float, px: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = t
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 72
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = at
	l.rotation.y = turn
	add_child(l)


func _parasol(k: Kit, q: Vector2, col: Color, r: float) -> void:
	var o := Vector3(q.x, Y, q.y)
	k.tube([o, o + Vector3(0, 2.7, 0)], 0.028, Color(0.86, 0.86, 0.86), Kit.METAL, 8)
	k.turn(o + Vector3(0, 2.1, 0), [[r, 0.0], [r * 0.99, 0.04], [r * 0.55, 0.36], [0.05, 0.60], [0.0001, 0.62]], col, Kit.CLOTH, 8)
	k.turn(o + Vector3(0, 2.1, 0), [[0.0001, 0.56], [r * 0.54, 0.34], [r, 0.0]], col.darkened(0.25), Kit.CLOTH, 8)


func _lounger(k: Kit, q: Vector2, turn: float, towel: Color) -> void:
	k.at_ = Transform3D(Basis(Vector3.UP, turn), Vector3(q.x, Y, q.y))
	var w := Color(0.94, 0.94, 0.92)
	k.box(Vector3(0, 0.28, 0.2), Vector3(0.62, 0.05, 1.3), w, Kit.PAINT, 0.02)
	k.at_ = k.at_ * Transform3D(Basis(Vector3.RIGHT, 0.6), Vector3(0, 0.30, -0.44))
	k.box(Vector3(0, 0, -0.32), Vector3(0.62, 0.05, 0.66), w, Kit.PAINT, 0.02)
	k.at_ = Transform3D(Basis(Vector3.UP, turn), Vector3(q.x, Y, q.y))
	k.box(Vector3(0, 0.332, 0.22), Vector3(0.54, 0.018, 1.16), towel, Kit.CLOTH, 0.008)
	for x: float in [-0.26, 0.26]:
		for z: float in [-0.35, 0.72]:
			k.tube([Vector3(x, 0, z), Vector3(x, 0.30, z)], 0.02, w, Kit.PAINT, 7)
	k.at_ = Transform3D()


func _palm(k: Kit, q: Vector2) -> void:
	var o := Vector3(q.x, Y, q.y)
	k.turn(o, [[0.30, 0.0], [0.38, 0.42], [0.42, 0.44], [0.42, 0.50], [0.34, 0.50], [0.33, 0.44], [0.0001, 0.43]], Color(0.70, 0.36, 0.22), Kit.BAKED, 24)
	k.limb([o + Vector3(0, 0.4, 0), o + Vector3(0.06, 1.1, 0), o + Vector3(0.02, 1.9, 0.05)], [0.13, 0.11, 0.09], Color(0.42, 0.30, 0.18), Kit.WOOD, 12)
	for i in 15:
		var a := i * 2.4
		var up := 0.9 - 0.10 * (i % 7)
		var top := o + Vector3(0.02, 1.9, 0.05)
		var d := Vector3(cos(a), 0, sin(a))
		k.limb([top, top + d * 0.45 + Vector3.UP * up * 0.5, top + d * 0.95 + Vector3.UP * (up * 0.45 - 0.1), top + d * 1.35 + Vector3.UP * (up * 0.2 - 0.45)], [0.018, 0.055, 0.045, 0.004], Color(0.24, 0.46, 0.16).lightened(0.06 * (i % 3)), Kit.SOFT, 6)


## The surfing wave (made up): water shot up a smooth slope, so that it stands still under you. Its low end is to the south
static func wave_at(u: float, v: float) -> Vector3:          # u: -1 to 1 across, v: 0 at the foot, 1 at the crest
	return Vector3(WAVE.x + u * 5.6, Y + 0.35 + 3.3 * pow(v, 1.7), WAVE.y + 5.2 - 10.0 * v)


func _wave() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		for j in 24:
			for q: Vector2 in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
				var u := (i + q.x) / 12.0
				var v := (j + q.y) / 24.0
				st.set_uv(Vector2(u, v))
				st.set_smooth_group(0)
				st.add_vertex(wave_at(u * 2.0 - 1.0, v))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat("wave")
	add_child(mi)
	var k := Kit.new()
	for s: float in [-1.0, 1.0]:                                    # walls at the sides, blue pads on them
		for j in 12:
			var a := wave_at(s, j / 12.0)
			var b := wave_at(s, (j + 1) / 12.0)
			k.box(Vector3(WAVE.x + s * 5.85, Y - 0.1, (a.z + b.z) * 0.5), Vector3(0.45, (a.y + b.y) * 0.5 - Y + 0.55, absf(a.z - b.z) + 0.02), Color(0.14, 0.34, 0.66), Kit.PAINT, 0.02)
	k.box(Vector3(WAVE.x, Y - 0.1, WAVE.y - 5.6), Vector3(12.2, 3.6, 1.4), Color(0.88, 0.88, 0.86), Kit.PAINT, 0.03)
	k.put(self)
	for i in 3:
		_jet(wave_at(-0.6 + 0.6 * i, 0.98), Vector3(0, 0.5, -0.3), 1.6, 18)
	_body([[Vector3(WAVE.x, Y + 1.6, WAVE.y - 0.4), Vector3(12.2, 3.4, 11.4)]])
	_shut(Rect2(WAVE.x - 6.0, WAVE.y - 6.4, 12.0, 11.8))


# ------------------------------------------------------------------ the lily pads
func _pads() -> void:
	for i in PADS:
		var b := AnimatableBody3D.new()
		b.sync_to_physics = false
		var c := CollisionShape3D.new()
		var y := CylinderShape3D.new()
		y.radius = 0.78
		y.height = 0.30
		c.shape = y
		c.position.y = -0.15
		b.add_child(c)
		var k := Kit.new()
		k.turn(Vector3(0, -0.22, 0), [[0.0001, 0.0], [0.62, 0.0], [0.80, 0.10], [0.80, 0.18], [0.72, 0.225], [0.66, 0.205], [0.0001, 0.215]], Color(0.42, 0.74, 0.16) if i % 2 == 0 else Color(0.30, 0.62, 0.14), Kit.GLAZE, 32)
		k.put(b)
		add_child(b)
		var o := Vector3(-23.6 - i * 2.42, W + 0.12, PADS_Z)
		b.position = o
		pads.append([b, o, 0.0, 0.0])


func start_pads(n: int) -> void:
	task = n
	clock = 0.0
	far = 0
	for p: Array in pads:
		p[2] = 0.0
		p[3] = 0.0
	town.hud.tell(["Across the lily pads! Space to jump. Begin at this end.", "Now they sink if you stand still. Quick feet!", "They float about, and you've 25 seconds. Off you go!"][n - 1], ["Na drugą stronę po liściach! Skok to spacja. Zacznij z tej strony.", "Teraz liście toną, gdy na nich stoisz. Szybkie nogi!", "Liście pływają, a ty masz 25 sekund. Start!"][n - 1])
	town.life.lead([["The first lily pad", "Pierwszy liść"], Vector3(-21.0, Y, PADS_Z)])


func _run_pads(dt: float) -> void:
	var w: CharacterBody3D = town.walker
	var p := w.global_position
	for i in pads.size():
		var q: Array = pads[i]
		var b: AnimatableBody3D = q[0]
		var on := Vector2(p.x - b.position.x, p.z - b.position.z).length() < 0.95 and p.y > W - 0.45 and p.y < Y + 0.35
		q[2] = q[2] + dt if on else 0.0
		var deep := 0.05 if on else 0.0
		if task >= 2 and q[2] > (1.0 if task == 2 else 1.2):
			deep = 1.2
		q[3] = move_toward(q[3], deep, dt * (1.5 if deep > 0.5 else 0.7))
		var o: Vector3 = q[1]
		if task == 3:
			o.z += 0.75 * sin(clock * 0.9 + i * 1.3)
		b.position = Vector3(o.x, o.y - q[3] + 0.012 * sin(_t * 1.7 + i), o.z)
		if on and task > 0 and i + 1 > far and i <= far + 1:          # (one after another, one may be jumped over: not just the last, from the other bank)
			far = i + 1
			Sfx.near("tick")
	if task == 0:
		return
	if far > 0:
		clock += dt
	if wet(p):
		far = 0
		clock = 0.0
	if far >= PADS - 1 and p.x < -47.2 and p.y > Y - 0.2:
		var n := task
		var secs := int(ceilf(clock))
		if n == 3 and clock > 25.0:
			far = 0
			clock = 0.0
			town.hud.say("Hania", ["Across! But that was %d seconds. For the star it has to be 25." % secs, "Jesteś po drugiej stronie! Ale twój czas to %d s. Na gwiazdkę trzeba zmieścić się w 25." % secs])
			town.life.lead([["The first lily pad", "Pierwszy liść"], Vector3(-21.0, Y, PADS_Z)])
			return
		task = 0
		town.life.lead([])
		var got: int = town.life.won("hania", maxi(int(town.life.stars.get("hania", 0)), n), [6, 8, 10][n - 1])
		Sfx.near("clap")
		town.hud.say("Hania", [["Dry as a frog! Well, almost.", "All the way, and not one of them sank with you!", "%d seconds! Nobody's quicker than you." % secs][n - 1], ["Suchą stopą! No, prawie.", "Cała trasa, i ani jeden liść z tobą nie zatonął!", "Twój czas: %d s! Nikt nie jest szybszy od ciebie." % secs][n - 1]], got)


# ------------------------------------------------------------------ others in the water
func _bathe() -> void:
	const Folk := preload("res://scripts/folk.gd")
	const Summer := preload("res://scripts/summer.gd")
	for i in 9:                                                    # (real people, up to their chests in it; the one in the lane does the crawl)
		var she := i % 2 == 1
		var f := Folk.new()
		f.setup("today_w" if she else "today", [11, 28, 41, 37, 52, 33, 71, 62, 82][i])
		f.hold("")
		var col: Color = [Color(0.16, 0.42, 0.72), Color(0.86, 0.24, 0.34), Color(0.90, 0.44, 0.12), Color(0.20, 0.52, 0.48), Color(0.14, 0.16, 0.24), Color(0.52, 0.26, 0.60), Color(0.10, 0.28, 0.50), Color(0.92, 0.74, 0.16), Color(0.24, 0.52, 0.30)][i]
		Summer.wear(f, col, col, she, "suit" if she else "bare")
		if i == 6:
			Summer.cap(f, Color(0.96, 0.96, 0.94))
			Summer.still(f)
		var n := Node3D.new()
		n.add_child(f)
		add_child(n)
		var id: String = ["big", "rec", "big", "kids", "rec", "big", "lanes", "kids", "big"][i]
		var r: Rect2 = (POOLS[id][0] as Rect2).grow(-1.6)
		if id == "big":
			r = Rect2(-45.0, -665.5, 6.0, 10.0) if i % 2 == 0 else Rect2(-32.5, -665.5, 8.5, 10.0)
		if id == "lanes":
			r = Rect2(-45.5, -668.6, 22.0, 0.5)
		if id == "rec":
			r = Rect2(-63.0, -663.0, 11.0, 1.6) if i == 1 else Rect2(-62.5, -654.0, 10.0, 3.6)
		n.position = Vector3(r.position.x + r.size.x * fposmod(i * 0.37, 1.0), W, r.position.y + r.size.y * fposmod(i * 0.61, 1.0))
		_bathers.append([n, r, n.position, 0.0, -1.30 if id != "kids" else -0.26, f, id == "lanes"])


# ------------------------------------------------------------------ in the water
func wet(p: Vector3) -> bool:
	if town.aqua and p.x > -20.0 and p.x < 4.0 and town.aqua.wet(p):
		return true
	if p.y > W - 0.72 or p.x > -20.0 or p.x < -66.5:
		return false
	for id: String in ["big", "lanes", "rec"]:
		if (POOLS[id][0] as Rect2).grow(0.1).has_point(Vector2(p.x, p.z)):
			return true
	return false


## You float, slower than you walk; against the side you climb out by yourself. True: the water's got you, and the walker does nothing else
func swim(w: CharacterBody3D, want: Vector3, fast: bool, dt: float) -> bool:
	if not wet(w.global_position):
		if _was_wet:
			_was_wet = false
			if town.prints:
				town.prints.soak()
			_edge = 0.0
		return false
	if not _was_wet:
		_was_wet = true
		splash(w.global_position, 1.6)
		w.velocity.y *= 0.2
	var to := want.normalized() * (3.0 if fast else 2.1) if want.length() > 0.3 else Vector3.ZERO
	w.velocity.x = lerpf(w.velocity.x, to.x, minf(1.0, 4.0 * dt))
	w.velocity.z = lerpf(w.velocity.z, to.z, minf(1.0, 4.0 * dt))
	w.velocity.y = clampf((W - 1.32 + 0.03 * sin(_t * 2.2) - w.global_position.y) * 4.0, -2.0, 2.6)
	w.move_and_slide()
	w._was = Vector3.INF
	_stroke -= dt * to.length()
	if _stroke < 0.0:
		_stroke = 2.4
		Sfx.at("splash", w.global_position, -14.0)
	w.cam.position = Vector3(0, 1.66 + 0.015 * sin(_t * 2.2), 0)
	var out := to.normalized()
	var pushed := to != Vector3.ZERO and Vector2(w.get_real_velocity().x, w.get_real_velocity().z).length() < to.length() * 0.45
	_edge = _edge + dt if pushed or (to != Vector3.ZERO and Input.is_physical_key_pressed(KEY_SPACE)) else 0.0
	if _edge > 0.22:
		for far_: float in [0.7, 1.0]:
			for turn: float in [0.0, 0.5, -0.5, 1.0, -1.0]:              # (at a slant too)
				var p := w.global_position + out.rotated(Vector3.UP, turn) * far_
				if (floor_in(p.x, p.z) == Y or town.aqua and town.aqua.deck(p)) and w.fits(Vector3(p.x, Y + 0.05, p.z)):
					var old := w.global_position
					w.global_position = Vector3(p.x, Y + 0.04, p.z)
					w._lag = old - w.global_position
					w.velocity = Vector3.ZERO
					_edge = 0.0
					Sfx.at("splash", p, -8.0)
					return true
	return true


# ------------------------------------------------------------------ what F does
func offer(p: Vector3) -> Array:
	if not inside(p) or wet(p) or not town.life.is_open("pools"):
		return []
	var q := Vector2(p.x, p.z)
	if q.distance_to(FOOT) < 2.4:
		return ["lido:up", "Go up to the slides", "Wejdź na zjeżdżalnie"]
	if q.distance_to(FOOT2) < 2.4:
		return ["lido:up2", "Go up to the Boomerang", "Wejdź na Boomerang"]
	if q.distance_to(KIOSK + Vector2(0, 2.2)) < 2.6:
		return ["lido:kiosk", "Buy something nice", "Kup coś pysznego"]
	return []


func use(what: String) -> void:
	match what:
		"up": _which()
		"up2": game("slide", 3)
		"kiosk":
			town.hud.ask(["The kiosk", "Budka"], ["What would you like? You've got %d zł." % town.life.money, "Co podać? Masz %d zł." % town.life.money], [["Ice cream, two scoops: 4 zł", "Lody, dwie gałki: 4 zł", _eat.bind(0)], ["A waffle with cream and fruit: 5 zł", "Gofr z bitą śmietaną i owocami: 5 zł", _eat.bind(1)], ["A zapiekanka: 6 zł", "Zapiekanka: 6 zł", _eat.bind(2)]])


func _which() -> void:
	town.hud.ask(["The slides", "Zjeżdżalnie"], ["Which one? Always wait for the green light!", "Która? Zawsze czekaj na zielone światło!"], [["The green one, with four lanes", "Zielona, cztery tory", game.bind("slide", 1)], ["The blue one: Duo Racer", "Niebieska: Duo Racer", game.bind("slide", 2)], ["The yellow one: Kamikaze", "Żółta: Kamikaze", game.bind("slide", 4)]])


func _eat(i: int) -> void:
	var price: int = [4, 5, 6][i]
	if town.life.money < price:
		town.hud.tell("You need %d zł for that." % price, "To kosztuje %d zł." % price)
		return
	town.life.money -= price
	town.life.save()
	Sfx.near("coin")
	var k := Kit.new()
	if i == 0:
		k.turn(Vector3(0, -0.07, 0), [[0.0001, 0.0], [0.030, 0.10], [0.032, 0.11]], Color(0.82, 0.58, 0.30), Kit.BAKED, 16)
		k.ball(Vector3(0, 0.060, 0), Vector3(0.036, 0.034, 0.036), Color(0.95, 0.56, 0.62), Kit.SOFT, 18, 0.03)
		k.ball(Vector3(0.004, 0.105, 0), Vector3(0.034, 0.032, 0.034), Color(0.97, 0.93, 0.80), Kit.SOFT, 18, 0.03)
	elif i == 1:
		k.box(Vector3(0, 0, 0), Vector3(0.13, 0.020, 0.10), Color(0.86, 0.60, 0.26), Kit.BAKED, 0.005)
		for j in 7:
			k.ball(Vector3(cos(j * 2.4) * 0.03, 0.028, sin(j * 2.4) * 0.024), Vector3(0.022, 0.016, 0.022), Color(0.98, 0.97, 0.94), Kit.SOFT, 12)
			k.ball(Vector3(cos(j * 2.4 + 1) * 0.036, 0.044, sin(j * 2.4 + 1) * 0.028), Vector3.ONE * 0.008, Color(0.80, 0.10, 0.16) if j % 2 == 0 else Color(0.20, 0.22, 0.46), Kit.SOFT, 9)
	else:
		k.box(Vector3(0, 0, 0), Vector3(0.24, 0.026, 0.065), Color(0.82, 0.56, 0.26), Kit.BAKED, 0.011)
		k.box(Vector3(0, 0.022, 0), Vector3(0.225, 0.010, 0.052), Color(0.96, 0.82, 0.42), Kit.SOFT, 0.004)
		for j in 9:
			k.ball(Vector3(-0.10 + j * 0.025, 0.034, 0.012 * sin(j * 2.0)), Vector3(0.012, 0.004, 0.010), Color(0.50, 0.36, 0.24), Kit.SOFT, 9)
		k.tube([Vector3(-0.10, 0.038, -0.012), Vector3(-0.05, 0.038, 0.014), Vector3(0.0, 0.038, -0.012), Vector3(0.05, 0.038, 0.014), Vector3(0.10, 0.038, -0.012)], 0.004, Color(0.80, 0.12, 0.08), Kit.GLAZE, 7)
	town.walker.hands.bite(k.mesh())
	town.hud.tell(["Cold and sweet. Summer!", "Crisp outside, cream on your nose.", "A zapiekanka: half a baguette, mushrooms, cheese and ketchup. Poles have loved them since the 1970s."][i], ["Zimne i słodkie. Lato!", "Chrupiący, a śmietana aż na nosie.", "Zapiekanka: pół bagietki, pieczarki, ser i keczup. Polacy uwielbiają ją od lat siedemdziesiątych."][i])


func game(which: String, level := 0) -> void:
	if not town.life.told.has("rules"):
		rules(game.bind(which, level))
		return
	var id := which + (str(level) if which != "swim" else "")
	if not town.life.told.has("how_" + id) and not town.life.told.has("how_all"):
		town.hud.how(id, game.bind(which, level))
		return
	var g: Control = load("res://scripts/%s_game.gd" % which).new()
	if level > 0:
		g.level = level
	town.hud.play(g, true)


func rules(then := Callable()) -> void:
	town.life.told["rules"] = true
	town.life.save()
	town.hud.card(["The lifeguard's three rules", "Trzy zasady ratownika"], ["Pan Tomek: \"One: we don't run by the pool, it's slippery. Two: on the slides you wait for the green light. Three: when I whistle, everybody stops and looks at me. Remember those, and have fun!\"",
		"Pan Tomek: „Po pierwsze: przy basenie nie biegamy, bo jest ślisko. Po drugie: na zjeżdżalni czekamy na zielone światło. Po trzecie: gdy gwiżdżę, wszyscy się zatrzymują i patrzą na mnie. Zapamiętaj i baw się dobrze!”"], "", then)


func talk(who: String) -> void:
	var s := int(town.life.stars.get(who, 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	if not town.life.told.has("rules"):
		rules(talk.bind(who))
		return
	match who:
		"tomek":
			town.hud.ask(["The swimming race", "Wyścig pływacki"], ["Two lanes, twenty-five metres. Breathe calmly and keep the rhythm!", "Dwa tory, dwadzieścia pięć metrów. Oddychaj spokojnie i trzymaj rytm!"], [
				[mark.call(1) + "One length with Kuba", mark.call(1) + "Jedna długość z Kubą", game.bind("swim", 1)], [mark.call(2) + "Two lengths with Ola", mark.call(2) + "Dwie długości z Olą", game.bind("swim", 2)], [mark.call(3) + "Two lengths with Pan Tomek", mark.call(3) + "Dwie długości z panem Tomkiem", game.bind("swim", 3)]])
		"nela":
			town.hud.ask(["Race me!", "Ścigamy się!"], ["I know every slide here. Which one shall we take?", "Znam tu każdą zjeżdżalnię. Na którą idziemy?"], [
				[mark.call(1) + "The green one", mark.call(1) + "Na zieloną", game.bind("slide", 1)], [mark.call(2) + "Duo Racer", mark.call(2) + "Na Duo Racera", game.bind("slide", 2)], [mark.call(3) + "Boomerang: up to the mark", mark.call(3) + "Na Boomerang: aż do kreski", game.bind("slide", 3)]])
		"igor":
			town.hud.ask(["On the wave", "Na fali"], ["Catch the stars, keep away from the balls. In the air you can turn!", "Łap gwiazdki, omijaj piłki. W powietrzu możesz się obrócić!"], [
				[mark.call(1) + "A calm wave", mark.call(1) + "Spokojna fala", game.bind("surf", 1)], [mark.call(2) + "A fast wave", mark.call(2) + "Szybka fala", game.bind("surf", 2)], [mark.call(3) + "The big show, with a spin", mark.call(3) + "Wielki pokaz z obrotem", game.bind("surf", 3)]])
		"hania":
			town.hud.ask(["The lily pads", "Liście lilii"], ["Can you get across without getting wet?", "Przejdziesz na drugą stronę i nie wpadniesz do wody?"], [
				[mark.call(1) + "Just across", mark.call(1) + "Po prostu na drugą stronę", town.hud.how.bind("pads1", start_pads.bind(1))], [mark.call(2) + "Pads that sink", mark.call(2) + "Liście, które toną", town.hud.how.bind("pads2", start_pads.bind(2))], [mark.call(3) + "In 25 seconds", mark.call(3) + "W 25 sekund", town.hud.how.bind("pads3", start_pads.bind(3))]])


func status() -> String:
	if task == 0:
		return ""
	return Words.two("Lily pads: %d of %d" % [far, PADS], "Liście: %d z %d" % [far, PADS]) + ("     %d s" % maxi(0, ceili(25.0 - clock)) if task == 3 else "")


func _process(dt: float) -> void:
	_t += dt
	if town.walker == null or town.life == null:
		return
	var p: Vector3 = town.walker.global_position
	var near_: bool = Vector2(p.x + 45.0, p.z + 680.0).length() < 130.0
	if not near_:
		if task > 0:
			task = 0
		return
	for b: Array in _bathers:                                      # they paddle about
		var n: Node3D = b[0]
		var d: Vector3 = b[2] - n.position
		d.y = 0.0
		if d.length() < 0.3:
			b[3] -= dt
			if b[3] < 0.0:
				var r: Rect2 = b[1]
				b[2] = Vector3(randf_range(r.position.x, r.end.x), W, randf_range(r.position.y, r.end.y))
				b[3] = randf_range(1.0, 5.0)
		else:
			n.position += d.normalized() * minf(d.length(), (0.55 if not b[6] else 0.95) * dt)
			n.rotation.y = lerp_angle(n.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 2.0))
		n.position.y = W + 0.025 * sin(_t * 1.8 + n.position.x) * float(b[4] < -1.0) + (float(b[4]) if not b[6] else -0.05)
		if b[6]:
			preload("res://scripts/summer.gd").crawl(b[5], _t * 3.6)
			b[5].position.z = 1.36
	_bucket_t += dt                                                # the bucket fills, and tips
	var c := fposmod(_bucket_t, 14.0)
	_bucket.rotation.x = 1.9 * smoothstep(12.0, 12.4, c) * (1.0 - smoothstep(13.0, 13.8, c))
	var out := c > 12.2 and c < 12.9
	if out and not _pour.emitting:
		Sfx.at("splash", _bucket.global_position)
	_pour.emitting = out
	_told_run -= dt
	if town.walker.ride == "" and town.walker.pace() > 5.4 and _told_run < 0.0 and floor_in(p.x, p.z) == Y and not town.hud.paused() and town.life.told.has("rules") and task == 0:
		_told_run = 25.0
		Sfx.near("whistle")
		town.hud.tell("Pan Tomek whistles: we don't run by the pool!", "Pan Tomek gwiżdże: przy basenie nie biegamy!")


func _physics_process(dt: float) -> void:
	if town.walker and Vector2(town.walker.global_position.x + 35.0, town.walker.global_position.z - PADS_Z).length() < 60.0:
		_run_pads(dt)
