extends SceneTree
## The heads of this town: art/heads/*.res out of the eighteen baked ones of the big game (MakeHuman's free human, CC0; art/heads/LICENSE.md; its tools/heads.gd made those):
##   godot --headless --path . --script tools/our_heads.gd -- /path/to/the/other/game/art/heads [m1 k1 ...]
## All of them are the same net of corners, so a face can be halfway between two others, wear anybody's hair, smile, and be a child's. The pictures stay as they are: one for the skin, one for the hair (shaders/head.gdshader).
## COLOR: red what's what (0 skin, 0.25 brow, 0.5 lash, 0.75 hair, 1 eye), green where a beard grows, blue where cheeks are red. CUSTOM0 shuts the eyes, CUSTOM1 opens the mouth.
const OUT := "res://art/heads"
const EYE := Vector3(0.0, 0.1635, -0.0850)
## Whose picture and shape; how much of whose shape as well; the hair; how much of a child; how much of a smile
const WHO := {
	"m1": ["you0", {"leo": 0.25}, "bowl", 0.0, 1.0], "m2": ["hank", {"wade": 0.35}, "crop", 0.0, 1.0], "m3": ["leo", {}, "crop", 0.0, 1.0], "m4": ["wade", {"hank": 0.2}, "bowl", 0.0, 1.0], "m5": ["earl", {"leo": 0.4}, "crop", 0.0, 1.0],
	"o1": ["silas", {"leo": 0.25}, "bowl", 0.0, 1.7], "o2": ["dell", {"wade": 0.25}, "crop", 0.0, 1.7], "o3": ["silas", {"hank": 0.65}, "crop", 0.0, 1.7], "o4": ["dell", {"earl": 0.8}, "bowl", 0.0, 1.7],
	"w1": ["you1", {}, "tail", 0.0, 1.0], "w2": ["ruth", {"maya": 0.3}, "bun", 0.0, 1.0], "w3": ["maya", {"you1": 0.6}, "bob", 0.0, 1.0], "w4": ["sheriff", {"maya": 0.35}, "bob", 0.0, 1.0], "w5": ["sheriff", {"you1": 0.4}, "tail", 0.0, 1.1], "w6": ["maya", {"you1": 0.3}, "braid", 0.0, 1.0],
	"g1": ["mae", {}, "bun", 0.0, 1.15], "g2": ["nell", {"ruth": 0.35}, "bowl", 0.0, 1.2], "g3": ["opal", {"you1": 0.25}, "bun", 0.0, 1.15], "g4": ["mae", {"opal": 0.5}, "bob", 0.0, 1.1],
	"a1": ["ben", {}, "curls", 0.0, 1.0],
	"b1": ["you0", {}, "bowl", 1.0, 1.15], "b2": ["leo", {"you0": 0.5}, "crop", 1.0, 1.15], "b3": ["wade", {"you0": 0.6}, "bowl", 1.0, 1.2],
	"d1": ["you1", {}, "tail", 1.0, 1.15], "d2": ["maya", {"you1": 0.5}, "braid", 1.0, 1.15], "d3": ["ruth", {"you1": 0.5}, "bob", 1.0, 1.15],
	"y1": ["you0", {}, "bowl", 0.5, 1.1], "y2": ["leo", {"you0": 0.4}, "crop", 0.5, 1.1], "y3": ["you1", {}, "tail", 0.5, 1.1], "y4": ["maya", {"you1": 0.5}, "braid", 0.5, 1.1], "y5": ["ruth", {"you1": 0.6}, "bob", 0.5, 1.1], "y6": ["you1", {"ruth": 0.4}, "bun", 0.5, 1.1],
}
## Whose brows go up in the middle, so that they don't frown (too much, and they look worried)
const BROW := {"you0": -0.0004, "wade": -0.0004, "hank": -0.0002, "leo": 0.0006, "earl": 0.0006, "silas": 0.0012, "dell": 0.0008, "maya": 0.0056}
const HAIR := {"curls": "ben", "bowl": "you0", "crop": "leo", "tail": "you1", "bun": "you1", "braid": "maya", "bob": "maya"}

var _dir := ""
var _have := {}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	_dir = args[0]
	var pics := {}
	var some := args.slice(1)
	for w: String in WHO:
		pics[WHO[w][0]] = true
		pics[HAIR[WHO[w][2]]] = true
		if some.is_empty() or w in some:
			_make(w)
	for p: String in pics:
		DirAccess.copy_absolute(_dir.path_join(p + "_pic.res"), ProjectSettings.globalize_path(OUT.path_join(p + "_pic.res")))
	quit()


## Everything of one head: corners, their normals, places in the picture, what they are, eyes shut, mouth open, triangles
func _of(who: String) -> Array:
	if not _have.has(who):
		_have[who] = (ResourceLoader.load(_dir.path_join(who + ".res")) as ArrayMesh).surface_get_arrays(0)
	return _have[who]


func _part(c: Color) -> int:
	return roundi(c.r * 4.0)               # 0 skin, 1 brow, 2 lash, 3 hair, 4 eye


func _make(name_: String) -> void:
	var q: Array = WHO[name_]
	var base: Array = _of(q[0])
	var V: PackedVector3Array = (base[0] as PackedVector3Array).duplicate()
	var N: PackedVector3Array = (base[1] as PackedVector3Array).duplicate()
	var U: PackedVector2Array = (base[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate()
	var C: PackedColorArray = (base[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
	var B: PackedFloat32Array = (base[Mesh.ARRAY_CUSTOM0] as PackedFloat32Array).duplicate()
	var O: PackedFloat32Array = (base[Mesh.ARRAY_CUSTOM1] as PackedFloat32Array).duplicate()
	for who: String in q[1]:
		var b: Array = _of(who)
		var there := {}
		for i in b[0].size():
			if _part(b[Mesh.ARRAY_COLOR][i]) != 3:
				there[_name(b, i)] = b[0][i]
		var move := PackedVector3Array()
		move.resize(V.size())
		var at := {}                                        # corners in the same spot stay together, wherever they are in the picture
		for i in V.size():
			if _part(C[i]) != 3:
				var spot := Vector3i((V[i] * 20000.0).round())
				if not at.has(spot):
					at[spot] = [Vector3.ZERO, 0.0]
				var k := _name(base, i)
				if there.has(k):
					at[spot][0] += there[k] - V[i]
					at[spot][1] += 1.0
		var known: Array = at.keys().filter(func(x: Vector3i) -> bool: return at[x][1] > 0.0)
		for x: Vector3i in at:
			if at[x][1] == 0.0:
				var best := 1 << 40
				var from := x
				for y: Vector3i in known:
					var d := (x - y).length_squared()
					if d < best:
						best = d
						from = y
				at[x] = [at[from][0] / at[from][1], -1.0]
		for i in V.size():
			if _part(C[i]) != 3:
				var a: Array = at[Vector3i((V[i] * 20000.0).round())]
				move[i] = a[0] / absf(a[1]) * float(q[1][who]) * smoothstep(0.030, 0.075, V[i].y)          # (not the neck: it isn't cut off at the same place on everybody)
		for i in V.size():
			V[i] += move[i]
	# ---- the hair: whoever's it is, as far from this skin as it was from theirs
	var I := PackedInt32Array()
	for t in range(0, base[Mesh.ARRAY_INDEX].size(), 3):
		if _part(C[base[Mesh.ARRAY_INDEX][t]]) != 3:
			for k in 3:
				I.append(base[Mesh.ARRAY_INDEX][t + k])
	_hair(q[2], HAIR[q[2]], V, N, U, C, B, O, I)
	# ---- a smile, and what makes a child
	var before := V.duplicate()
	var smile: float = q[4]
	var kid: float = q[3]
	var eyes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var many: Array[float] = [0.0, 0.0]
	for i in V.size():
		if _part(C[i]) == 4:
			var s := 0 if V[i].x > 0.0 else 1
			eyes[s] += V[i]
			many[s] += 1.0
	for s in 2:
		eyes[s] /= many[s]
	for i in V.size():
		var p := _part(C[i])
		if p != 3 and p != 4:
			V[i] = _smiling(V[i], smile * 1.3, BROW.get(q[0], 0.0006))
		if p == 0:
			var u := absf(V[i].x)
			C[i].b = _hump(u - 0.044, 0.017) * _hump(V[i].y - 0.119, 0.016) + 0.55 * _hump(u, 0.010) * _hump(V[i].y - 0.121, 0.009)
		if kid > 0.0:
			V[i] = _young(V[i], kid, eyes, p == 4)
			if B[i * 4] != 0.0 or B[i * 4 + 1] != 0.0:
				for k in 3:
					B[i * 4 + k] *= 1.0 + 0.17 * kid
	N = _turned(before, V, N, I)
	# ---- put together, only what's used
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	var to := {}
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var u_ := PackedVector2Array()
	var c := PackedColorArray()
	var b0 := PackedFloat32Array()
	var o0 := PackedFloat32Array()
	var idx := PackedInt32Array()
	for i: int in I:
		if not to.has(i):
			to[i] = v.size()
			v.append(V[i])
			n.append(N[i])
			u_.append(U[i])
			c.append(C[i])
			b0.append_array(B.slice(i * 4, i * 4 + 4))
			o0.append_array(O.slice(i * 4, i * 4 + 4))
		idx.append(to[i])
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = u_
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_CUSTOM0] = b0
	arr[Mesh.ARRAY_CUSTOM1] = o0
	arr[Mesh.ARRAY_INDEX] = idx
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, null, "", (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	im.generate_lods(50.0, 60.0, [])
	var mesh := im.get_mesh()
	mesh.set_meta("skin", (load_mesh(q[0])).get_meta("skin"))
	mesh.set_meta("hair", (load_mesh(HAIR[q[2]])).get_meta("hair"))
	mesh.set_meta("pics", [q[0], HAIR[q[2]]])
	ResourceSaver.save(mesh, "%s/%s.res" % [OUT, name_], ResourceSaver.FLAG_COMPRESS)
	print("%-4s %s, %s hair: %d corners, %d triangles, %d steps further off" % [name_, q[0], q[2], v.size(), idx.size() / 3, im.get_surface_lod_count(0)])


func load_mesh(who: String) -> Mesh:
	return ResourceLoader.load(_dir.path_join(who + ".res"))


## The same corner on every head: what it is and where it lies in the picture
func _name(a: Array, i: int) -> String:
	var u: Vector2 = a[Mesh.ARRAY_TEX_UV][i]
	return "%d,%d,%d" % [_part(a[Mesh.ARRAY_COLOR][i]), roundi(u.x * 900.0), roundi(u.y * 900.0)]


static func _hump(x: float, w: float) -> float:
	return exp(-x * x / (w * w))


## The corners of the mouth up and out, the cheeks with them, the lower lids a little; the brows at ease
func _smiling(v: Vector3, k: float, brow: float) -> Vector3:
	if v.z > -0.03 or v.y < 0.03:
		return v
	var u := absf(v.x)
	var s := signf(v.x)
	var c := _hump(u - 0.027, 0.012) * _hump(v.y - 0.0885, 0.011)
	var o := v
	o.y += 0.0056 * c * k
	o.x += 0.0034 * c * k * s
	o.z += 0.0014 * c * k
	o.y -= 0.0008 * _hump(u, 0.012) * _hump(v.y - 0.088, 0.010) * k          # (the middle stays, a touch lower)
	var g := _hump(u - 0.040, 0.015) * _hump(v.y - 0.113, 0.013)
	o.y += 0.0026 * g * k
	o.z -= 0.0024 * g * k
	o.x += 0.0010 * g * k * s
	o.y += 0.0011 * _hump(u - 0.032, 0.013) * _hump(v.y - 0.151, 0.005) * k
	o.y += brow * _hump(u - 0.008, 0.016) * smoothstep(0.163, 0.174, v.y) * smoothstep(0.215, 0.185, v.y)
	return o


## A child of eight: a big round skull over a small face, full cheeks, a small nose and chin, big eyes, a thin neck
func _young(v: Vector3, k: float, eyes: Array[Vector3], eye: bool) -> Vector3:
	var o := v
	var u := absf(v.x)
	var s := signf(v.x)
	var front := smoothstep(0.0, -0.06, v.z)
	if eye:
		var e: Vector3 = eyes[0 if v.x > 0.0 else 1]
		return e + (v - e) * (1.0 + 0.11 * k) + Vector3(0, -0.0008 * k, 0.0017 * k)          # (a little less than the lids, and further in: or it comes out under them)
	for e: Vector3 in eyes:
		var d := Vector2(v.x - e.x, v.y - e.y)
		var w := smoothstep(0.036, 0.017, d.length()) * front
		o.x += d.x * 0.16 * k * w
		o.y += d.y * 0.18 * k * w - 0.0015 * k * w
	# the nose: back into the face, shorter, turned up a little
	var nose := _hump(u, 0.0150) * _hump(v.y - 0.121, 0.0165) * smoothstep(-0.085, -0.105, v.z)
	o.z += 0.0085 * nose * k
	o.y += 0.0030 * nose * k
	var bridge := _hump(u, 0.010) * _hump(v.y - 0.146, 0.014) * front
	o.z += 0.0030 * bridge * k
	# full cheeks, a narrow round chin that doesn't stick out
	var ch := _hump(u - 0.046, 0.021) * _hump(v.y - 0.102, 0.023) * front
	o.z -= 0.0040 * ch * k
	o.x += 0.0036 * ch * k * s
	var jaw := smoothstep(0.100, 0.055, v.y) * smoothstep(0.0, 0.03, v.y)
	o.x *= 1.0 - 0.075 * jaw * k
	o.z += 0.0060 * jaw * front * k
	o.x *= 1.0 - 0.06 * _hump(u, 0.032) * _hump(v.y - 0.090, 0.016) * front * k          # a small mouth
	# the brow bone smooth, the forehead high and round
	o.z -= 0.0045 * _hump(u, 0.045) * _hump(v.y - 0.212, 0.026) * front * k
	o.z += 0.0022 * _hump(u - 0.030, 0.022) * _hump(v.y - 0.180, 0.012) * front * k
	var up := smoothstep(0.165, 0.245, v.y)
	o.x *= 1.0 + 0.050 * up * k
	o.z = 0.0 + (o.z - 0.0) * (1.0 + 0.030 * up * k)
	# shorter below the eyes
	if v.y < EYE.y:
		var low := EYE.y - maxf(o.y, 0.040)
		o.y += 0.135 * low * k
	else:
		o.y += 0.10 * maxf(0.0, o.y - 0.19) * k
	var neck := smoothstep(0.045, 0.010, v.y)
	o.x *= 1.0 - 0.16 * neck * k
	o.z = 0.012 + (o.z - 0.012) * (1.0 - 0.16 * neck * k)
	return o


## The normals go along with the skin: turned as far as the surface under them has turned
func _turned(was: PackedVector3Array, now: PackedVector3Array, n: PackedVector3Array, idx: PackedInt32Array) -> PackedVector3Array:
	var a := {}
	var b := {}
	var key := PackedInt64Array()
	key.resize(was.size())
	for i in was.size():
		var q := Vector3i((was[i] * 20000.0).round())
		key[i] = (q.x + 20000) * 1600000000 + (q.y + 20000) * 40000 + q.z + 20000
	for t in range(0, idx.size(), 3):
		var x := (was[idx[t + 1]] - was[idx[t]]).cross(was[idx[t + 2]] - was[idx[t]])
		var y := (now[idx[t + 1]] - now[idx[t]]).cross(now[idx[t + 2]] - now[idx[t]])
		for k in 3:
			var j := key[idx[t + k]]
			a[j] = a.get(j, Vector3.ZERO) + x
			b[j] = b.get(j, Vector3.ZERO) + y
	var out := n.duplicate()
	for i in n.size():
		if a.has(key[i]):
			var p: Vector3 = (a[key[i]] as Vector3).normalized()
			var q: Vector3 = (b[key[i]] as Vector3).normalized()
			if p.length() > 0.5 and q.length() > 0.5 and p.dot(q) < 0.99999 and p.dot(q) > -0.9:
				out[i] = (Quaternion(p, q) * n[i]).normalized()
	return out


func _hair(style: String, from: String, V: PackedVector3Array, N: PackedVector3Array, U: PackedVector2Array, C: PackedColorArray, B: PackedFloat32Array, O: PackedFloat32Array, I: PackedInt32Array) -> void:
	var a: Array = _of(from)
	var here := {}
	for i in V.size():
		if _part(C[i]) == 0:
			here["0,%d,%d" % [roundi(U[i].x * 900.0), roundi(U[i].y * 900.0)]] = V[i]
	var src := PackedVector3Array()
	var move := PackedVector3Array()
	for i in a[0].size():
		if _part(a[Mesh.ARRAY_COLOR][i]) == 0 and a[0][i].y > 0.06 and i % 3 == 0:
			var k := _name(a, i)
			if here.has(k):
				src.append(a[0][i])
				move.append(here[k] - a[0][i])
	var first := V.size()
	var to := {}
	for t in range(0, a[Mesh.ARRAY_INDEX].size(), 3):
		var ok := _part(a[Mesh.ARRAY_COLOR][a[Mesh.ARRAY_INDEX][t]]) == 3
		for k in 3:
			var v: Vector3 = a[0][a[Mesh.ARRAY_INDEX][t + k]]
			if style == "bun" and (v.z > 0.090 + 0.05 * maxf(0.0, v.y - 0.17) or (v.z > 0.055 and v.y < 0.105)):
				ok = false
			if style == "bob" and v.y < 0.030:
				ok = false
		if not ok:
			continue
		for k in 3:
			var i: int = a[Mesh.ARRAY_INDEX][t + k]
			if not to.has(i):
				to[i] = V.size()
				var v: Vector3 = a[0][i]
				var m := Vector3.ZERO
				var sum := 0.0
				for j in src.size():
					var d := v.distance_squared_to(src[j])
					if d < 0.0016 or v.y < 0.05:
						var w := 1.0 / (d + 0.00004)
						w *= w
						m += move[j] * w
						sum += w
				if sum <= 0.0:                              # (far from the skin)
					for j in src.size():
						var w := 1.0 / pow(v.distance_squared_to(src[j]) + 0.00004, 2.0)
						m += move[j] * w
						sum += w
				V.append(v + m / sum)
				N.append(a[1][i])
				U.append(a[Mesh.ARRAY_TEX_UV][i])
				C.append(a[Mesh.ARRAY_COLOR][i])
				B.append_array([0.0, 0.0, 0.0, 0.0])
				O.append_array([0.0, 0.0, 0.0, 0.0])
			I.append(to[i])
	if style == "bun":                                      # the tail, wound up: two turns of it, a smaller one on top
		var back := 0.0
		for i in range(first, V.size()):
			if absf(V[i].x) < 0.02 and absf(V[i].y - 0.205) < 0.02:
				back = maxf(back, V[i].z)
		var o := Vector3(0, 0.206, back - 0.006)
		var pts := PackedVector3Array()
		for i in 41:
			var f := i / 40.0
			var ang := f * TAU * 2.3
			var r := lerpf(0.0255, 0.004, smoothstep(0.35, 1.0, f))
			pts.append(o + Vector3(cos(ang) * r, sin(ang) * r, 0.006 + 0.024 * f))
		_rope(pts, 0.0165, V, N, U, C, B, O, I)


## A rope of hair along these points, painted with one strand of the tail's picture
func _rope(pts: PackedVector3Array, r: float, V: PackedVector3Array, N: PackedVector3Array, U: PackedVector2Array, C: PackedColorArray, B: PackedFloat32Array, O: PackedFloat32Array, I: PackedInt32Array) -> void:
	var first := V.size()
	var many := 10
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var x := d.cross(Vector3(0, 0, 1)).normalized()
		var y := d.cross(x).normalized()
		var rr := r * (1.0 if i < pts.size() - 4 else 0.75)
		for j in many + 1:
			var a := TAU * j / many
			var n := x * cos(a) + y * sin(a)
			V.append(pts[i] + n * rr)
			N.append(n)
			var across := absf(fposmod(float(j) / many * 2.0, 2.0) - 1.0)
			var along := absf(fposmod(i * 0.16, 2.0) - 1.0)
			U.append(Vector2(lerpf(0.2385, 0.2520, across), lerpf(0.325, 0.415, along)))
			C.append(Color(0.75, 0, 0))
			B.append_array([0.0, 0.0, 0.0, 0.0])
			O.append_array([0.0, 0.0, 0.0, 0.0])
	for i in pts.size() - 1:
		for j in many:
			var p := first + i * (many + 1) + j
			I.append_array([p, p + 1, p + many + 1, p + 1, p + many + 2, p + many + 1])
