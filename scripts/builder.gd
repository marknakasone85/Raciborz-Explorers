extends Node3D
## Building things out of boxes and beams, painted by vertex: _begin(), then box(), beam(), quad(), then _finish() makes one mesh of it that you can bump into.
## arboretum.gd extends it. flames(): a fire, for a stove or a hearth. (From The Fight for Racibórz: old_town.gd and spotart.gd.)

const LOG := Color(0.40, 0.30, 0.21)
const PLANK := Color(0.46, 0.36, 0.25)
const DARK := Color(0.10, 0.08, 0.07)

var town: Node3D
var st := SurfaceTool.new()
var blocks: Array = []            # [x, z, how wide]: things to walk round


func _begin() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)


const Marks_ := preload("res://scripts/landmarks.gd")
func _finish(collide := true) -> MeshInstance3D:
	st.generate_normals()
	var m := Marks_.built()
	var mesh := st.commit()
	mesh.surface_set_material(0, m)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)
	if collide:                         # solid from both sides
		var sh := mesh.create_trimesh_shape()
		sh.backface_collision = true
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = sh
		body.add_child(cs)
		mi.add_child(body)
	st.clear()
	_begin()
	return mi


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p in [a, b, c, a, c, d]:
		st.add_vertex(p)


func box(o: Vector3, x: Vector3, z: Vector3, size: Vector3, col: Color) -> void:
	st.set_color(col)
	var a := x * size.x * 0.5
	var b := z * size.z * 0.5
	var u := Vector3.UP * size.y
	var c := [o - a - b, o + a - b, o + a + b, o - a + b]
	quad(c[0] + u, c[1] + u, c[2] + u, c[3] + u)
	quad(c[3], c[2], c[1], c[0])
	for i in 4:
		quad(c[i], c[(i + 1) % 4], c[(i + 1) % 4] + u, c[i] + u)


func beam(a: Vector3, b: Vector3, r: float, col: Color) -> void:
	st.set_color(col)
	town._bar(st, a, b, r)


func ground(x: float, z: float) -> Vector3:
	return Vector3(x, town.floor_at(x, z), z)


static func _puff(size: float, glow: bool) -> Mesh:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	if size > 0.2:                                        # billows and tongues, four of each, instead of round spots (December 2026)
		m.albedo_texture = preload("res://scripts/battle/effects_gen.gd").tex("flames" if glow else "puffs")
		m.particles_anim_h_frames = 2
		m.particles_anim_v_frames = 2
	else:
		m.albedo_texture = _soft()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if glow else BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if glow:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m
	return q


static var _soft_tex: GradientTexture2D
static func _soft() -> GradientTexture2D:
	if _soft_tex == null:
		_soft_tex = GradientTexture2D.new()
		_soft_tex.fill = GradientTexture2D.FILL_RADIAL
		_soft_tex.fill_from = Vector2(0.5, 0.5)
		_soft_tex.fill_to = Vector2(0.5, 0.0)
		_soft_tex.width = 64
		_soft_tex.height = 64
		var g := Gradient.new()
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		_soft_tex.gradient = g
	return _soft_tex


static func flames(n: Node3D, at: Vector3, big: float) -> void:
	var p := CPUParticles3D.new()
	p.amount = int(20 * big) + 8
	p.lifetime = 0.8
	p.preprocess = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.42 * big
	p.direction = Vector3.UP
	p.spread = 12.0
	p.gravity = Vector3(0.3, 1.8 * big, 0)
	p.initial_velocity_min = 0.7 * big
	p.initial_velocity_max = 1.8 * big
	p.scale_amount_min = 0.6 * big
	p.scale_amount_max = 1.5 * big
	var c := Curve.new()
	c.add_point(Vector2(0, 0.5))
	c.add_point(Vector2(0.25, 1.0))
	c.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = c
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1.0, 0.78, 0.35, 0.9), Color(1.0, 0.38, 0.08, 0.7), Color(0.25, 0.08, 0.04, 0.0)])
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	p.color_ramp = g
	p.mesh = _puff(0.5, true)
	p.anim_offset_max = 1.0
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.position = at
	n.add_child(p)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.56, 0.22)
	l.omni_range = 9.0 * big + 3.0
	l.light_energy = 2.2
	l.position = at + Vector3.UP * 0.7
	n.add_child(l)
