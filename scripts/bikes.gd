extends Node3D
## Bicycles (/root/Town/Bikes; asked). Red ones stand in racks round the town: borrow one with F, leave it wherever you like, and it's back in its rack once you've gone. Your own (blue, from Pan Józek)
## waits outside your door every morning, goes a little faster and carries more. Riding: walker.gd _cycle().

const Kit := preload("res://scripts/kit.gd")
const RED := Color(0.82, 0.15, 0.14)
const BLUE := Color(0.13, 0.38, 0.70)
## [where, x, z, which way they stand]
const RACKS := {"centre": [["the Rynek", -13.0, 46.0, 0.3], ["the bakery", -25.5, 4.5, 1.3], ["the castle", 52.0, -386.0, 0.0], ["the station", 392.0, 236.0, 0.9], ["Park Roth", -160.0, 746.0, 0.4], ["the museum", -201.0, -127.0, 0.5], ["the prison tower", 42.0, 322.0, 0.2]],
	"east": [["the zoo", 401.0, -1631.0, 0.4], ["the maze", 462.0, -1909.0, 0.0], ["Obora", -150.0, -1138.0, 0.6], ["the lakes", -554.0, 556.0, 0.0], ["the dam", -1068.0, 1594.6, 0.0]],
	"north": [["Łężczok", 44.0, 70.0, 0.0], ["Rudy", 214.0, 38.0, 0.6]],
	"south": [["the castle", 12.0, 78.0, 0.2]]}
var town: Node3D
var left: Node3D                      # the one you've got off, waiting for you
var own_now := false                  # the one you're on, or have left, is yours
var _wheels: Array[Node3D] = []
var _bars: Node3D
var _turned := 0.0
var _outside := Vector3.ZERO
var _mine: Node3D                     # your own, by your door


func build() -> void:
	for r: Array in RACKS[town.map]:
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3(r[1], town.floor_at(r[1], r[2]), r[2])
		n.rotation.y = r[3]
		var k := Kit.new()
		for i in 3:
			k.tube([Vector3((i - 1) * 0.8 - 0.05, 0, 0.55), Vector3((i - 1) * 0.8 - 0.05, 0.62, 0.55), Vector3((i - 1) * 0.8 - 0.05, 0.70, 0.62), Vector3((i - 1) * 0.8 - 0.05, 0.70, 0.95), Vector3((i - 1) * 0.8 - 0.05, 0.62, 1.02), Vector3((i - 1) * 0.8 - 0.05, 0, 1.02)], 0.022, Color(0.62, 0.64, 0.66), Kit.METAL, 9)
		k.tube([Vector3(-1.1, 0.03, 0.55), Vector3(1.1, 0.03, 0.55)], 0.02, Color(0.62, 0.64, 0.66), Kit.METAL, 8)
		k.tube([Vector3(1.35, 0, 0.8), Vector3(1.35, 2.1, 0.8)], 0.03, Color(0.30, 0.32, 0.34), Kit.METAL, 9)          # a sign with a wheel on it
		k.box(Vector3(1.35, 1.72, 0.80), Vector3(0.44, 0.44, 0.03), Color(0.15, 0.40, 0.72), Kit.PAINT, 0.012)
		for e: float in [-0.1, 0.1]:
			k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(1.35 + e, 1.90, 0.82))
			k.turn(Vector3.ZERO, [[0.060, -0.004], [0.075, -0.004], [0.075, 0.004], [0.060, 0.004]], Color(1, 1, 1), Kit.PAINT, 20)
		k.at_ = Transform3D()
		k.tube([Vector3(1.25, 1.90, 0.825), Vector3(1.31, 2.02, 0.825), Vector3(1.41, 2.02, 0.825), Vector3(1.45, 1.90, 0.825)], 0.007, Color(1, 1, 1), Kit.PAINT, 6)
		k.put(n)
		for i in 2:
			var b := model(RED)
			b.position = Vector3((i * 2 - 1) * 0.8, 0, 0.25)
			b.rotation.z = 0.06
			n.add_child(b)


## A bicycle standing on its wheels at 0,0,0, its front towards -z. Children: "front" (turns with the handlebars; its wheel is "wheel"), "back"
static func model(col: Color) -> Node3D:
	var root := Node3D.new()
	var k := Kit.new()
	var r := 0.33
	var hub := Vector3(0, r, 0.50)
	var crank := Vector3(0, 0.29, 0.06)
	var seat := Vector3(0, 0.80, 0.24)
	var head := Vector3(0, 0.84, -0.36)
	var neck := Vector3(0, 0.66, -0.41)
	for q: Array in [[crank, seat, 0.017], [seat + Vector3(0, -0.07, -0.025), head + Vector3(0, -0.03, 0), 0.016], [crank, neck, 0.019], [neck, head + Vector3(0, 0.03, 0), 0.021]]:
		k.tube([q[0], q[1]], q[2], col, Kit.GLAZE, 10)
	for s: float in [-0.055, 0.055]:
		k.tube([crank + Vector3(s * 0.4, 0, 0), hub + Vector3(s, 0, 0)], 0.009, col, Kit.GLAZE, 7)
		k.tube([seat + Vector3(s * 0.3, -0.06, 0), hub + Vector3(s, 0, 0)], 0.008, col, Kit.GLAZE, 7)
	k.tube([seat, seat + Vector3(0, 0.12, 0.03)], 0.013, Color(0.75, 0.76, 0.78), Kit.METAL, 8)
	k.ball(seat + Vector3(0, 0.145, 0.06), Vector3(0.085, 0.030, 0.105), Color(0.36, 0.21, 0.12), Kit.CLOTH, 18)
	k.ball(seat + Vector3(0, 0.145, -0.05), Vector3(0.034, 0.024, 0.090), Color(0.36, 0.21, 0.12), Kit.CLOTH, 14)
	k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), crank)
	k.turn(Vector3(0, -0.045, 0), [[0.050, 0.0], [0.082, 0.0], [0.082, 0.006], [0.050, 0.006]], Color(0.72, 0.73, 0.75), Kit.METAL, 26)
	k.at_ = Transform3D()
	for s: float in [-1.0, 1.0]:                                      # cranks and pedals
		var e := crank + Vector3(s * 0.075, 0.13 * s, 0.09 * s)
		k.tube([crank + Vector3(s * 0.05, 0, 0), e], 0.009, Color(0.72, 0.73, 0.75), Kit.METAL, 7)
		k.box(e + Vector3(s * 0.05, -0.012, 0), Vector3(0.09, 0.024, 0.065), Color(0.10, 0.10, 0.11), Kit.PAINT, 0.006)
	k.tube([hub + Vector3(0.045, 0.04, 0), crank + Vector3(0.045, 0.08, 0)], 0.005, Color(0.2, 0.2, 0.2), Kit.METAL, 5)
	k.tube([hub + Vector3(0.045, -0.04, 0), crank + Vector3(0.045, -0.08, 0)], 0.005, Color(0.2, 0.2, 0.2), Kit.METAL, 5)
	_guard(k, hub, r, 0.4, 2.7, col)
	k.box(hub + Vector3(0, r + 0.10, 0.06), Vector3(0.15, 0.014, 0.34), Color(0.24, 0.25, 0.27), Kit.METAL, 0.005)          # the carrier
	for s: float in [-0.06, 0.06]:
		k.tube([hub + Vector3(s, 0, 0), hub + Vector3(s, r + 0.10, 0.14)], 0.006, Color(0.24, 0.25, 0.27), Kit.METAL, 6)
	k.ball(hub + Vector3(0, r + 0.05, 0.27), Vector3(0.03, 0.022, 0.012), Color(0.85, 0.10, 0.08), Kit.GLAZE, 10)
	k.put(root)
	var back := _wheel(r)
	back.name = "back"
	back.position = hub
	root.add_child(back)
	var f := Node3D.new()
	f.name = "front"
	f.position = head
	root.add_child(f)
	k = Kit.new()
	var axle := Vector3(0, r, -0.56) - head
	for s: float in [-0.05, 0.05]:
		k.tube([Vector3(s * 0.7, -0.18, -0.04), Vector3(s, -0.28, -0.07), axle + Vector3(s, 0, 0)], [0.014, 0.012, 0.009], col, Kit.GLAZE, 8)
	k.tube([Vector3(0, -0.18, -0.04), Vector3(0, 0.22, 0.02)], 0.013, Color(0.75, 0.76, 0.78), Kit.METAL, 9)
	k.tube([Vector3(-0.28, 0.28, 0.16), Vector3(-0.24, 0.28, 0.05), Vector3(-0.12, 0.24, 0.0), Vector3(0, 0.22, 0.0), Vector3(0.12, 0.24, 0.0), Vector3(0.24, 0.28, 0.05), Vector3(0.28, 0.28, 0.16)], 0.011, Color(0.80, 0.81, 0.83), Kit.METAL, 9)
	for s: float in [-1.0, 1.0]:
		k.tube([Vector3(s * 0.268, 0.28, 0.10), Vector3(s * 0.288, 0.28, 0.21)], 0.017, Color(0.36, 0.21, 0.12), Kit.CLOTH, 10)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(-0.17, 0.27, 0.035))          # the bell
	k.turn(Vector3.ZERO, [[0.026, 0.0], [0.025, 0.012], [0.016, 0.021], [0.0001, 0.024]], Color(0.90, 0.88, 0.80), Kit.METAL, 16)
	k.at_ = Transform3D()
	_guard(k, axle, r, 0.9, 2.5, col)
	k.ball(Vector3(0, 0.02, -0.10), Vector3(0.040, 0.040, 0.034), Color(0.95, 0.93, 0.84), Kit.GLAZE, 14)          # the lamp, and a wicker basket
	var w := Color(0.70, 0.50, 0.27)
	for y in 6:
		var a := 0.135 + 0.006 * y
		var pts: Array = []
		for i in 17:
			var g := TAU * i / 16.0
			pts.append(Vector3(cos(g) * a * 1.15, 0.0 + y * 0.036, -0.27 + sin(g) * a * 0.86))
		k.tube(pts, 0.011 if y < 5 else 0.015, w.darkened(0.12 * float(y % 2)), Kit.WOOD, 7)
	k.box(Vector3(0, -0.012, -0.27), Vector3(0.27, 0.014, 0.20), w.darkened(0.2), Kit.WOOD, 0.004)
	for i in 14:
		var g := TAU * i / 14.0
		k.tube([Vector3(cos(g) * 0.150, -0.005, -0.27 + sin(g) * 0.112), Vector3(cos(g) * 0.19, 0.185, -0.27 + sin(g) * 0.142)], 0.006, w, Kit.WOOD, 5)
	k.put(f)
	var fw := _wheel(r)
	fw.name = "wheel"
	fw.position = axle
	f.add_child(fw)
	return root


static func _guard(k: Kit, hub: Vector3, r: float, from: float, to: float, col: Color) -> void:
	var pts: Array = []
	for i in 9:
		var a := lerpf(from, to, i / 8.0)
		pts.append(hub + Vector3(0, sin(a), cos(a)) * (r + 0.028))
	k.tube(pts, 0.017, col.lightened(0.1), Kit.GLAZE, 7)


static var _wheel_mesh: Mesh
static func _wheel(r: float) -> Node3D:
	if _wheel_mesh == null:
		var k := Kit.new()
		for q: Array in [[r - 0.016, 0.017, Color(0.10, 0.10, 0.10), Kit.CLOTH], [r - 0.040, 0.010, Color(0.80, 0.81, 0.83), Kit.METAL]]:
			var pts: Array = []
			for i in 33:
				pts.append(Vector3(0, sin(TAU * i / 32.0), cos(TAU * i / 32.0)) * float(q[0]))
			k.tube(pts, q[1], q[2], q[3], 9)
		for i in 14:
			var a := TAU * i / 14.0
			k.tube([Vector3(0.02 * (1 if i % 2 == 0 else -1), 0, 0), Vector3(0, sin(a), cos(a)) * (r - 0.04)], 0.0022, Color(0.75, 0.76, 0.78), Kit.METAL, 4)
		k.tube([Vector3(-0.045, 0, 0), Vector3(0.045, 0, 0)], 0.018, Color(0.70, 0.71, 0.73), Kit.METAL, 10)
		_wheel_mesh = k.mesh()
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = _wheel_mesh
	n.add_child(mi)
	return n


# ------------------------------------------------------------------ getting on and off
## Where they stand: [name, where you'd stand to take one]
func stands() -> Array:
	return RACKS[town.map].map(func(r: Array) -> Array: return [r[0], Vector3(r[1], town.floor_at(r[1], r[2]), r[2]) + Vector3(0, 0, -0.4).rotated(Vector3.UP, r[3])])


## The nearest rack
func rack(p: Vector3) -> Vector3:
	var best := Vector3.INF
	for r: Array in RACKS[town.map]:
		var q := Vector3(r[1], p.y, r[2])
		if best == Vector3.INF or q.distance_to(p) < best.distance_to(p):
			best = q
	return best


## [what, English, Polish] for the button, or []
func offer(p: Vector3) -> Array:
	if left and left.global_position.distance_to(p) < 2.4:
		return ["bike:left", "Get on the bicycle", "Wsiądź na rower"]
	if _mine and _mine.visible and _mine.global_position.distance_to(p) < 2.4:
		return ["bike:mine", "Get on your bicycle", "Wsiądź na swój rower"]
	for r: Array in RACKS[town.map]:
		if Vector2(r[1] - p.x, r[2] - p.z).length() < 2.8:
			return ["bike:rack", "Borrow a bicycle", "Pożycz rower"]
	return []


func get_on(which: String) -> void:
	var w: CharacterBody3D = town.walker
	if which == "left":
		w.global_position = left.global_position + Vector3.UP * 0.05
		w.rotation.y = left.rotation.y
	else:
		own_now = which == "mine"
		if which == "mine":
			w.global_position = _mine.global_position + Vector3.UP * 0.05
			_mine.visible = false
	_gone()
	var m := model(BLUE if own_now else RED)
	w.mount_up("bike", 0, m)
	_wheels = [m.get_node("back"), m.get_node("front/wheel")]
	_bars = m.get_node("front")
	var H := preload("res://scripts/hands.gd")                 # your own hands on the grips
	var worn: Array = H.dressed(town)
	for e: float in [1.0, -1.0]:
		var grip := Vector3(e * 0.278, 0.283, 0.155)
		var along := Vector3(e * 0.18, 0.0, 1.0).normalized()          # the grip's own line; the palm lies on top of it
		var fist := MeshInstance3D.new()
		fist.mesh = H.fist(e, worn[1], 0.017)
		fist.transform = Transform3D(Basis(Vector3.UP, -along, Vector3.UP.cross(-along)), grip)
		_bars.add_child(fist)
		var arm := MeshInstance3D.new()
		arm.mesh = H.sleeve(worn[0], worn[1])
		arm.transform = H.between(grip + Vector3(e * 0.10, 0.10, 0.46), grip + Vector3(e * 0.012, 0.030, 0.070))
		_bars.add_child(arm)
	town.hud.refresh()
	bell()


func _gone() -> void:
	if left:
		left.queue_free()
	left = null


## Off, and the bicycle stays where you were (or at `at`: outside a door you've ridden up to)
func get_off(at := Vector3.INF) -> void:
	var w: CharacterBody3D = town.walker
	if w.ride != "bike":
		return
	w.get_off()
	_gone()
	left = model(BLUE if own_now else RED)
	add_child(left)
	var p: Vector3 = at if at != Vector3.INF else w.global_position
	left.global_position = Vector3(p.x, town.floor_at(p.x, p.z), p.z)
	left.rotation = Vector3(0, w.rotation.y, 0.10)
	if at == Vector3.INF:
		w.step_down(0.75, 1.2)
	_wheels.clear()


func bell() -> void:
	Sfx.near("bikebell")


## Your own by your door: in the morning, and whenever you've gone off and left it far behind
func bring_home() -> void:
	if not town.flat:
		return
	if town.life.told.has("own_bike"):
		if _mine == null:
			_mine = model(BLUE)
			add_child(_mine)
			var p: Vector3 = town.flat.to_global(town.flat.at(town.flat.s * 1.0, 0.0, -1.5))
			_mine.global_position = Vector3(p.x, town.floor_at(p.x, p.z), p.z)
			_mine.global_rotation = Vector3(0, town.flat.global_rotation.y + PI * 0.5, 0.08)
		_mine.visible = not (own_now and (left != null or town.walker.ride == "bike"))


func _process(dt: float) -> void:
	var w: CharacterBody3D = town.walker
	if w.ride == "bike" and town.rooms:
		if town.rooms.inside(w.global_position + Vector3.UP * 0.5) != "":          # not indoors: you get off at the door, and it waits outside
			var p: Vector3 = _outside
			get_off(p)
			w.place(p + Vector3.UP * 0.1, w.rotation.y)
			w.step_down(0.75, 1.2)
			return
		_outside = w.global_position - (-w.global_basis.z) * 0.9
	if w.ride == "bike" and not _wheels.is_empty():
		for q in _wheels:
			q.rotate_x(-w.speed * dt / 0.33)
		_turned = lerpf(_turned, clampf(w.steer * 0.35, -0.5, 0.5), minf(1.0, dt * 8.0))
		_bars.rotation.y = _turned
		if w.seat:
			w.seat.rotation.z = _turned * clampf(w.speed / 8.0, 0.0, 1.0) * 0.35
	elif left and left.global_position.distance_to(w.global_position) > 90.0:
		_gone()
		bring_home()
