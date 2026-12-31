extends RefCounted
## Longer hair for girls and women (the heads' own hair lies close: from far away Ola looked bald): pigtails, a ponytail, loose over the shoulders, a bun. Hangs from the head (folk.gd _head; metres from the bottom of it, the front is -z).
##   give(f, "pigtails", colour): once more with another style or colour as often as you like; "" takes it away.

const F := preload("res://scripts/folk.gd")
static var _made := {}


static func give(f: Node3D, how: String, c: Color) -> void:
	if f.has_meta("locks") and is_instance_valid(f.get_meta("locks")):
		var was: Node = f.get_meta("locks")
		f.remove_meta("locks")
		was.get_parent().remove_child(was)
		was.free()
	f.set_meta("hair_how", how)
	if how == "":
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh(how, c)
	mi.layers = 4
	f._head.add_child(mi)
	f.set_meta("locks", mi)


static func _ring(at: Vector3, rx: float, rz: float, c: Color, shade := 1.0) -> Array:
	return [at, Vector3(rx, 0, 0), Vector3(0, 0, -rz), Color(c.r * shade, c.g * shade, c.b * shade, F.A_HAIR)]


static func _mesh(how: String, c: Color) -> Mesh:
	var key := how + c.to_html()
	if _made.has(key):
		return _made[key]
	var t: SurfaceTool = F._new()
	var band := Color(0.86, 0.16, 0.22)
	match how:
		"pigtails":
			for s: float in [-1.0, 1.0]:
				F._loft(t, F._smooth([_ring(Vector3(s * 0.070, 0.212, 0.040), 0.014, 0.020, c, 0.9), _ring(Vector3(s * 0.092, 0.216, 0.046), 0.013, 0.016, c), _ring(Vector3(s * 0.112, 0.202, 0.050), 0.026, 0.028, c, 1.06), _ring(Vector3(s * 0.128, 0.150, 0.050), 0.031, 0.034, c),
					_ring(Vector3(s * 0.130, 0.085, 0.044), 0.026, 0.029, c, 0.94), _ring(Vector3(s * 0.122, 0.030, 0.034), 0.014, 0.016, c, 1.05), _ring(Vector3(s * 0.116, 0.006, 0.028), 0.003, 0.004, c)], 2), 12, true, 0.10)
				F._ball(t, Vector3(s * 0.094, 0.215, 0.046), Vector3(0.012, 0.022, 0.022), band, 12)
		"ponytail":
			F._loft(t, F._smooth([_ring(Vector3(0, 0.226, 0.092), 0.026, 0.020, c, 0.9), _ring(Vector3(0, 0.236, 0.124), 0.018, 0.018, c), _ring(Vector3(0, 0.222, 0.150), 0.030, 0.026, c, 1.06), _ring(Vector3(0.006, 0.150, 0.168), 0.036, 0.030, c),
				_ring(Vector3(0.014, 0.060, 0.158), 0.032, 0.026, c, 0.94), _ring(Vector3(0.020, -0.030, 0.140), 0.018, 0.016, c, 1.05), _ring(Vector3(0.022, -0.060, 0.134), 0.004, 0.004, c)], 2), 14, true, 0.10)
			F._ball(t, Vector3(0, 0.235, 0.124), Vector3(0.022, 0.022, 0.012), band, 12)
			for s: float in [-1.0, 1.0]:                                      # and a strand in front of each ear
				F._loft(t, F._smooth([_ring(Vector3(s * 0.070, 0.205, -0.030), 0.006, 0.014, c), _ring(Vector3(s * 0.080, 0.160, -0.026), 0.007, 0.012, c, 1.05), _ring(Vector3(s * 0.080, 0.105, -0.022), 0.005, 0.008, c, 0.95), _ring(Vector3(s * 0.077, 0.078, -0.020), 0.001, 0.002, c)], 2), 8, true)
		"long":
			for s: float in [-1.0, 1.0]:
				F._loft(t, F._smooth([_ring(Vector3(s * 0.050, 0.236, -0.030), 0.014, 0.040, c, 0.95), _ring(Vector3(s * 0.074, 0.200, -0.012), 0.012, 0.052, c, 1.05), _ring(Vector3(s * 0.086, 0.140, 0.004), 0.014, 0.056, c), _ring(Vector3(s * 0.092, 0.060, 0.012), 0.018, 0.056, c, 0.94),
					_ring(Vector3(s * 0.098, -0.030, 0.004), 0.022, 0.050, c, 1.04), _ring(Vector3(s * 0.100, -0.100, -0.018), 0.018, 0.036, c, 0.96), _ring(Vector3(s * 0.096, -0.135, -0.026), 0.006, 0.014, c)], 2), 16, true, 0.07)
			F._loft(t, F._smooth([_ring(Vector3(0, 0.215, 0.080), 0.066, 0.034, c, 0.95), _ring(Vector3(0, 0.150, 0.096), 0.082, 0.034, c, 1.04), _ring(Vector3(0, 0.060, 0.098), 0.090, 0.030, c), _ring(Vector3(0, -0.040, 0.100), 0.096, 0.030, c, 0.95), _ring(Vector3(0, -0.120, 0.106), 0.086, 0.024, c, 1.04),
				_ring(Vector3(0, -0.150, 0.108), 0.050, 0.010, c)], 2), 22, true, 0.06)
		"bun":
			F._ball(t, Vector3(0, 0.248, 0.098), Vector3(0.044, 0.040, 0.038), Color(c.r * 0.95, c.g * 0.95, c.b * 0.95, F.A_HAIR), 18)
			F._ball(t, Vector3(0, 0.234, 0.078), Vector3(0.036, 0.026, 0.026), band.darkened(0.45), 14)
	_made[key] = F._done(t)
	return _made[key]
