extends Node3D
## What stands out from the fronts of the houses (28 December 2026, after Hold the Line: "general texture and blockiness"): balconies, cornices, window sills, gutters and downpipes, geraniums in summer (/root/Town/Fronts).
## walls.gdshader paints the windows from a wall's length and height; the same sums are done here (spots()), so change both or neither. Only round about you: squares of CELL metres, made on another thread as you come near,
## let go when you're far away. Nothing here is solid: all of it's higher than your head, or thinner than your hand.
##   add(...) from town.gd _houses() for every piece of the map; start() when they're all in

const CELL := 64.0
const FAR := 150.0                   # from here they're made (the shader paints the balconies from 95 m on)
const SMALL := 75.0                  # sills, pipes, flowers
var town: Node3D
var _raw: Array = []                 # what the map's walls are made of, until they're sorted out
var _cells := {}                     # Vector2i -> [walls]
var _made := {}                      # Vector2i -> [big, small, flowers] or null while it's being made
var _done: Array = []                # finished on the other thread: [key, arrays]
var _lock := Mutex.new()
var _tasks: Array = []
var _sorted := false
var _mat: ShaderMaterial
var _t := 0.0


func add(v: PackedVector3Array, n: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array, c: PackedColorArray) -> void:
	_raw.append([v, n, uv, uv2, c])


func start() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://shaders/built.gdshader")
	_mat.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
	_mat.set_shader_parameter("normal_tex", preload("res://scripts/battle/look.gd").normal_texture())
	if DisplayServer.get_name() == "headless" and not Settings.has_arg("fronts"):
		_raw.clear()
		set_process(false)
		return
	_tasks.append(WorkerThreadPool.add_task(_sort, false, "fronts"))


func _exit_tree() -> void:
	for t: int in _tasks:
		WorkerThreadPool.wait_for_task_completion(t)
	_tasks.clear()


func season(s: String) -> void:
	if _mat:
		_mat.set_shader_parameter("snow", 1.0 if s == "winter" else 0.0)
	for k: Vector2i in _made:
		if _made[k] is Array and _made[k][2]:
			_made[k][2].visible = s == "summer"


## Every wall: [where it begins at its foot, along, out, length, eaves, kind, colour, how high it goes, where it begins (over a lower roof)]
func _sort() -> void:
	var out := {}
	for q: Array in _raw:
		var v: PackedVector3Array = q[0]
		var n: PackedVector3Array = q[1]
		var uv: PackedVector2Array = q[2]
		var uv2: PackedVector2Array = q[3]
		var c: PackedColorArray = q[4]
		var i := 0
		while i + 2 < v.size():
			var from := i
			var w := uv2[i]
			var nn := n[i]
			while i + 2 < v.size() and uv2[i] == w and n[i].dot(nn) > 0.999 and c[i] == c[from]:
				i += 3
			if w.x < 2.3 or w.y < 2.2 or absf(nn.y) > 0.05:
				continue
			var a := from
			var b := from
			var top := 0.0
			var low := 99.0
			for j in range(from, i):
				if uv[j].x < uv[a].x:
					a = j
				if uv[j].x > uv[b].x:
					b = j
				top = maxf(top, uv[j].y)
				low = minf(low, uv[j].y)
			if uv[b].x - uv[a].x < 1.5:
				continue
			var al := (v[b] - v[a]) - Vector3.UP * (v[b].y - v[a].y)
			al /= uv[b].x - uv[a].x
			var o := v[a] - al * uv[a].x - Vector3.UP * uv[a].y
			var mid := o + al * w.x * 0.5
			if town.aqua and town.aqua.ROOM.has_point(town.aqua.here(Vector2(mid.x + nn.x * 0.3, mid.z + nn.z * 0.3))):
				continue                                               # (walls of the map that stand inside the hall of the pools)
			var k := Vector2i(floori(mid.x / CELL), floori(mid.z / CELL))
			if not out.has(k):
				out[k] = []
			out[k].append([o, al.normalized(), nn, w.x, w.y, int(c[from].a * 16.0 + 0.5), c[from], top, low])
	_raw.clear()
	_lock.lock()
	_cells = out
	_sorted = true
	_lock.unlock()


func _process(dt: float) -> void:
	_t -= dt
	if not _done.is_empty():                                         # one square a frame
		_lock.lock()
		var q: Array = _done.pop_front()
		_lock.unlock()
		_put(q[0], q[1])
	if _t > 0.0 or not _sorted:
		return
	_t = 0.3
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var p := cam.global_position
	var me := Vector2(p.x, p.z)
	var r := ceili(FAR / CELL)
	var here := Vector2i(floori(p.x / CELL), floori(p.z / CELL))
	var best := Vector2i.ZERO
	var near := 1e9
	for x in range(here.x - r, here.x + r + 1):
		for z in range(here.y - r, here.y + r + 1):
			var k := Vector2i(x, z)
			if _made.has(k) or not _cells.has(k):
				continue
			var d := (Vector2(k) + Vector2(0.5, 0.5)).distance_to(me / CELL) * CELL
			if d < FAR and d < near:
				near = d
				best = k
	var busy := 0
	for k: Vector2i in _made.keys():
		if _made[k] == null:
			busy += 1
			continue
		var d := (Vector2(k) + Vector2(0.5, 0.5)).distance_to(me / CELL) * CELL
		if d > FAR + 90.0:
			for m: Variant in _made[k]:
				if m:
					m.queue_free()
			_made.erase(k)
		elif _made[k][0]:
			_made[k][0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if d < 85.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tasks = _tasks.filter(func(t: int) -> bool:
		if WorkerThreadPool.is_task_completed(t):
			WorkerThreadPool.wait_for_task_completion(t)
			return false
		return true)
	if near < 1e8 and busy < 2:
		_made[best] = null
		_tasks.append(WorkerThreadPool.add_task(_make.bind(best, _cells[best]), false, "fronts"))
		_t = 0.03


func _put(k: Vector2i, parts: Array) -> void:
	var out: Array = []
	for i in 3:
		var f: Array = parts[i]
		if (f[0] as PackedVector3Array).is_empty():
			out.append(null)
			continue
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f[0]
		a[Mesh.ARRAY_NORMAL] = f[1]
		a[Mesh.ARRAY_COLOR] = f[2]
		a[Mesh.ARRAY_INDEX] = f[3]
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.material_override = _mat
		mi.position = parts[3]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = FAR + 20.0 if i == 0 else SMALL + CELL * 0.5
		mi.visible = i < 2 or town.season == "summer"
		add_child(mi)
		out.append(mi)
	_made[k] = out


# ------------------------------------------------------------------ on the other thread
## Something with corners that stands on a wall: from..to along it, up it, out of it
class Bits:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var i := PackedInt32Array()
	var o := Vector3.ZERO
	var al := Vector3.RIGHT
	var out := Vector3.BACK

	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, nn: Vector3, col: Color) -> void:
		var k := v.size()
		v.append(a)
		v.append(b)
		v.append(d)
		v.append(e)
		for j in 4:
			n.append(nn)
			c.append(col)
		if (b - a).cross(e - a).dot(nn) < 0.0:
			i.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
		else:
			i.append_array([k, k + 2, k + 1, k, k + 3, k + 2])

	func box(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, col: Color, under := true) -> void:
		var a := o + al * x0 + Vector3.UP * y0 + out * z0
		var dx := al * (x1 - x0)
		var dy := Vector3.UP * (y1 - y0)
		var dz := out * (z1 - z0)
		quad(a + dz, a + dz + dx, a + dz + dx + dy, a + dz + dy, out, col)
		quad(a + dy, a + dy + dx, a + dy + dx + dz, a + dy + dz, Vector3.UP, col)
		if under:
			quad(a, a + dx, a + dx + dz, a + dz, Vector3.DOWN, col)
		quad(a, a + dz, a + dz + dy, a + dy, -al, col)
		quad(a + dx, a + dx + dz, a + dx + dz + dy, a + dx + dy, al, col)

	func parts() -> Array:
		return [v, n, c, i]


static func _srgb(c: Vector3) -> Color:
	return Color(pow(clampf(c.x, 0.0, 1.0), 1.0 / 2.2), pow(clampf(c.y, 0.0, 1.0), 1.0 / 2.2), pow(clampf(c.z, 0.0, 1.0), 1.0 / 2.2))


## Where the shader paints its windows: [kind, floors, columns, how far apart, how high a floor is, half a window, the first one's foot, where the first column begins]
static func spots(w: Array) -> Array:
	var kind: int = w[5]
	var length: float = w[3]
	var eave: float = w[4]
	var k := kind
	if kind in [7, 9, 12, 13]:
		k = 2
	if kind == 8:
		k = 3
	if kind == 11:
		k = 4
	var fh := 3.35 if k == 2 else (2.8 if k == 3 else 2.95)
	var sp := 2.45 if k == 2 else (2.9 if k == 3 else 3.1)
	var win := Vector2(0.52, 0.86) if k == 2 else (Vector2(0.78, 0.68) if k == 3 else Vector2(0.56, 0.66))
	var first := 0.95 if k == 2 else 0.55
	if kind == 9:
		fh = 4.3
		sp = 2.7
		win = Vector2(0.62, 1.22)
		first = 1.1
	if kind == 12:
		fh = 5.9
		sp = 3.5
		win = Vector2(0.62, 1.22)
		first = -0.1
	if kind == 13:
		fh = 5.0
		sp = 3.2
		win = Vector2(0.72, 1.30)
		first = 0.9
	var floors := floori((eave - first + 0.35) / fh)
	var cols := floori((length - 0.4) / sp + 0.38)
	if cols > 0:
		sp = (length - 0.5) / cols
	return [k, floors, cols, sp, fh, win, first, (length - cols * sp) * 0.5]


func _make(key: Vector2i, walls: Array) -> void:
	var big := Bits.new()
	var small := Bits.new()
	var green := Bits.new()
	var middle := Vector3((key.x + 0.5) * CELL, 0, (key.y + 0.5) * CELL)
	var g := RandomNumberGenerator.new()
	for w: Array in walls:
		var kind: int = w[5]
		if not kind in [1, 2, 3, 7, 8, 9, 12, 13]:
			continue
		var length: float = w[3]
		var eave: float = w[4]
		var o: Vector3 = w[0]
		g.seed = hash(Vector3i(o * 10.0))
		for b: Bits in [big, small, green]:
			b.o = o - middle
			b.al = w[1]
			b.out = w[2]
		var s := spots(w)
		var k: int = s[0]
		var lin := Vector3(pow(w[6].r, 2.2), pow(w[6].g, 2.2), pow(w[6].b, 2.2))
		var brick: bool = kind in [9, 13] or (k in [2, 3] and lin.x > lin.y * 2.6)
		var plaster := lin
		if not brick:
			var grey := lin.x * 0.30 + lin.y * 0.55 + lin.z * 0.15
			plaster = Vector3.ONE * grey * (0.14 if k == 3 else 0.30) + lin * (0.86 if k == 3 else 0.70)
			plaster *= 0.94
		var pale := _srgb(plaster * 1.25 + Vector3.ONE * 0.03)
		var stone := _srgb(Vector3(0.42, 0.40, 0.36))
		var zinc := Color(0.50, 0.52, 0.54) if g.randf() < 0.7 else Color(0.40, 0.29, 0.22)
		var gable: bool = float(w[7]) > eave + 0.4
		var low: float = w[8]
		# the top of the wall
		if k == 2 and kind != 7 and eave > 4.0 and int(s[1]) > 1 and not brick:
			big.box(-0.02, length + 0.02, eave - 0.42, eave - 0.15, 0.0, 0.09, pale)
			big.box(-0.02, length + 0.02, eave - 0.15, eave - 0.01, 0.0, 0.20, pale)
			if not kind in [12, 13]:
				var y: float = s[6] + s[4] - 0.08
				if y > low:
					small.box(0.0, length, y - 0.09, y + 0.09, 0.0, 0.045, pale)
		elif k == 3 and eave > 5.0:
			big.box(-0.03, length + 0.03, eave - 0.20, eave + 0.03, 0.0, 0.07, Color(0.50, 0.51, 0.52))
		if not gable and k != 3 and eave > 2.4 and length > 3.0:          # the gutter, and a pipe down from it
			var z := 0.20 if k == 2 and not brick and kind != 7 and eave > 4.0 else 0.02
			small.box(-0.03, length + 0.03, eave - 0.05, eave + 0.06, z, z + 0.13, zinc)
			if length > 6.5 and low < 0.5:
				for x: float in ([0.22] if length < 24.0 else [0.22, length - 0.22]):
					small.box(x - 0.045, x + 0.045, 0.05, eave - 0.45, 0.03, 0.12, zinc)
					small.box(x - 0.045, x + 0.045, eave - 0.47, eave - 0.03, 0.03, z + 0.11, zinc)
					for y in range(2, int(eave), 3):
						small.box(x - 0.07, x + 0.07, float(y), y + 0.05, 0.0, 0.135, zinc.darkened(0.2))
		# the windows upstairs (which one's a door below only the shader knows)
		var win: Vector2 = s[5]
		var proud := 0.05 if k == 3 else 0.10
		for j in range(1, int(s[1])):
			var y: float = s[6] + (j + 0.5) * s[4]
			if kind == 7 and y - win.y < 4.1 or y - win.y < low - 0.2:
				continue
			for i in int(s[2]):
				var x: float = s[7] + (i + 0.5) * s[3]
				if kind == 8 and _on_balcony(w, x, y):
					continue
				small.box(x - win.x - 0.15, x + win.x + 0.15, y - win.y - 0.13, y - win.y - 0.03, 0.0, proud, stone if k != 3 else Color(0.62, 0.63, 0.64))
				if k == 2 and j == 1 and not brick and kind != 9 and int(w[3] * 10.0) % 3 != 0:          # a moulding over those of the first floor
					small.box(x - win.x - 0.20, x + win.x + 0.20, y + win.y + 0.16, y + win.y + 0.26, 0.0, 0.11, pale)
				if k != 3 and kind != 12 and g.randf() < 0.10:
					_flowers(small, green, g, x - win.x * 0.9, x + win.x * 0.9, y - win.y - 0.03, 0.02)
		if kind == 8 and length > 7.0:
			var bn := maxi(1, floori(length / 6.4))
			var bw := length / bn
			for bi in bn:
				var x := (bi + 0.5) * bw
				var bj := 1
				while 0.75 + bj * 2.8 + 1.14 < eave - 0.3:
					var y := 0.75 + bj * 2.8
					if y + 0.10 > 3.6 and y > low:
						var pick := fposmod(bi * 0.618034 + bj * 0.414214 + length * 0.37, 1.0)
						var col := Color(0.300, 0.523, 0.435) if pick < 0.3 else (Color(0.596, 0.335, 0.278) if pick < 0.5 else _srgb(lin * 1.15))
						_balcony(big, x, y, col, _srgb(lin * 0.9))
						if g.randf() < 0.32:
							_flowers(big, green, g, x - 1.2, x + 1.2, y + 1.02, 1.06)
					bj += 1
	_lock.lock()
	_done.append([key, [big.parts(), small.parts(), green.parts(), middle]])
	_lock.unlock()


func _on_balcony(w: Array, x: float, y: float) -> bool:
	var length: float = w[3]
	if length <= 7.0 or y < 3.6:
		return false
	var bw := length / maxi(1, floori(length / 6.4))
	return absf(fposmod(x, bw) - bw * 0.5) < 2.1


## A slab, a front of upright boards, a rail
func _balcony(b: Bits, x: float, y: float, col: Color, slab: Color) -> void:
	b.box(x - 1.45, x + 1.45, y - 0.02, y + 0.12, 0.0, 1.05, slab)
	for i in 10:
		b.box(x - 1.44 + i * 0.29, x - 1.44 + i * 0.29 + 0.26, y + 0.16, y + 1.05, 1.0, 1.03, col if i % 2 == 0 else col.darkened(0.05))
	for s: float in [-1.0, 1.0]:
		b.box(x + s * 1.425 - 0.015, x + s * 1.425 + 0.015, y + 0.16, y + 1.05, 0.0, 1.03, col.darkened(0.08))
	b.box(x - 1.47, x + 1.47, y + 1.05, y + 1.10, 0.0 + 0.97, 1.06, Color(0.36, 0.37, 0.39))
	for s: float in [-1.0, 1.0]:
		b.box(x + s * 1.43 - 0.03, x + s * 1.43 + 0.03, y + 1.05, y + 1.10, 0.0, 1.0, Color(0.36, 0.37, 0.39))


## A box of geraniums
func _flowers(b: Bits, green: Bits, g: RandomNumberGenerator, x0: float, x1: float, y: float, z: float) -> void:
	green.box(x0, x1, y, y + 0.15, z, z + 0.16, Color(0.50, 0.28, 0.18))
	var c: Color = [Color(0.86, 0.12, 0.16), Color(0.92, 0.42, 0.56), Color(0.94, 0.92, 0.90)][g.randi() % 3]
	var n := int((x1 - x0) / 0.13)
	for i in n:
		var x := lerpf(x0 + 0.05, x1 - 0.05, float(i) / maxi(1, n - 1)) + g.randf_range(-0.03, 0.03)
		var h := g.randf_range(0.05, 0.13)
		green.box(x - 0.075, x + 0.075, y + 0.13, y + 0.16 + h, z - 0.01, z + 0.19, Color(0.24, 0.40, 0.16).lightened(g.randf() * 0.12))
		for m in 2:
			var e := g.randf_range(-0.05, 0.05)
			var f := g.randf_range(0.0, 0.10)
			green.box(x + e - 0.035, x + e + 0.035, y + 0.15 + h, y + 0.21 + h, z + 0.03 + f, z + 0.10 + f, c.darkened(g.randf() * 0.15))
