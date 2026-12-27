extends Node3D
## The town bus (/root/Town/Bus; asked): at any of the real stops you buy a ticket (2 zł), choose where to, and look out of the window while it goes along the real streets for a few seconds. The other half of the map is
## loaded behind the last of it. The stop at the arboretum is made up: the real buses don't go that far in. If you've no money the driver takes you anyway.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Places := preload("res://scripts/data/places.gd")
const FARE := 2
## [map, what's there, about where: the nearest stop is taken]
const TO := [["centre", ["The Rynek", "Rynek"], -6.0, 44.0], ["centre", ["Park Roth", "Park Roth"], -170.0, 700.0], ["centre", ["The station", "Dworzec"], 281.0, 125.0], ["centre", ["The castle", "Zamek"], 340.0, -380.0],
	["centre", ["The Strzecha", "Strzecha"], -660.0, -541.0], ["centre", ["Stara Wieś", "Stara Wieś"], -677.0, -618.0], ["centre", ["Ostróg", "Ostróg"], 295.0, -592.0], ["east", ["The arboretum: animals, mushrooms, the maze", "Arboretum: zwierzęta, grzyby, labirynt"], 371.0, -1588.0],
	["centre", ["The swimming pools: H2Ostróg", "Baseny H2Ostróg"], 68.0, -626.5], ["centre", ["SOWA and the observatory", "SOWA i obserwatorium"], -1043.0, 884.0],
	["east", ["The great dam: the flood reservoir", "Wielka zapora: Zbiornik Racibórz Dolny"], -1056.0, 1594.2], ["east", ["The Ulga canal: fishing", "Kanał Ulga: ryby"], -246.0, -1217.0], ["east", ["The bison farm and the ranch", "Zagroda żubrów i ranczo"], 1939.0, 19.0], ["east", ["Brzezie", "Brzezie"], 251.0, 582.0], ["north", ["Łężczok: birds and the great oak", "Łężczok: ptaki i wielki dąb"], 52.6, 66.0], ["south", ["Tworków: the castle and the White Lady", "Tworków: zamek i Biała Dama"], 40.0, 85.6], ["north", ["Rudy: the little railway", "Rudy: kolejka wąskotorowa"], 206.0, 17.6], ["east", ["The Widok hill", "Wzgórze Widok"], 1768.0, 1686.0]]
const OWN_CENTRE := ["H2Ostróg", 68.0, -626.5, PI]            # (made up too, by the car park of the pools)
const OWN := ["Arboretum", 371.0, -1588.0, -PI * 0.5]          # our own stop (town.gd puts it with the others before they're built)
var town: Node3D
var riding := false
var _bus: Node3D
var _cam: Camera3D
var _path: Array = []
var _far := 0.0
var _speed := 0.0
var _t := 0.0
var _to: Array = []
var _wheels: Array[Node3D] = []


static func nearest(stops: Array, x: float, z: float) -> Array:
	var best: Array = []
	for s: Array in stops:
		if best.is_empty() or Vector2(s[1] - x, s[2] - z).length() < Vector2(best[1] - x, best[2] - z).length():
			best = s
	return best


func front(s: Array) -> Vector3:
	var p := Vector2(s[1], s[2]) + Vector2(sin(s[3]), cos(s[3])) * 1.9
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func here(p: Vector3) -> Array:
	var s := nearest(town.head["stops"], p.x, p.z)
	return s if not s.is_empty() and Vector2(s[1] - p.x, s[2] - p.z).length() < 3.4 else []


func offer(p: Vector3) -> Array:
	var s := here(p)
	return [] if s.is_empty() or riding else ["bus:page", "Take the bus from here: %s" % s[0], "Jedź stąd autobusem: %s" % s[0]]


func use(_what: String) -> void:
	if town.walker.ride == "bike":
		town.bikes.get_off()
	town.hud.open("bus")


## Where you can go from here: the places in TO, without the stop you're at
func choices() -> Array:
	var s := here(town.walker.global_position)
	return TO.filter(func(q: Array) -> bool: return q[0] != town.map or s.is_empty() or nearest(town.head["stops"], q[2], q[3])[0] != s[0])


# ------------------------------------------------------------------ the bus
func _model() -> Node3D:
	var n := Node3D.new()
	var k := Kit.new()
	var red := Color(0.80, 0.13, 0.13)
	var cream := Color(0.95, 0.93, 0.86)
	var L := 9.6
	var W := 2.46
	for e: float in [-1.0, 1.0]:                                    # sides: a red skirt, a cream belt, pillars, the edge of the roof
		k.box(Vector3(e * (W * 0.5 - 0.04), 0.32, 0), Vector3(0.08, 0.44, L - 0.3), red, Kit.GLAZE, 0.02)
		k.box(Vector3(e * (W * 0.5 - 0.04), 0.76, 0), Vector3(0.08, 0.40, L - 0.2), cream, Kit.GLAZE, 0.02)
		k.box(Vector3(e * (W * 0.5 - 0.04), 2.36, 0), Vector3(0.08, 0.36, L - 0.2), cream, Kit.GLAZE, 0.02)
		for i in 8:
			k.box(Vector3(e * (W * 0.5 - 0.04), 1.14, -L * 0.5 + 0.35 + i * (L - 0.7) / 7.0), Vector3(0.08, 1.24, 0.12), Color(0.16, 0.17, 0.18), Kit.GLAZE, 0.01)
	for z: float in [-1.0, 1.0]:                                    # front and back
		k.box(Vector3(0, 0.32, z * (L * 0.5 - 0.08)), Vector3(W - 0.04, 0.84, 0.16), red, Kit.GLAZE, 0.05)
		k.box(Vector3(0, 2.36, z * (L * 0.5 - 0.10)), Vector3(W - 0.04, 0.36, 0.16), cream, Kit.GLAZE, 0.05)
		for e: float in [-1.0, 1.0]:
			k.box(Vector3(e * (W * 0.5 - 0.09), 1.14, z * (L * 0.5 - 0.08)), Vector3(0.14, 1.24, 0.14), Color(0.16, 0.17, 0.18), Kit.GLAZE, 0.02)
			k.ball(Vector3(e * 0.88, 0.70, z * (L * 0.5)), Vector3(0.13, 0.10, 0.04), Color(1.0, 0.97, 0.86) if z < 0.0 else Color(0.85, 0.12, 0.10), Kit.GLAZE, 16)
	k.box(Vector3(0, 2.70, 0), Vector3(W, 0.10, L), cream, Kit.GLAZE, 0.05)
	k.box(Vector3(0, 2.62, 0), Vector3(W - 0.2, 0.05, L - 0.3), Color(0.90, 0.89, 0.85), Kit.PAINT, 0.01)
	k.box(Vector3(0, 0.36, 0), Vector3(W - 0.1, 0.08, L - 0.2), Color(0.34, 0.35, 0.37), Kit.CLOTH, 0.01)
	for i in 6:                                                     # seats, two on each side
		var z := -3.0 + i * 1.22
		for e: float in [-1.0, 1.0]:
			k.box(Vector3(e * 0.74, 0.44, z + 0.05), Vector3(0.82, 0.36, 0.10), Color(0.28, 0.29, 0.31), Kit.METAL, 0.02)
			k.box(Vector3(e * 0.74, 0.80, z), Vector3(0.86, 0.10, 0.46), Color(0.14, 0.34, 0.62), Kit.CLOTH, 0.04)
			k.box(Vector3(e * 0.74, 0.88, z + 0.22), Vector3(0.86, 0.62, 0.09), Color(0.14, 0.34, 0.62), Kit.CLOTH, 0.04)
			k.tube([Vector3(e * 0.30, 1.46, z + 0.22), Vector3(e * 0.30, 2.62, z + 0.22)], 0.016, Color(0.95, 0.76, 0.20), Kit.GLAZE, 9)
	for e: float in [-0.30, 0.30]:
		k.tube([Vector3(e, 2.42, -L * 0.42), Vector3(e, 2.42, L * 0.42)], 0.016, Color(0.95, 0.76, 0.20), Kit.GLAZE, 9)
	for i in 4:
		k.box(Vector3(W * 0.5 - 0.02, 0.50 + 0.48 * i, -3.55), Vector3(0.10, 0.40, 1.0), Color(0.30, 0.32, 0.34), Kit.GLAZE, 0.02)
	k.put(n)
	var g := MeshInstance3D.new()                                   # glass all round
	var gb := BoxMesh.new()
	gb.size = Vector3(W - 0.10, 1.22, L - 0.16)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.62, 0.74, 0.80, 0.16)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.roughness = 0.05
	gb.material = gm
	g.mesh = gb
	g.position.y = 1.75
	n.add_child(g)
	for q: Array in [[Vector3(0, 2.54, -L * 0.5 - 0.03), PI], [Vector3(W * 0.5 + 0.03, 2.54, 1.0), PI * 0.5]]:
		var l := Label3D.new()
		l.text = "RACIBÓRZ"
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 64
		l.pixel_size = 0.0036
		l.modulate = red
		l.outline_size = 0
		l.position = q[0]
		l.rotation.y = q[1]
		n.add_child(l)
	for z: float in [-3.0, 2.7]:
		for e: float in [-1.0, 1.0]:
			var w := Node3D.new()
			k = Kit.new()
			k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
			k.turn(Vector3(0, -0.12, 0), [[0.0001, 0.0], [0.24, 0.0], [0.26, 0.02], [0.44, 0.0], [0.46, 0.03], [0.46, 0.21], [0.44, 0.24], [0.26, 0.22], [0.24, 0.24], [0.0001, 0.24]], Color(0.10, 0.10, 0.11), Kit.CLOTH, 28)
			for i in 6:
				k.ball(Vector3(cos(TAU * i / 6.0) * 0.14, -0.13, sin(TAU * i / 6.0) * 0.14), Vector3(0.025, 0.02, 0.025), Color(0.75, 0.75, 0.77), Kit.METAL, 8)
			k.put(w)
			w.position = Vector3(e * (W * 0.5 - 0.16), 0.46, z)
			n.add_child(w)
			_wheels.append(w)
	return n


# ------------------------------------------------------------------ the ride
func ride(to: Array) -> void:
	var life: Node = town.life
	var from := here(town.walker.global_position)
	if from.is_empty():
		return
	_to = to
	var free: bool = life.money < FARE
	if not free:
		life.money -= FARE
	life.minute = minf(life.LATE, life.minute + 12.0)
	life.save()
	var goal: Vector3
	if to[0] == town.map:
		goal = front(nearest(town.head["stops"], to[2], to[3]))
	else:                                                           # towards the other half of the map: just off along the street
		var far := Vector2(from[1], from[2]) + (Vector2(0.0, -town.half) if to[0] == "north" or town.map == "south" else Vector2(0.0, town.half) if to[0] == "south" else (Vector2(town.half, 0.0) if town.map == "centre" else (Vector2(-town.half, 0.0) if town.map == "east" else Vector2(0.0, town.half)))) * 0.6
		var s := nearest(town.head["stops"], clampf(far.x, -town.half * 0.9, town.half * 0.9), clampf(far.y, -town.half * 0.9, town.half * 0.9))
		goal = front(s)
	_path = town.ways.route(front(from), goal)
	if _path.size() < 2:
		_path = [front(from), front(from) + Vector3(0, 0, 30)]
	_bus = _model()
	add_child(_bus)
	_cam = Camera3D.new()
	_bus.add_child(_cam)
	_cam.position = Vector3(0.62, 1.62, 0.55)                       # by the window, on the right
	_cam.rotation = Vector3(-0.04, -0.75, 0)
	_cam.fov = 70.0
	_cam.far = 3500.0
	_cam.near = 0.06
	_far = 0.0
	_speed = 0.0
	_t = 0.0
	riding = true
	town.walker.frozen = true
	town.hud.play(preload("res://scripts/bus_view.gd").new(), true)
	town.hud._page.says(to[1], free)
	_cam.current = true
	_put(0.0, true)
	Sfx.near("bikebell", -8.0)
	Sfx.loop("engine", true, -14.0)


func _at(d: float) -> Vector3:
	for i in _path.size() - 1:
		var l := Vector2(_path[i + 1].x - _path[i].x, _path[i + 1].z - _path[i].z).length()
		if d <= l or i == _path.size() - 2:
			return (_path[i] as Vector3).lerp(_path[i + 1], clampf(d / maxf(l, 0.01), 0.0, 1.0))
		d -= l
	return _path[-1]


func _put(dt: float, now := false) -> void:
	var a := _at(maxf(0.0, _far - 2.6))
	var b := _at(_far + 3.0)
	var d := Vector2(b.x - a.x, b.z - a.z)
	if d.length() < 0.1:
		d = Vector2(0, -1)
	var side := d.normalized().orthogonal() * -0.0
	var p := (a + b) * 0.5 + Vector3(side.x, 0, side.y)
	var ya: float = town.floor_at(a.x, a.z)
	var yb: float = town.floor_at(b.x, b.z)
	var want := Basis.from_euler(Vector3(atan2(yb - ya, 5.6), atan2(-d.x, -d.y), 0.0))
	_bus.basis = want if now else _bus.basis.slerp(want, minf(1.0, dt * 3.0)).orthonormalized()
	var at_ := Vector3(p.x, (ya + yb) * 0.5, p.z)
	_bus.global_position = at_ if now else _bus.global_position.lerp(at_, minf(1.0, dt * 9.0))
	for w in _wheels:
		if is_instance_valid(w):
			w.rotate_x(-_speed * dt / 0.46)


func _process(dt: float) -> void:
	if not riding or _bus == null:
		return
	_t += dt
	_speed = move_toward(_speed, 12.5, dt * 3.0)
	_far += _speed * dt
	_put(dt)
	_cam.v_offset = 0.008 * sin(_t * 19.0) * minf(1.0, _speed / 6.0)
	var whole: float = town.ways.length(_path)
	if _t > 9.5 or _far > whole - 6.0:
		arrive()


func arrive() -> void:
	if not riding:
		return
	riding = false
	Sfx.loop("engine", false)
	town.walker.frozen = false
	town.walker.cam.current = true
	_bus.queue_free()
	_bus = null
	_wheels.clear()
	town.hud.close()
	if _to[0] == town.map:
		var s := nearest(town.head["stops"], _to[2], _to[3])
		var p := front(s)
		town.walker.place(p + Vector3.UP * 0.2, s[3] + PI)
		town.hud.tell("The stop: %s" % s[0], "Przystanek: %s" % s[0])
	else:
		Places.arrive = [_to[0], _to[1], _to[2], _to[3], null, "bus"]
		town.hud.travel(_to[0])
