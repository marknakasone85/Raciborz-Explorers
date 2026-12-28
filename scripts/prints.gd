extends MultiMeshInstance3D
## Footprints, and puddles to splash in (/root/Town/Prints; 28 December 2026, the footprints after Hold the Line): deep ones in snow, all day long, yours and other people's, so you can follow somebody; wet ones on stone after a puddle or a swim.
## All of them are one mesh, drawn once ("prints" in made.gd); the oldest are used again. stepped(): walker.gd, every step of yours.

const Made := preload("res://scripts/data/made.gd")
const Lido := preload("res://scripts/lido.gd")
const N := [260, 600, 1000]
var town: Node3D
var puddles := 0                         # how many you've jumped into today
var _mat: ShaderMaterial
var _i := 0
var _n := 0
var _laid := 0
var _t := 0.0
var _clock := 0.0
var _side := 1.0
var _soles := 0                          # so many more wet steps
var _others := {}                        # somebody else -> where their last print is
var _air := 0.0
var _next := 0.0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var b := BoxMesh.new()
	b.size = Vector3(0.15, 0.22, 0.34)
	_mat = ShaderMaterial.new()
	_mat.shader = Made.shader("prints")
	_mat.render_priority = -10
	b.material = _mat
	_n = N[Settings.quality]
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = b
	multimesh.instance_count = _n
	multimesh.visible_instance_count = 0
	custom_aabb = AABB(Vector3(-2500, -200, -2500), Vector3(5000, 500, 5000))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _outside(p: Vector3) -> bool:
	return absf(p.y - town.height(p.x, p.z)) < 0.35 and not (town.rooms and town.rooms.inside(p + Vector3.UP * 0.5) != "")


## Your foot has come down
func stepped(hard := false) -> void:
	var w: CharacterBody3D = town.walker
	var p := w.global_position
	_side = -_side
	if town.wet > 0.0 and town.puddle(p.x, p.z) and _outside(p):
		splash(p, 1.5 if hard else 0.55)
		_soles = 12
		if hard or _next <= 0.0:
			_next = 3.0
			puddles += 1
			if puddles == 1:
				town.hud.tell("Splash! It rained in the night. Jump in with Space!", "Chlup! W nocy padało. Skacz do kałuż spacją!")
			elif puddles == 10:
				town.hud.tell("Ten puddles! Grandma would ask where your wellies are.", "Dziesięć kałuż! Babcia zapytałaby, gdzie masz kalosze.")
		return
	if _mat == null:
		return
	var f := Vector3(w.velocity.x, 0, w.velocity.z)
	if f.length() < 0.4 or w.ride != "":
		return
	if town.season == "winter" and _outside(p):
		_lay(p, f.normalized(), _side, 1.0, 900.0, 3.0)
		_lay(p - f.normalized() * 0.80, f.normalized(), -_side, 1.0, 900.0, 3.0)          # (a step on the screen is a long one: the other foot was between)
	elif _soles > 0:
		_soles -= 1
		_lay(p, f.normalized(), _side, clampf(_soles / 9.0, 0.12, 0.9), 26.0, 1.0)
		_lay(p - f.normalized() * 0.80, f.normalized(), -_side, clampf(_soles / 9.0, 0.12, 0.9), 26.0, 1.0)


func soak() -> void:                       # out of the pool
	_soles = 16


func splash(p: Vector3, big: float) -> void:
	Sfx.at("splash", p, -7.0 if big > 1.0 else -15.0)
	if DisplayServer.get_name() == "headless":
		return
	var c := CPUParticles3D.new()
	c.one_shot = true
	c.explosiveness = 0.95
	c.amount = int(26 * big) + 6
	c.lifetime = 0.6
	c.direction = Vector3.UP
	c.spread = 62.0
	c.initial_velocity_min = 0.9
	c.initial_velocity_max = 2.6 * sqrt(big)
	c.gravity = Vector3(0, -9.8, 0)
	c.scale_amount_min = 0.35
	c.scale_amount_max = 0.8
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	c.emission_sphere_radius = 0.16
	c.mesh = Lido._drop()
	town.add_child(c)
	c.global_position = p + Vector3.UP * 0.05
	c.emitting = true
	get_tree().create_timer(1.2).timeout.connect(c.queue_free)


func _process(dt: float) -> void:
	_clock += dt
	_next -= dt
	var w: CharacterBody3D = town.walker
	if w == null:
		return
	if w.is_on_floor():
		if _air > 0.25 and w.ride == "":
			stepped(true)                   # (a jump, and down with both feet)
		_air = 0.0
	else:
		_air += dt
	_t -= dt
	if _t > 0.0 or _mat == null:
		return
	_t = 0.12
	_mat.set_shader_parameter("now", _clock)
	if town.sun:
		_mat.set_shader_parameter("sun", town.sun.global_basis.z)
	if town.season != "winter":
		return
	var s: Node = town.get_node_or_null("Street")
	if s == null:
		return
	for q: Array in s._walkers + s._strollers:                    # the others leave theirs, too
		var n: Node3D = q[0]
		if not is_instance_valid(n):
			continue
		var p := n.global_position
		if p.distance_squared_to(w.global_position) > 1600.0 or not n.visible:
			_others.erase(n)
			continue
		var was: Array = _others.get(n, [p, 1.0])
		var d: Vector3 = p - was[0]
		d.y = 0.0
		if d.length() > 0.68:
			was = [p, -float(was[1])]
			if d.length() < 2.0 and _outside(p):
				_lay(p, d.normalized(), was[1], 0.9, 600.0, 3.0)
		_others[n] = was


func _lay(p: Vector3, f: Vector3, side: float, strong: float, life: float, kind: float) -> void:
	var e := 0.4
	var up := Vector3(town.height(p.x - e, p.z) - town.height(p.x + e, p.z), 2.0 * e, town.height(p.x, p.z - e) - town.height(p.x, p.z + e)).normalized() if kind > 2.5 else Vector3.UP
	var z := -(f - up * f.dot(up)).normalized()
	z = z.rotated(up, -side * 0.12)
	var x := up.cross(z).normalized()
	multimesh.set_instance_transform(_i, Transform3D(Basis(x, up, z), p + x * side * 0.10))
	multimesh.set_instance_custom_data(_i, Color(_clock, life, strong * side, kind))
	_i = (_i + 1) % _n
	_laid += 1
	multimesh.visible_instance_count = mini(_laid, _n)
