extends RefCounted
## Makes things with round edges (asked: not "too blocky and flat", and nothing heavy): boxes whose edges catch the light, turned shapes, cushions, balls, tubes, all in one mesh.
##   var k := Kit.new()
##   k.box(Vector3(0, 0, 0), Vector3(1, 0.1, 0.5), Color(...), Kit.WOOD)      the middle of its foot, how big
##   k.turn(at, [[r, y], [r, y, colour]...], colour, Kit.GLAZE)                like clay on a wheel
##   k.mesh()
## `at_` turns and moves everything that comes after. What a thing's made of is its colour's alpha: shaders/thing.gdshader.

const PAINT := 1.0
const WOOD := 0.9
const CLOTH := 0.8
const METAL := 0.7
const GLAZE := 0.6
const BAKED := 0.5
const SOFT := 0.4
const GLOW := 0.3
static var _mat: ShaderMaterial
static var _ghost: ShaderMaterial
var at_ := Transform3D()
var st := SurfaceTool.new()


func _init() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)


static func paint() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = preload("res://shaders/thing.gdshader")
		_mat.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
	return _mat


static func ghost() -> ShaderMaterial:
	if _ghost == null:
		_ghost = ShaderMaterial.new()
		_ghost.shader = preload("res://shaders/ghost.gdshader")
	return _ghost


func mesh() -> ArrayMesh:
	st.index()
	var m := st.commit()
	if m.get_surface_count() > 0:                                    # (nothing in it yet: an empty one)
		m.surface_set_material(0, paint())
	return m


func put(on: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh()
	on.add_child(mi)
	return mi


## Three corners, each [where, which way it looks, where on the cloth]; the right way round whatever order they come in
func _tri(a: Array, b: Array, c: Array) -> void:
	var out: Vector3 = a[1] + b[1] + c[1]
	if (b[0] - a[0]).cross(c[0] - a[0]).dot(out) > 0.0:
		var t := b
		b = c
		c = t
	for q: Array in [a, b, c]:
		st.set_normal((at_.basis * q[1]).normalized())
		st.set_uv(q[2])
		if q.size() > 3:
			st.set_color(q[3])
		st.add_vertex(at_ * q[0])


func _four(a: Array, b: Array, c: Array, d: Array) -> void:
	_tri(a, b, c)
	_tri(a, c, d)


## foot: the middle of its underside. soft: how round the edges are
func box(foot: Vector3, size: Vector3, col: Color, kind := PAINT, soft := 0.012) -> void:
	col.a = kind
	st.set_color(col)
	var o := foot + Vector3.UP * size.y * 0.5
	var h := size * 0.5
	soft = minf(soft, minf(h.x, minf(h.y, h.z)) * 0.8)
	var i := h - Vector3.ONE * soft
	var long := size.max_axis_index()
	var v := func(ax: int, s: Vector3) -> Array:                 # the corner s of the box, as the face across ax has it
		var p := Vector3(i.x * s.x, i.y * s.y, i.z * s.z)
		p[ax] = h[ax] * s[ax]
		var n := Vector3.ZERO
		n[ax] = s[ax]
		var u := (ax + 1) % 3
		var w := (ax + 2) % 3
		if u == long:
			var t := u
			u = w
			w = t
		return [o + p, n, Vector2(p[u] + o[u] + o[ax] * 1.7 + ax * 0.37, p[w] + o[w] + o[ax] * 0.6)]
	for ax in 3:
		var u := (ax + 1) % 3
		var w := (ax + 2) % 3
		for s: float in [-1.0, 1.0]:
			var c: Array = []
			for q: Array in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
				var e := Vector3.ZERO
				e[ax] = s
				e[u] = q[0]
				e[w] = q[1]
				c.append(e)
			_four(v.call(ax, c[0]), v.call(ax, c[1]), v.call(ax, c[2]), v.call(ax, c[3]))
		for s: float in [-1.0, 1.0]:                              # the edges along ax: between the faces u and w
			for t: float in [-1.0, 1.0]:
				var a := Vector3.ZERO
				a[u] = s
				a[w] = t
				a[ax] = -1.0
				var b := a
				b[ax] = 1.0
				_four(v.call(u, a), v.call(u, b), v.call(w, b), v.call(w, a))
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var e := Vector3(x, y, z)
				_tri(v.call(0, e), v.call(1, e), v.call(2, e))


## One flat pane with four corners, in order; n: which way it looks (made so that it's seen from there)
func pane(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color, kind := GLAZE) -> void:
	st.set_color(Color(col, kind))
	var v := [a, b, c, d].map(func(p: Vector3) -> Array: return [p, n, Vector2(p.x + p.z, p.y)])
	_four(v[0], v[1], v[2], v[3])


## Turned on a wheel round a line going up: rings of [how wide, how high] or [wide, high, colour] from below upwards. squash: wider one way than the other. wob: not quite round
func turn(foot: Vector3, rings: Array, col: Color, kind := GLAZE, sides := 26, squash := Vector2.ONE, wob := 0.0) -> void:
	var n := rings.size()
	var norm: Array[Vector2] = []
	for i in n:                                                    # which way the side leans, smoothed, but sharp where a ring comes twice
		var a: Array = rings[maxi(0, i - 1)]
		var b: Array = rings[mini(n - 1, i + 1)]
		var d := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1]))
		norm.append(Vector2(d.y, -d.x).normalized() if d.length() > 0.00001 else Vector2.RIGHT)
	var along := 0.0
	for i in n - 1:
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		var l := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).length()
		if l < 0.00001:
			continue
		var flat_ := Vector2(float(b[1]) - float(a[1]), float(a[0]) - float(b[0])).normalized()
		var na := norm[i] if norm[i].dot(flat_) > 0.72 else flat_
		var nb := norm[i + 1] if norm[i + 1].dot(flat_) > 0.72 else flat_
		var ca: Color = a[2] if a.size() > 2 else col
		var cb: Color = b[2] if b.size() > 2 else col
		ca.a = kind
		cb.a = kind
		var wide := maxf(float(a[0]), float(b[0]))
		for j in sides:
			var c := []
			for q: Array in [[a, na, ca, j, along], [b, nb, cb, j, along + l], [b, nb, cb, j + 1, along + l], [a, na, ca, j + 1, along]]:
				var g := TAU * float(q[3]) / sides
				var r := float(q[0][0]) * (1.0 + wob * (sin(g * 3.0 + foot.x * 40.0) * 0.6 + sin(g * 5.0 + 1.3) * 0.4))
				c.append([foot + Vector3(cos(g) * r * squash.x, q[0][1], sin(g) * r * squash.y), Vector3(cos(g) * q[1].x / squash.x, q[1].y, sin(g) * q[1].x / squash.y), Vector2(g * wide, q[4]), q[2]])
			_four(c[0], c[1], c[2], c[3])
		along += l


func ball(mid: Vector3, r: Vector3, col: Color, kind := SOFT, sides := 18, wob := 0.0) -> void:
	var rings: Array = []
	var m := maxi(6, sides / 2)
	for i in m + 1:
		var a := -PI * 0.5 + PI * i / m
		rings.append([maxf(0.0001, cos(a)) * r.x, sin(a) * r.y])
	turn(mid, rings, col, kind, sides, Vector2(1.0, r.z / r.x), wob)


## The twisted end of a sweet's paper: a little fan, out along x (s: which way)
func turn_side(o: Vector3, s: float, col: Color) -> void:
	col.a = PAINT
	st.set_color(col)
	var n := 8
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var p := func(g: float, r: float, x: float) -> Array: return [o + Vector3(x * s, sin(g) * r, cos(g) * r * 1.3), Vector3(-0.3 * s, sin(g), cos(g)).normalized(), Vector2(g * r, x)]
		_four(p.call(a, 0.004, 0.0), p.call(b, 0.004, 0.0), p.call(b, 0.015, 0.016), p.call(a, 0.015 if i % 2 == 0 else 0.012, 0.016))


## A round bar through these places; r: how thick, or one for each
func tube(pts: Array, r: Variant, col: Color, kind := METAL, sides := 12) -> void:
	col.a = kind
	st.set_color(col)
	var n := pts.size()
	var rings: Array = []
	var side := Vector3.ZERO
	var along := 0.0
	for i in n:
		var d: Vector3 = ((pts[mini(n - 1, i + 1)] as Vector3) - (pts[maxi(0, i - 1)] as Vector3)).normalized()
		if side == Vector3.ZERO:
			side = d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		side = (side - d * side.dot(d)).normalized()
		var up := side.cross(d)
		if i > 0:
			along += (pts[i] as Vector3).distance_to(pts[i - 1])
		var ring: Array = []
		var rr: float = r[i] if r is Array else r
		for j in sides + 1:
			var a := TAU * j / sides
			var o := side * cos(a) + up * sin(a)
			ring.append([(pts[i] as Vector3) + o * rr, o, Vector2(a * rr, along)])
		rings.append([ring, pts[i], d])
	for i in n - 1:
		for j in sides:
			_four(rings[i][0][j], rings[i][0][j + 1], rings[i + 1][0][j + 1], rings[i + 1][0][j])
	for e: Array in [[rings[0], -1.0], [rings[n - 1], 1.0]]:          # the ends
		var d: Vector3 = e[0][2] * e[1]
		for j in sides:
			_tri([e[0][1], d, Vector2.ZERO], [e[0][0][j][0], d, Vector2(0.01, 0)], [e[0][0][j + 1][0], d, Vector2(0, 0.01)])


## The same bar with everything in between rounded off: for bodies, necks, legs, tails (animal.gd)
func limb(pts: Array, r: Variant, col: Color, kind := CLOTH, sides := 14, fine := 4) -> void:
	var p: Array = []
	var q: Array = []
	var n := pts.size()
	for i in n - 1:
		for j in fine:
			var t := float(j) / fine
			var a: Vector3 = pts[maxi(0, i - 1)]
			var d: Vector3 = pts[mini(n - 1, i + 2)]
			p.append((pts[i] as Vector3).cubic_interpolate(pts[i + 1], a, d, t))
			q.append(r if not r is Array else maxf(0.0005, cubic_interpolate(r[i], r[i + 1], r[maxi(0, i - 1)], r[mini(n - 1, i + 2)], t)))
	p.append(pts[n - 1])
	q.append(r if not r is Array else r[n - 1])
	tube(p, q, col, kind, sides)


## A cushion: a square one, fat in the middle and thin at the seams
func cushion(mid: Vector3, size: Vector3, col: Color, kind := CLOTH, n := 12) -> void:
	col.a = kind
	st.set_color(col)
	var p := func(i: int, j: int, s: float) -> Array:
		var x := 2.0 * i / n - 1.0
		var z := 2.0 * j / n - 1.0
		var f := func(a: float, b: float) -> float: return pow(maxf(0.0, 1.0 - pow(absf(a), 3.0)), 0.5) * pow(maxf(0.0, 1.0 - pow(absf(b), 3.0)), 0.5)
		var h: float = f.call(x, z)
		var dx: float = (f.call(minf(1.0, x + 0.04), z) - f.call(maxf(-1.0, x - 0.04), z)) / 0.08 * size.y / size.x
		var dz: float = (f.call(x, minf(1.0, z + 0.04)) - f.call(x, maxf(-1.0, z - 0.04))) / 0.08 * size.y / size.z
		return [mid + Vector3(x * size.x, h * size.y * s, z * size.z) * 0.5, Vector3(-dx, s, -dz).normalized(), Vector2(x * size.x, z * size.z) * 0.5]
	for s: float in [1.0, -1.0]:
		for i in n:
			for j in n:
				_four(p.call(i, j, s), p.call(i + 1, j, s), p.call(i + 1, j + 1, s), p.call(i, j + 1, s))
