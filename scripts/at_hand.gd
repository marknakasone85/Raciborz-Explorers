extends Node3D
## Your hands (hangs on your camera): work(what, seconds) at a task (doing.gd: the tool, the movement, the sound), bite(food) to eat something. Nothing in them otherwise.
## Tools are made of _part()s: box, cyl, ball. (From The Fight for Racibórz: arms.gd, without its weapons.)

const Hands := preload("res://scripts/hands.gd")

var town: Node3D
var cam: Camera3D
var doing: Node3D                 # your hands at a task, made the first time


func _process(dt: float) -> void:
	_eating(dt)


func work(what: String, seconds: float) -> void:
	if what == "":
		if doing:
			doing.stop()
		return
	if doing == null:
		doing = preload("res://scripts/doing.gd").new()
		doing.arms = self
		cam.add_child(doing)
	doing.start(what, seconds)


## Eating: it comes up in your fist, three bites, gone. what: a mesh, or null for a giant pieróg
var _snack: Node3D
var _snack_mesh: MeshInstance3D
var _food: Mesh
var _snack_t := -1.0
var _bites := 0
func bite(what: Mesh = null) -> void:
	if _snack_t >= 0.0:
		return
	if _snack == null:
		_snack = Node3D.new()
		cam.add_child(_snack)
		_snack_mesh = MeshInstance3D.new()
		_snack.add_child(_snack_mesh)
		_glove(_snack)
	_food = what
	_snack_mesh.rotation = Vector3(0.75, 0.25, 0.0) if what == null else Vector3(0.2, 0.4, 0.0)
	_snack_mesh.position = Vector3(-0.06, 0.09, -0.05)
	_snack_t = 0.0
	_bites = 0


func _eating(dt: float) -> void:
	if _snack_t < 0.0:
		return
	_snack_t += dt
	var t := _snack_t
	var up := smoothstep(0.0, 0.35, t) - smoothstep(2.75, 3.1, t)
	var near := 0.0
	for i in 3:
		near = maxf(near, 1.0 - absf(t - 0.85 - i * 0.75) / 0.28)
		if _bites == i and t > 0.85 + i * 0.75:
			_bites += 1
			Sfx.near("eat")
	_snack_mesh.mesh = _food if _food else preload("res://scripts/pierogi.gd").mesh(_bites)
	_snack_mesh.scale = Vector3.ONE * (0.8 if _food == null else [1.0, 0.8, 0.55, 0.001][_bites])
	_snack.visible = t < 3.1
	_snack.position = Vector3(0.15, lerpf(-0.75, -0.27, up), -0.62) + Vector3(-0.09, 0.10, 0.20) * smoothstep(0.0, 1.0, near)
	if t > 3.1:
		_snack_t = -1.0


# ------------------------------------------------------------------ making tools
## What tools are made of (tool.gdshader): [colour, how rough, how much metal, what it is: 1 wood, 2 metal, 3 leather and cloth]
const STUFF := {"steel": [Color(0.56, 0.57, 0.58), 0.38, 0.80, 2], "dark": [Color(0.090, 0.093, 0.100), 0.40, 0.62, 2], "wood": [Color(0.36, 0.21, 0.11), 0.52, 0.0, 1],
	"ash": [Color(0.58, 0.43, 0.26), 0.62, 0.0, 1], "leather": [Color(0.19, 0.10, 0.055), 0.72, 0.0, 3], "brass": [Color(0.80, 0.58, 0.24), 0.28, 0.9, 2], "tan": [Color(0.38, 0.33, 0.23), 0.62, 0.05, 0],
	"red": [Color(0.72, 0.05, 0.09), 0.85, 0.0, 3], "white": [Color(0.9, 0.9, 0.88), 0.85, 0.0, 3], "cord": [Color(0.75, 0.68, 0.52), 0.9, 0.0, 3], "stone": [Color(0.55, 0.52, 0.47), 0.95, 0.0, 0], "olive": [Color(0.20, 0.23, 0.12), 0.62, 0.1, 0],
	"skin": [Color(0.72, 0.52, 0.42), 0.6, 0.0, 0], "sleeve": [Color(0.20, 0.23, 0.20), 0.95, 0.0, 3]}
static var _mats := {}
static func _mat(k: String) -> Material:
	if _mats.has(k):
		return _mats[k]
	if k == "trace":                                         # red-hot, and other things that glow by themselves
		var t := StandardMaterial3D.new()
		t.albedo_color = Color(1.0, 0.85, 0.5)
		t.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mats[k] = t
		return t
	var d: Array = STUFF[k]
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/tool.gdshader")
	m.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
	m.set_shader_parameter("colour", Vector3(d[0].r, d[0].g, d[0].b))
	m.set_shader_parameter("rough", d[1])
	m.set_shader_parameter("metal", d[2])
	m.set_shader_parameter("kind", d[3])
	_mats[k] = m
	return m


## A box with its edges taken off, so that they catch the light
static var _boxes := {}
static func bevelled(size: Vector3) -> Mesh:
	var key := size.snappedf(0.0002)
	if _boxes.has(key):
		return _boxes[key]
	var c := minf(0.0055, minf(size.x, minf(size.y, size.z)) * 0.17)
	if c < 0.0009:
		var b := BoxMesh.new()
		b.size = size
		_boxes[key] = b
		return b
	var h := size * 0.5
	var i := h - Vector3.ONE * c
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(p: Array) -> void:
		var n: Vector3 = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
		if n.dot(p[0] + p[2]) < 0.0:                      # (always looking out)
			p = [p[0], p[3], p[2], p[1]]
			n = -n
		st.set_normal(n)
		for k: int in [0, 2, 1, 0, 3, 2]:
			st.add_vertex(p[k])
	for ax in 3:
		var u := (ax + 1) % 3
		var v := (ax + 2) % 3
		for s: float in [-1.0, 1.0]:
			var p := []
			for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var w := Vector3.ZERO
				w[ax] = h[ax] * s
				w[u] = i[u] * q[0]
				w[v] = i[v] * q[1]
				p.append(w)
			quad.call(p)
		for s: float in [-1.0, 1.0]:                          # the twelve edges
			for t: float in [-1.0, 1.0]:
				var a := Vector3.ZERO
				a[ax] = h[ax] * s
				a[u] = i[u] * t
				var b := Vector3.ZERO
				b[ax] = i[ax] * s
				b[u] = h[u] * t
				var d := Vector3.ZERO
				d[v] = i[v]
				quad.call([a - d, a + d, b + d, b - d])
	for sx: float in [-1.0, 1.0]:                             # and the eight corners
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var a := Vector3(h.x * sx, i.y * sy, i.z * sz)
				var b := Vector3(i.x * sx, h.y * sy, i.z * sz)
				var d := Vector3(i.x * sx, i.y * sy, h.z * sz)
				st.set_normal(Vector3(sx, sy, sz).normalized())
				for q: Vector3 in ([a, b, d] if sx * sy * sz < 0.0 else [a, d, b]):
					st.add_vertex(q)
	_boxes[key] = st.commit()
	return _boxes[key]


func _part(to: Node3D, shape: String, size: Vector3, at: Vector3, turn: Vector3, mat: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	match shape:
		"box":
			mi.mesh = bevelled(size)
		"cyl":
			var c := CylinderMesh.new()
			c.bottom_radius = size.x
			c.height = size.y
			c.top_radius = size.z
			c.radial_segments = 18
			c.rings = 1
			mi.mesh = c
		"ball":
			var s := SphereMesh.new()
			s.radius = size.x
			s.height = size.y * 2.0
			mi.mesh = s
			mi.scale.z = size.z / size.x
	mi.material_override = _mat(mat)
	mi.position = at
	mi.rotation = turn
	if to:
		to.add_child(mi)
	return mi


## A right hand round a handle that goes up, with its sleeve
func _glove(m: Node3D, _id := "") -> void:
	var up := Vector3(0, 0.98, -0.2).normalized()
	var palm := Vector3(0.80, 0.0, 0.60)
	palm = (palm - up * palm.dot(up)).normalized()
	var g := Vector3(0, -0.01, 0)
	var f := MeshInstance3D.new()
	f.mesh = Hands.fist(1.0, _worn()[1], 0.017)
	f.transform = Transform3D(Basis(palm, up, palm.cross(up)), g)
	m.add_child(f)
	var wrist := g + palm * 0.030 - up * 0.030
	var elbow := g + Vector3(0.13, -0.24, 0.36)
	wrist += (elbow - wrist).normalized() * 0.012
	var a := MeshInstance3D.new()
	a.mesh = Hands.sleeve(_worn()[0], _worn()[1])
	a.transform = Hands.between(elbow, wrist)
	m.add_child(a)


var _wear: Array = []
func _worn() -> Array:
	if _wear.is_empty():
		_wear = Hands.dressed(town)
	return _wear
