extends Node3D
## The Maluch (/root/Town/Maluch; asked: "a little old Fiat 126p, once you've earned it. It's slow, it honks, and it stops for people on zebra crossings... it never hurts anybody"). Pan Romek sells it once you've three stars with him. You see it from behind.
## It brakes by itself for whoever's in front, whatever you press; on the Rynek, which is for walkers, it only creeps. F: in and out. Space: the horn. It stays where you leave it, and in the morning it's back in its yard. life.told["maluch"].

const Kit := preload("res://scripts/kit.gd")
const PRICE := 90
const HOME := Vector2(-88.0, 70.5)                # in the yard, behind the van
const WAY := 0.0
const SPACE := Rect2(-31, -36, 66, 92)            # the Rynek
var town: Node3D
var car: Node3D                                   # standing there, waiting
var limit := 99.0                                 # as fast as it'll go just now
var _body: StaticBody3D
var _stuck := 0.0
var _told := 0.0
var _puff: CPUParticles3D
var _back := 5.2
var _putt := 0.0


func mine() -> bool:
	return town.life != null and town.life.told.has("maluch")


func build() -> void:
	if town.map != "centre":
		return
	car = model()
	add_child(car)
	_body = StaticBody3D.new()
	var c := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(1.40, 1.30, 3.05)
	c.shape = b
	c.position.y = 0.68
	_body.add_child(c)
	car.add_child(_body)
	go_home()


func go_home() -> void:
	if car and town.walker.ride != "maluch":
		_stand(Vector3(HOME.x, town.floor_at(HOME.x, HOME.y), HOME.y), WAY)


func _stand(p: Vector3, way: float) -> void:
	car.global_position = p
	car.rotation = Vector3(0, way, 0)
	car.visible = true
	_body.process_mode = Node.PROCESS_MODE_INHERIT


func buy() -> void:
	var life: Node = town.life
	if mine():
		return
	if life.money < PRICE:
		town.hud.tell("You need %d zł more. It'll wait for you: nobody else can start it." % (PRICE - life.money), "Brakuje ci %d zł. Zaczeka na ciebie: nikt inny nie umie go zapalić." % (PRICE - life.money))
		return
	life.money -= PRICE
	life.told["maluch"] = true
	life.save()
	Sfx.near("coin")
	town.hud.how("maluch")
	life.lead([["Your Maluch", "Twój Maluch"], car.global_position])


func offer(p: Vector3) -> Array:
	if car == null or not mine() or not car.visible or car.global_position.distance_to(p) > 2.6:
		return []
	return ["maluch:in", "Get into the Maluch", "Wsiądź do Malucha"]


func use(_arg: String) -> void:
	var w: CharacterBody3D = town.walker
	if w.ride != "" or not car.visible:
		return
	var t := car.global_transform
	car.visible = false
	_body.process_mode = Node.PROCESS_MODE_DISABLED
	w.global_position = t.origin + Vector3.UP * 0.08
	w.rotation.y = car.rotation.y
	w.mount_up("maluch", 0, model())
	_puff = CPUParticles3D.new()
	_puff.amount = 10
	_puff.lifetime = 1.3
	_puff.direction = Vector3(0, 0.3, 1)
	_puff.initial_velocity_min = 0.4
	_puff.initial_velocity_max = 0.9
	_puff.gravity = Vector3(0, 0.5, 0)
	_puff.scale_amount_min = 0.6
	_puff.scale_amount_max = 1.4
	var m := SphereMesh.new()
	m.radius = 0.09
	m.height = 0.18
	var mt := StandardMaterial3D.new()
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = Color(0.75, 0.75, 0.78, 0.16)
	m.material = mt
	_puff.mesh = m
	_puff.position = Vector3(0.42, 0.22, 1.55)
	w.seat.add_child(_puff)
	town.life.lead([])
	town.hud.refresh()
	Sfx.near("thunk")
	_back = 5.2


func get_out() -> void:
	var w: CharacterBody3D = town.walker
	if w.ride != "maluch":
		return
	var p := w.global_position
	var way := w.rotation.y
	w.get_off()
	_stand(Vector3(p.x, maxf(town.floor_at(p.x, p.z), p.y - 0.4), p.z), way)
	w.step_down(1.25, 2.2)
	town.hud.refresh()
	Sfx.near("thunk")


func honk() -> void:
	Sfx.near("honk", 0.0)
	var w: CharacterBody3D = town.walker
	var to: Vector3 = -w.global_basis.z
	var side: Vector3 = w.global_basis.x
	for f: Node3D in _people():
		var d := f.global_position - w.global_position
		var ahead := d.dot(to)
		var off := d.dot(side)
		if ahead > 0.0 and ahead < 12.0 and absf(off) < 2.4:                 # they step aside
			var q := f.global_position + side * (2.6 * (1.0 if off >= 0.0 else -1.0) - off)
			q.y = town.floor_at(q.x, q.z)
			create_tween().tween_property(f, "global_position", q, 0.7)


## Everybody who might be in the road: those who walk about, and those with a place of their own
func _people() -> Array:
	var out: Array = []
	var s: Node = town.get_node_or_null("Street")
	if s:
		for q: Array in s._walkers + s._strollers:
			if (q[0] as Node3D).visible:
				out.append(q[0])
	return out


func _ahead() -> float:                                                    # how far to whoever's in front (99: nobody)
	var w: CharacterBody3D = town.walker
	var to: Vector3 = -w.global_basis.z
	var side: Vector3 = w.global_basis.x
	var best := 99.0
	var all := _people()
	for k: String in town.life.folk:
		if (town.life.folk[k] as Node3D).visible:
			all.append(town.life.folk[k])
	for f: Node3D in all:
		var d := f.global_position - w.global_position
		var on := d.dot(to) - 1.55
		if on > -0.6 and on < best and absf(d.dot(side)) < 1.25 and absf(d.y) < 3.0:
			best = on
	return best


func _physics_process(dt: float) -> void:
	var w: CharacterBody3D = town.walker
	if w == null or w.ride != "maluch":
		return
	_told = maxf(0.0, _told - dt)
	limit = 99.0
	var p := Vector2(w.global_position.x, w.global_position.z)
	if SPACE.has_point(p):
		limit = 2.6
		if _told <= 0.0 and w.speed > 1.0:
			_told = 60.0
			town.hud.tell("The Rynek is for walkers. Slowly, as slowly as they go!", "Rynek jest dla pieszych. Powoli, tak jak oni!")
	for z: Array in town.head["zebras"]:                                       # slower before a crossing
		if p.distance_to(Vector2(z[0], z[1])) < 11.0:
			limit = minf(limit, 4.5)
	var far := _ahead()
	if far < 9.0:
		limit = minf(limit, maxf(0.0, (far - 1.5) * 1.1))
	if limit < 0.15 and w.speed < 0.3:
		_stuck += dt
		if _stuck > 2.5 and _told <= 0.0:
			_told = 12.0
			town.hud.tell("Somebody's in front of you. Wait, honk with Space, or go back a little.", "Ktoś stoi przed tobą. Zaczekaj, zatrąb spacją albo trochę cofnij.")
	else:
		_stuck = 0.0
	_look(w, dt)
	_putt -= dt * (0.8 + absf(w.speed) * 0.05)
	if _putt <= 0.0:
		_putt = 0.46
		Sfx.near("putt", minf(5.0, absf(w.speed) * 0.5))
	if w.seat:
		w.seat.position.y = 0.010 * sin(Time.get_ticks_msec() * 0.045) * (1.0 if absf(w.speed) < 0.4 else 0.4)          # it shakes, of course
		w.seat.rotation.z = lerpf(w.seat.rotation.z, -w.steer * 0.035 * clampf(absf(w.speed) / 6.0, 0.0, 1.0), minf(1.0, dt * 6.0))
		for n: String in ["wheel0", "wheel1", "wheel2", "wheel3"]:
			var q: Node3D = w.seat.get_node(n)
			q.get_child(0).rotate_x(-w.speed * dt / 0.26)
			if n in ["wheel0", "wheel1"]:
				q.rotation.y = lerpf(q.rotation.y, w.steer * 0.45, minf(1.0, dt * 8.0))


## The eyes: behind it and above; nearer when there's a wall behind
func _look(w: CharacterBody3D, dt: float) -> void:
	var from := w.global_position + Vector3.UP * 1.55
	var want := from + w.global_basis * Vector3(0, 0.95, 5.2)
	var r := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, want, 1, [w.get_rid()]))
	var far := 5.2 if r.is_empty() else clampf(from.distance_to(r["position"]) - 0.35, 1.6, 5.2)
	_back = lerpf(_back, far, minf(1.0, dt * (12.0 if far < _back else 2.5)))
	w.cam.position = Vector3(0, 1.55 + 0.95 * _back / 5.2, _back)
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or absf(w.speed) > 1.0:
		w.cam.rotation.y = lerp_angle(w.cam.rotation.y, 0.0, minf(1.0, dt * 1.5))
		w._pitch = lerpf(w._pitch, -0.10, minf(1.0, dt * 1.5))
		w.cam.rotation.x = w._pitch


## One flat pane, seen from both sides
static func _pane(k: Kit, p: Array, n: Vector3, c: Color) -> void:
	k.pane(p[0], p[1], p[2], p[3], n, c, Kit.GLAZE)


# ------------------------------------------------------------------ the car itself: 3.05 m long, 1.38 wide, its engine at the back. No badge, no maker's name
static func model() -> Node3D:
	var n := Node3D.new()
	var k := Kit.new()
	var c := Color(0.86, 0.24, 0.12)
	var glass := Color(0.12, 0.17, 0.21)
	var steel := Color(0.80, 0.81, 0.83)
	var black := Color(0.07, 0.07, 0.075)
	k.box(Vector3(0, 0.24, 0), Vector3(1.34, 0.50, 2.96), c, Kit.GLAZE, 0.09)
	k.box(Vector3(0, 0.60, -1.00), Vector3(1.26, 0.13, 0.92), c, Kit.GLAZE, 0.06)
	k.box(Vector3(0, 0.60, 1.12), Vector3(1.24, 0.15, 0.66), c, Kit.GLAZE, 0.06)
	var low := [Vector3(-0.625, 0.68, -0.66), Vector3(0.625, 0.68, -0.66), Vector3(0.625, 0.68, 1.18), Vector3(-0.625, 0.68, 1.18)]
	var up := [Vector3(-0.510, 1.25, -0.21), Vector3(0.510, 1.25, -0.21), Vector3(0.510, 1.25, 0.75), Vector3(-0.510, 1.25, 0.75)]
	for i in 4:                                                           # glass all round, leaning in
		var q := (i + 1) % 4
		var nn: Vector3 = ((up[i] - low[i]) as Vector3).cross(low[q] - low[i]).normalized()
		if nn.dot((low[i] + low[q]) * Vector3(0.5, 0, 0.5) - Vector3(0, 0, 0.26)) < 0.0:
			nn = -nn
		_pane(k, [low[i], low[q], up[q], up[i]], nn, glass)
	k.box(Vector3(0, 1.225, 0.27), Vector3(1.05, 0.075, 1.02), c, Kit.GLAZE, 0.035)
	for e: float in [-1.0, 1.0]:
		k.tube([Vector3(e * 0.615, 0.70, -0.65), Vector3(e * 0.505, 1.25, -0.21)], 0.030, c, Kit.GLAZE, 8)
		k.tube([Vector3(e * 0.625, 0.70, 0.36), Vector3(e * 0.515, 1.25, 0.34)], 0.030, c, Kit.GLAZE, 8)
		k.tube([Vector3(e * 0.615, 0.70, 1.17), Vector3(e * 0.505, 1.25, 0.75)], 0.036, c, Kit.GLAZE, 8)
		k.box(Vector3(e * 0.672, 0.30, -0.12), Vector3(0.008, 0.40, 0.92), c.darkened(0.10), Kit.GLAZE, 0.004)          # a door, its handle, a line of chrome
		k.box(Vector3(e * 0.680, 0.62, 0.20), Vector3(0.018, 0.026, 0.12), steel, Kit.METAL, 0.005)
		k.box(Vector3(e * 0.676, 0.50, 0.0), Vector3(0.010, 0.018, 2.60), steel, Kit.METAL, 0.003)
		k.at_ = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(e * 0.47, 0.56, -1.475))                            # round eyes
		k.turn(Vector3.ZERO, [[0.105, -0.02], [0.110, 0.012], [0.090, 0.022], [0.0001, 0.034]], steel, Kit.METAL, 26)
		k.turn(Vector3(0, 0.012, 0), [[0.088, 0.0], [0.070, 0.022], [0.0001, 0.032]], Color(0.98, 0.96, 0.86), Kit.GLOW, 24)
		k.at_ = Transform3D()
		k.box(Vector3(e * 0.47, 0.38, -1.482), Vector3(0.17, 0.05, 0.02), Color(0.95, 0.56, 0.12), Kit.GLAZE, 0.008)
		k.box(Vector3(e * 0.55, 0.42, 1.480), Vector3(0.13, 0.20, 0.03), Color(0.80, 0.08, 0.08), Kit.GLAZE, 0.012)
		k.tube([Vector3(e * 0.62, 0.78, -0.52), Vector3(e * 0.75, 0.84, -0.56)], 0.009, black, Kit.METAL, 6)
		k.ball(Vector3(e * 0.79, 0.86, -0.56), Vector3(0.060, 0.045, 0.022), black, Kit.GLAZE, 12)
	for z: float in [-1.51, 1.51]:
		k.box(Vector3(0, 0.24, z), Vector3(1.36, 0.11, 0.07), steel, Kit.METAL, 0.025)
		k.box(Vector3(0, 0.36, z * 0.995), Vector3(0.42, 0.10, 0.012), Color(0.95, 0.95, 0.93), Kit.PAINT, 0.004)
	for i in 6:                                                            # the slits for the engine's air
		k.box(Vector3(0, 0.755, 0.92 + 0.055 * i), Vector3(0.74, 0.010, 0.022), black, Kit.PAINT, 0.002)
	k.tube([Vector3(-0.38, 1.30, 0.0), Vector3(0.38, 1.30, 0.0)], 0.012, steel, Kit.METAL, 8)          # a roof rack with a suitcase on it
	k.tube([Vector3(-0.38, 1.30, 0.55), Vector3(0.38, 1.30, 0.55)], 0.012, steel, Kit.METAL, 8)
	for e: float in [-0.38, 0.38]:
		k.tube([Vector3(e, 1.31, -0.10), Vector3(e, 1.31, 0.66)], 0.012, steel, Kit.METAL, 8)
	k.box(Vector3(-0.04, 1.325, 0.26), Vector3(0.58, 0.17, 0.42), Color(0.46, 0.29, 0.16), Kit.CLOTH, 0.03)
	for e: float in [-0.20, 0.14]:
		k.box(Vector3(e, 1.322, 0.26), Vector3(0.035, 0.180, 0.43), Color(0.30, 0.18, 0.10), Kit.CLOTH, 0.006)
	k.tube([Vector3(0.40, 0.20, 1.42), Vector3(0.42, 0.20, 1.58)], 0.022, steel.darkened(0.3), Kit.METAL, 10)
	k.put(n)
	for i in 4:
		var h := Node3D.new()
		h.name = "wheel%d" % i
		h.position = Vector3(0.60 * (1.0 if i % 2 == 0 else -1.0), 0.26, -0.92 if i < 2 else 0.92)
		n.add_child(h)
		var q := Kit.new()
		q.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
		q.turn(Vector3(0, -0.075, 0), [[0.0001, 0.0], [0.15, 0.0], [0.245, 0.012], [0.26, 0.04], [0.26, 0.11], [0.245, 0.138], [0.15, 0.15], [0.0001, 0.15]], black, Kit.CLOTH, 26)
		q.turn(Vector3(0, -0.082, 0), [[0.0001, 0.0], [0.045, 0.0], [0.135, 0.014], [0.145, 0.082], [0.135, 0.150], [0.045, 0.164], [0.0001, 0.164]], steel, Kit.METAL, 22)
		for j in 5:
			q.ball(Vector3(cos(TAU * j / 5.0) * 0.085, 0.078, sin(TAU * j / 5.0) * 0.085), Vector3(0.012, 0.008, 0.012), black, Kit.PAINT, 7)
			q.ball(Vector3(cos(TAU * j / 5.0) * 0.085, -0.078, sin(TAU * j / 5.0) * 0.085), Vector3(0.012, 0.008, 0.012), black, Kit.PAINT, 7)
		q.at_ = Transform3D()
		q.put(h)
	return n
