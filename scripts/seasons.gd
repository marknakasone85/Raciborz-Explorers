extends Node3D
## What the time of year does (/root/Town/Seasons; asked: "things can change, so you wouldn't go to the water park every day in the winter"): the look of the town (town.gd set_season), snow falling, leaves flying, the big Christmas tree and the market huts on the
## Rynek, ice on the canal, the pools shut, and who isn't about just now. Asked by others: is_here(who), town.life.is_open(what).

const Kit := preload("res://scripts/kit.gd")
const Summer := preload("res://scripts/summer.gd")
const Year := preload("res://scripts/data/year.gd")
const Words := preload("res://scripts/data/words.gd")
const SUMMER_FOLK := ["tomek", "nela", "igor", "hania"]
const TREE := Vector2(18.5, -25.0)
const HUTS := [[Vector2(-16.0, 10.6), 1.2, "GRZANIEC DLA DZIECI: HERBATA"], [Vector2(-18.0, 18.4), 1.35, "PIERNIKI"], [Vector2(-19.9, 26.1), 1.9, "BOMBKI"]]
var town: Node3D
var _day := -1
var _fall: CPUParticles3D
var _market: Node3D
var _ice: Node3D
var _gate: Node3D
var _said := 0.0


func build() -> void:
	_fall = CPUParticles3D.new()
	_fall.amount = 420
	_fall.lifetime = 5.0
	_fall.preprocess = 4.0
	_fall.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_fall.emission_box_extents = Vector3(15, 0.5, 15)
	_fall.direction = Vector3.DOWN
	_fall.spread = 12.0
	_fall.gravity = Vector3(0.12, -0.1, 0.0)
	_fall.initial_velocity_min = 1.2
	_fall.initial_velocity_max = 1.9
	_fall.local_coords = false
	add_child(_fall)
	_fall.emitting = false
	_apply()


func is_here(who: String) -> bool:
	if who in SUMMER_FOLK:
		return town.life.is_open("pools")
	return true


func _apply() -> void:
	var life: Node = town.life
	_day = life.day
	var d := Year.at(_day)
	town.set_season(d[2])
	town.set_wet(Year.wet(_day))
	if town.makers:
		town.makers.season(d[2])
	if town.castle:
		town.castle.season(d[2])
	if town.reserve:
		town.reserve.season(d[2])
	if town.playground:
		town.playground.season(d[2])
	if town.aqua:
		town.aqua.season(d[2])
	var winter: bool = d[2] == "winter"
	var mesh := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if winter else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if winter:
		mesh.size = Vector2(0.035, 0.035)
		m.albedo_color = Color(0.90, 0.93, 1.0, 0.9)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:
		mesh.size = Vector2(0.09, 0.06)
		m.albedo_color = Color(0.80, 0.42, 0.12)
	mesh.material = m
	_fall.mesh = mesh
	_fall.emitting = winter and _day % 3 != 0 or d[2] == "autumn"
	_fall.visible = _fall.emitting
	_fall.amount = 420 if winter else 46
	var warm: bool = int(d[0]) >= 5 and int(d[0]) <= 9                       # (T-shirts, or coats)
	for who: String in life.folk:
		life.folk[who].visible = is_here(who)
		if not life.People.LIST[who].has("summer") and not who in ["heniek", "zbyszek", "lucyna", "rudi"]:          # (those have coats of their own: wanderers.gd)
			Summer.light(life.folk[who], warm)
	var st: Node = town.get_node_or_null("Street")
	for q: Array in (st._strollers + st._walkers) if st else []:
		Summer.light(q[0], warm)
	if town.map == "centre":
		if life.is_open("tree") != (_market != null):
			if _market:
				_market.queue_free()
				_market = null
			else:
				_christmas()
			if town.ways.ready_:
				await get_tree().physics_frame
				await get_tree().physics_frame
				town.ways.feel()
		if town.lido and life.is_open("pools") == (_gate != null):
			if _gate:
				_gate.queue_free()
				_gate = null
			else:
				_shut_pools()
		if town.lido:
			for f: Array in town.lido._bathers:
				if f[0] is Node3D:
					(f[0] as Node3D).visible = _gate == null
	elif town.map == "east" and life.is_open("ice") != (_ice != null):
		if _ice:
			_ice.queue_free()
			_ice = null
		else:
			_freeze()


func _text(on: Node3D, s: String, p: Vector3, turn: float, px: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = s
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = p
	l.rotation.y = turn
	l.double_sided = false
	l.visibility_range_end = 60.0
	on.add_child(l)


func _box(on: Node3D, p: Vector3, size: Vector3, turn := 0.0) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = size
	c.shape = x
	b.position = p
	b.rotation.y = turn
	b.add_child(c)
	on.add_child(b)


## From 4 December to Three Kings: a tall fir with lights and a star, three wooden huts
func _christmas() -> void:
	_market = Node3D.new()
	add_child(_market)
	var k := Kit.new()
	var o := Vector3(TREE.x, town.floor_at(TREE.x, TREE.y), TREE.y)
	k.tube([o, o + Vector3.UP * 1.6], 0.22, Color(0.34, 0.24, 0.16), Kit.WOOD, 10)
	for i in 9:
		var y := 1.0 + i * 0.95
		var r := 3.0 * (1.0 - i / 9.6)
		for j in 18:
			var a := TAU * j / 18.0 + i * 0.4
			k.limb([o + Vector3(0, y + 0.9, 0), o + Vector3(cos(a) * r * 0.6, y + 0.42, sin(a) * r * 0.6), o + Vector3(cos(a) * r, y - 0.05, sin(a) * r)], [0.10, 0.17, 0.03], Color(0.08, 0.24, 0.13).lightened(0.05 * (j % 3)), Kit.CLOTH, 6)
			if j % 2 == i % 2:
				k.ball(o + Vector3(cos(a) * r * 0.93, y + 0.02, sin(a) * r * 0.93), Vector3.ONE * 0.075, [Color(1.0, 0.82, 0.42), Color(1.0, 0.36, 0.30), Color(0.42, 0.72, 1.0)][(i + j) % 3], Kit.GLOW, 8)
	for i in 5:
		var a := TAU * i / 5.0 + PI * 0.5
		k.limb([o + Vector3(0, 10.0, 0), o + Vector3(cos(a) * 0.62, 10.0 + sin(a) * 0.62, 0)], [0.20, 0.01], Color(1.0, 0.84, 0.32), Kit.GLOW, 8)
	for i in 6:                                                       # parcels
		var a := i * 1.1
		var c := Color.from_hsv(i * 0.17, 0.7, 0.75)
		var p := o + Vector3(cos(a) * 2.2, 0, sin(a) * 2.2)
		k.box(p, Vector3(0.6, 0.45, 0.5), c, Kit.PAINT, 0.02)
		k.box(p - Vector3.UP * 0.003, Vector3(0.10, 0.462, 0.51), Color(0.96, 0.86, 0.46), Kit.PAINT, 0.004)
	_box(_market, o + Vector3.UP * 1.2, Vector3(3.6, 2.6, 3.6))
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.80, 0.50)
	l.light_energy = 1.6
	l.omni_range = 14.0
	l.position = o + Vector3(0, 4.0, 3.0)
	_market.add_child(l)
	for h: Array in HUTS:
		var p: Vector2 = h[0]
		var g := Vector3(p.x, town.floor_at(p.x, p.y), p.y)
		k.at_ = Transform3D(Basis(Vector3.UP, h[1]), g)
		var wood := Color(0.50, 0.33, 0.20)
		for e: float in [-1.0, 1.0]:
			k.box(Vector3(e * 1.3, 0, 0), Vector3(0.08, 2.3, 1.7), wood, Kit.WOOD, 0.01)
			k.at_ = Transform3D(Basis(Vector3.UP, h[1]) * Basis(Vector3.BACK, -e * 0.62), g + Basis(Vector3.UP, h[1]) * Vector3(e * 0.72, 2.62, 0))
			k.box(Vector3.ZERO, Vector3(1.85, 0.09, 2.2), Color(0.95, 0.96, 0.98), Kit.CLOTH, 0.03)
			k.at_ = Transform3D(Basis(Vector3.UP, h[1]), g)
		k.box(Vector3(0, 0, -0.8), Vector3(2.6, 2.4, 0.08), wood.darkened(0.1), Kit.WOOD, 0.01)
		k.box(Vector3(0, 0, 0.75), Vector3(2.6, 0.95, 0.10), wood, Kit.WOOD, 0.01)
		k.box(Vector3(0, 0.95, 0.70), Vector3(2.7, 0.06, 0.5), wood.lightened(0.2), Kit.WOOD, 0.01)
		for i in 9:
			k.ball(Vector3(-1.1 + i * 0.275, 1.07, 0.72), Vector3(0.09, 0.08, 0.09), [Color(0.80, 0.16, 0.16), Color(0.62, 0.38, 0.18), Color(0.86, 0.70, 0.24)][i % 3], Kit.GLAZE, 10)
			k.ball(Vector3(-1.2 + i * 0.30, 2.26, 0.86), Vector3.ONE * 0.05, Color(1.0, 0.82, 0.45), Kit.GLOW, 8)
		k.at_ = Transform3D()
		_box(_market, g + Vector3.UP * 1.1, Vector3(2.7, 2.4, 1.9), h[1])
		_text(_market, h[2], g + Basis(Vector3.UP, h[1]) * Vector3(0, 1.98, 0.88), h[1], 0.0026, Color(1.0, 0.92, 0.70))
	var mi: MeshInstance3D = k.put(_market)
	mi.visibility_range_end = 400.0


## A chain across, and a sign: the way in to the pools
func _shut_pools() -> void:
	_gate = Node3D.new()
	add_child(_gate)
	var k := Kit.new()
	var r: Rect2 = Rect2(-84, -738, 80, 109)
	for q: Array in [[Vector2(-17.5, -629), Vector2(-52, -629)], [Vector2(-17.5, -629), Vector2(-17.5, -659.4)]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var n := int(a.distance_to(b) / 2.5)
		for i in n + 1:
			var p := a.lerp(b, float(i) / n)
			var g := Vector3(p.x, town.floor_at(p.x, p.y), p.y)
			k.tube([g, g + Vector3.UP * 1.3], 0.04, Color(0.80, 0.20, 0.18) if i % 2 == 0 else Color(0.95, 0.95, 0.93), Kit.PAINT, 8)
			if i < n:
				var p2 := a.lerp(b, float(i + 1) / n)
				var g2 := Vector3(p2.x, town.floor_at(p2.x, p2.y), p2.y)
				k.tube([g + Vector3.UP * 1.15, (g + g2) * 0.5 + Vector3.UP * 0.95, g2 + Vector3.UP * 1.15], 0.02, Color(0.80, 0.20, 0.18), Kit.CLOTH, 6)
		var m := (a + b) * 0.5
		_box(_gate, Vector3(m.x, town.floor_at(m.x, m.y) + 1.0, m.y), Vector3(absf(a.x - b.x) + 0.2, 3.0, absf(a.y - b.y) + 0.2))
	var s := Vector3(-20.0, town.floor_at(-20.0, -628.0), -628.6)
	k.box(s + Vector3.UP * 1.0, Vector3(2.6, 1.2, 0.05), Color(0.12, 0.40, 0.66), Kit.PAINT, 0.01)
	_text(_gate, "BASENY LETNIE\nzapraszamy od kwietnia\nKRYTA PŁYWALNIA: czynna  →", s + Vector3(0, 1.62, 0.04), 0.0, 0.0031, Color.WHITE)
	k.put(_gate)


## The canal by Pan Zenek's jetty is frozen: he's measured it. A hole at the end of the jetty
func _freeze() -> void:
	_ice = Node3D.new()
	add_child(_ice)
	var j: Array = town.Fishing.JETTY["east"]
	var y: float = town.river + 0.06
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(70, 420)
	mi.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.80, 0.88, 0.93)
	m.roughness = 0.22
	m.metallic_specular = 0.6
	mi.material_override = m
	mi.position = Vector3(float(j[1].x) - 14.0, y, j[1].y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ice.add_child(mi)
	var k := Kit.new()
	var h := Vector3(float(j[1].x) - 1.4, y, float(j[1].y))
	k.turn(h, [[0.0001, 0.012], [0.30, 0.012]], Color(0.05, 0.14, 0.20), Kit.GLAZE, 26)
	for i in 16:
		k.ball(h + Vector3(cos(i * 0.4) * 0.36, 0.02, sin(i * 0.4) * 0.36), Vector3(0.09, 0.05, 0.09), Color(0.95, 0.97, 1.0), Kit.SOFT, 8)
	k.put(_ice)
	_text(_ice, "LÓD: 22 cm\nzmierzył Zenek", Vector3(float(j[0].x) + 1.4, town.floor_at(j[0].x + 1.4, j[0].y - 4.6) + 1.3, float(j[0].y) - 4.6), PI * 0.5, 0.004, Color(0.10, 0.20, 0.40))


func _process(dt: float) -> void:
	if town.life == null or town.walker == null:
		return
	if _day != town.life.day:
		_apply()
	var cam := get_viewport().get_camera_3d()
	if cam and _fall.emitting:
		_fall.global_position = cam.global_position + Vector3(0, 6.0, 0)
		var inside: bool = town.rooms != null and town.rooms.inside(town.walker.global_position + Vector3.UP * 0.5) != ""
		_fall.visible = not inside
	_said -= dt
	if _gate and _said <= 0.0 and Vector2(town.walker.global_position.x, town.walker.global_position.z).distance_to(Vector2(-14, -628)) < 7.0:
		_said = 40.0
		town.hud.tell(Year.SAYS["pools"][0], Year.SAYS["pools"][1])
