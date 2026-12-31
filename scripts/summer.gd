extends RefCounted
## People dressed for the pool (asked: they have to look real): a T-shirt, swimming trunks or a swimsuit, bare arms and legs with knees, calves and toes. Takes a figure from folk.gd and gives it other arms, legs and
## another body; it moves as before. top: "shirt", "bare" (trunks), "suit". crawl(), sit_down(), surf(): poses folk.gd doesn't know (switch its own moving off first: `still()`).

const F := preload("res://scripts/folk.gd")
const Face := preload("res://scripts/face.gd")
const Heads := preload("res://scripts/heads.gd")
const L := preload("res://scripts/limbs.gd")
static var _made := {}


## Someone who doesn't move by themselves: after an arm or a leg has been put somewhere, the cloth and the skin go round the joint with it
static func bent(f: Node3D) -> void:
	f._bends()


static func wear(f: Node3D, shirt: Color, shorts: Color, she := false, top := "shirt") -> void:
	var m := _parts(shirt, shorts, she, top)
	f._coat = false
	f._parts[0].mesh = m["torso"]
	for s in 2:
		var i := 2 + 5 * s
		f._parts[i].mesh = m["arm%d" % s]
		f._parts[i + 1].mesh = m["fore%d" % s]
		f._parts[i + 2].mesh = m["thigh"]
		f._parts[i + 3].mesh = m["shin"]
		f._parts[i + 4].mesh = m["foot"]


static func _parts(shirt: Color, shorts: Color, she: bool, top := "shirt") -> Dictionary:
	var key := "%s%s%s%s" % [shirt.to_html(), shorts.to_html(), she, top]
	if _made.has(key):
		return _made[key]
	var out := {}
	var skin: Color = F.SKIN
	var w := 0.90 if she else 1.0
	var sleeve := shirt if top == "shirt" else skin
	var t: SurfaceTool = F._new()
	if top != "shirt":
		_bare(t, shirt, shorts, she, top == "suit", w)
	else:
		F._sq = 2.4
		F._loft(t, F._smooth([F._y(0.835, 0.192, 0.146, shirt), F._y(0.91, 0.188, 0.142, shirt), F._y(0.985, 0.174 * w, 0.129, shirt), F._y(1.06, 0.171 * w, 0.129, shirt), F._y(1.17, 0.185 * w, 0.138, shirt), F._y(1.25, 0.195 * w, 0.146, shirt, 0, -0.008 if she else -0.002),
			F._y(1.32, 0.197 * w, 0.135, shirt), F._y(1.375, 0.188 * w, 0.117, shirt), F._y(1.415, 0.158 * w, 0.098, shirt), F._y(1.445, 0.100, 0.082, shirt), F._y(1.456, 0.078, 0.072, shirt)], 3), 26)
		F._sq = 2.0
	F._loft(t, F._smooth([F._y(1.40, 0.060, 0.060, skin, 0, 0.012), F._y(1.46, 0.057, 0.059, skin, 0, 0.010), F._y(1.53, 0.055, 0.058, skin, 0, 0.004)], 2), 18)
	for s: float in [-1.0, 1.0]:
		F._ball(t, Vector3(0.158 * s * w, 1.366, 0.004), (Vector3(0.074, 0.050, 0.060) if not she else Vector3(0.060, 0.038, 0.052)) * (1.0 if top == "shirt" else 0.95), sleeve, 18)
	if top != "suit":
		F._loft(t, F._smooth([F._y(0.735, 0.030, 0.060, shorts), F._y(0.765, 0.095, 0.088, shorts), F._y(0.81, 0.160, 0.114, shorts), F._y(0.92, 0.176, 0.131, shorts)], 2), 20)
	out["torso"] = F._done(F._grown(t, "today", 0, she))
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var ar: SurfaceTool = F._new()
		if top == "shirt":
			F._loft(ar, F._smooth([F._y(0.046 if not she else 0.030, 0.012, 0.018, shirt, -0.050 * side), F._y(0.038 if not she else 0.024, 0.036 if not she else 0.030, 0.042 if not she else 0.036, shirt, -0.038 * side), F._y(0.010 if not she else 0.002, 0.050 * w, 0.055 * w, shirt, -0.013 * side), F._y(-0.040, 0.0560 * w, 0.0610 * w, shirt, -0.002 * side), F._y(-0.100, 0.0590 * w, 0.0635 * w, shirt), F._y(-0.150, 0.0620 * w, 0.0660 * w, shirt), F._y(-0.151, 0.0540 * w, 0.0580 * w, shirt.darkened(0.3))], 3), 18)
		var under := [F._y(-0.075, 0.030, 0.034, skin, 0.001 * side), F._y(-0.090, 0.046, 0.051, skin, 0.001 * side)] if top == "shirt" else [F._y(0.034 if not she else 0.024, 0.014, 0.020, skin, -0.044 * side), F._y(0.022 if not she else 0.014, 0.034, 0.040, skin, -0.028 * side), F._y(-0.010, 0.0465, 0.0520, skin, -0.007 * side), F._y(-0.05, 0.050, 0.054, skin, 0.002 * side)]          # (nothing under the sleeve that could come through)
		F._loft(ar, F._smooth(under + [F._y(-0.12, 0.046, 0.051, skin, 0.001 * side, -0.003), F._y(-0.165, 0.0445, 0.0495, skin, 0, -0.004), F._y(-0.200, 0.030, 0.034, skin, 0, -0.003), F._y(-0.225, 0.006, 0.007, skin, 0, -0.003)], 3), 18)
		out["arm%d" % i] = F._done(ar)
		var fo: SurfaceTool = F._new()
		F._loft(fo, F._smooth([F._y(-0.156, 0.0454, 0.0505, skin, 0, -0.004), F._y(-0.190, 0.0430, 0.0480, skin, 0, -0.003), F._y(-0.240, 0.0392, 0.0430, skin, 0, -0.002), F._y(-0.295, 0.0375, 0.0405, skin, 0, -0.006), F._y(-0.35, 0.041, 0.043, skin, 0, -0.024), F._y(-0.44, 0.033, 0.034, skin, 0, -0.063), F._y(-0.51, 0.027, 0.029, skin, 0, -0.097)], 3), 18, false)
		Face.hand(fo, side, skin)
		out["fore%d" % i] = F._done(fo)
	var th: SurfaceTool = F._new()
	if top != "suit":
		F._loft(th, F._smooth([F._y(0.02, 0.082, 0.094, shorts), F._y(-0.10, 0.092, 0.100, shorts), F._y(-0.22, 0.095, 0.103, shorts), F._y(-0.30, 0.097, 0.105, shorts), F._y(-0.303, 0.088, 0.096, shorts.darkened(0.35))], 3), 22)
	F._loft(th, F._smooth([F._y(0.03, 0.074, 0.084, skin), F._y(-0.05, 0.082, 0.091, skin), F._y(-0.12, 0.080, 0.088, skin), F._y(-0.30, 0.0640, 0.0700, skin), F._y(-0.325, 0.0610, 0.0668, skin), F._y(-0.360, 0.042, 0.046, skin, 0, -0.002), F._y(-0.385, 0.008, 0.009, skin)], 3), 18)
	out["thigh"] = F._done(th)
	var sh: SurfaceTool = F._new()
	F._loft(sh, F._smooth([F._y(0.128, 0.0642, 0.0702, skin), F._y(0.090, 0.0592, 0.0646, skin, 0, -0.001), F._y(0.045, 0.0525, 0.0575, skin, 0, -0.002), F._y(0.005, 0.0480, 0.0530, skin, 0, -0.002), F._y(-0.05, 0.048, 0.054, skin, 0, 0.006), F._y(-0.14, 0.050, 0.060, skin, 0, 0.015), F._y(-0.26, 0.040, 0.047, skin, 0, 0.009), F._y(-0.36, 0.031, 0.036, skin, 0, 0.003), F._y(-0.43, 0.033, 0.040, skin)], 3), 18, false)
	F._ball(sh, Vector3(0, 0.004, -0.0385), Vector3(0.030, 0.034, 0.0155), skin, 14)          # the kneecap
	for e: float in [-1.0, 1.0]:
		F._ball(sh, Vector3(0.022 * e, -0.150, 0.040), Vector3(0.026, 0.075, 0.026), skin, 12)          # two halves of the calf
		F._ball(sh, Vector3(0.031 * e, -0.415, 0.004), Vector3(0.012, 0.015, 0.014), skin, 10)          # and the ankle bones
	out["shin"] = F._done(sh)
	var ft: SurfaceTool = F._new()
	F._loft(ft, F._smooth([F._y(-0.385, 0.031, 0.037, skin, 0, 0.002), F._y(-0.425, 0.036, 0.046, skin, 0, 0.0), F._y(-0.452, 0.034, 0.048, skin, 0, 0.002)], 2), 14)
	F._loft(ft, F._smooth([F._z(0.055, 0.020, 0.016, skin, -0.446), F._z(0.045, 0.032, 0.026, skin, -0.442), F._z(-0.03, 0.036, 0.034, skin, -0.436), F._z(-0.09, 0.042, 0.026, skin, -0.446), F._z(-0.14, 0.044, 0.018, skin, -0.453), F._z(-0.175, 0.036, 0.013, skin, -0.457), F._z(-0.190, 0.014, 0.008, skin, -0.459)], 3), 14)
	for i in 5:                                                    # toes
		var x := -0.030 + i * 0.0155
		var l: float = [0.200, 0.203, 0.198, 0.190, 0.180][i]
		F._ball(ft, Vector3(x, -0.4585, -l + 0.006), Vector3(0.0088 if i > 0 else 0.0115, 0.0085, 0.017), skin, 10)
		F._ball(ft, Vector3(x, -0.4525, -l - 0.004), Vector3(0.0050, 0.0030, 0.0055), skin.lightened(0.22), 8)
	out["foot"] = F._done(ft)
	_made[key] = out
	return out


## The body without a shirt: trunks below, or a swimsuit up to its straps
static func _bare(t: SurfaceTool, suit: Color, shorts: Color, she: bool, whole: bool, w: float) -> void:
	var skin: Color = F.SKIN
	suit.a = F.A_HIDE                                               # (smooth, a little shiny: not woven)
	var low := suit if whole else shorts
	var mid := suit if whole else skin
	var up := suit if whole else skin
	F._sq = 2.25
	if whole:                                                      # high at the hip, down to the crotch
		F._loft(t, F._smooth([F._y(0.795, 0.045, 0.075, low), F._y(0.825, 0.110, 0.104, low), F._y(0.865, 0.170, 0.128, low), F._y(0.91, 0.184, 0.137, low), F._y(0.985, 0.166 * w, 0.122, mid)], 3), 26)
	else:
		F._loft(t, F._smooth([F._y(0.83, 0.180, 0.134, low), F._y(0.91, 0.181, 0.134, low), F._y(0.975, 0.166, 0.122, low), F._y(0.984, 0.162, 0.118, low.darkened(0.25))], 3), 26)
	F._loft(t, F._smooth([F._y(0.960, 0.158 * w, 0.114, mid), F._y(1.03, 0.150 * w, 0.111, mid), F._y(1.09, 0.152 * w, 0.113, mid), F._y(1.17, 0.168 * w, 0.123, up), F._y(1.25, 0.181 * w, 0.131 if not she else 0.134, up, 0, -0.002), F._y(1.31, 0.184 * w, 0.122, up),
		F._y(1.33, 0.183 * w, 0.119, skin), F._y(1.375, 0.174 * w, 0.106, skin), F._y(1.41, 0.140 * w, 0.090, skin), F._y(1.435, 0.095, 0.075, skin), F._y(1.455, 0.066, 0.064, skin)], 3), 28)
	F._sq = 2.0
	for s: float in [-1.0, 1.0]:
		if she:
			F._ball(t, Vector3(0.072 * s, 1.252, -0.092), Vector3(0.064, 0.058, 0.050), up, 18)
			F._loft(t, [[Vector3(0.080 * s, 1.292, -0.118), Vector3(0.011, 0, 0), Vector3(0, 0, -0.004), suit], [Vector3(0.092 * s, 1.385, -0.082), Vector3(0.010, 0, 0), Vector3(0, 0, -0.004), suit], [Vector3(0.094 * s, 1.418, -0.010), Vector3(0.010, 0, 0), Vector3(0, 0.004, 0), suit],
				[Vector3(0.088 * s, 1.375, 0.092), Vector3(0.010, 0, 0), Vector3(0, 0, 0.004), suit], [Vector3(0.076 * s, 1.300, 0.122), Vector3(0.011, 0, 0), Vector3(0, 0, 0.004), suit]], 8)
		else:
			F._ball(t, Vector3(0.074 * s, 1.272, -0.093), Vector3(0.074, 0.050, 0.030), skin, 20)
			F._ball(t, Vector3(0.080 * s, 1.258, -0.1215), Vector3(0.0085, 0.0085, 0.0030), skin.darkened(0.28), 10)
			for i in 3:
				F._ball(t, Vector3(0.032 * s, 1.165 - i * 0.052, -0.106), Vector3(0.030, 0.023, 0.011), skin, 12)
		F._ball(t, Vector3(0.060 * s, 1.418, -0.066), Vector3(0.056, 0.0075, 0.010), skin.lightened(0.04), 12)          # collarbones
		F._ball(t, Vector3(0.078 * s, 1.300, 0.098), Vector3(0.056, 0.066, 0.018), skin if not whole else up, 14)          # shoulder blades
	if not whole:
		F._ball(t, Vector3(0, 1.030, -0.1105), Vector3(0.0055, 0.0075, 0.0030), skin.darkened(0.45), 8)
		for s: float in [-1.0, 1.0]:                                  # the cord of the trunks
			F._loft(t, [[Vector3(0.004 * s, 0.968, -0.123), Vector3(0.0035, 0, 0), Vector3(0, 0, -0.0035), Color(0.95, 0.95, 0.93)], [Vector3(0.016 * s, 0.915, -0.140), Vector3(0.0035, 0, 0), Vector3(0, 0, -0.0035), Color(0.95, 0.95, 0.93)]], 6)


const SHIRTS := [Color(0.86, 0.85, 0.82), Color(0.22, 0.44, 0.66), Color(0.80, 0.32, 0.26), Color(0.34, 0.56, 0.40), Color(0.90, 0.72, 0.30), Color(0.50, 0.64, 0.78), Color(0.62, 0.34, 0.50), Color(0.24, 0.27, 0.34)]
static var _legs := {}
## What colour somebody's trousers are, so that the bit under the shirt is the same
static func _legs_of(m: Mesh) -> Color:
	if m == null or m.get_surface_count() == 0:
		return Color(0.17, 0.20, 0.29)
	if not _legs.has(m):
		var c: Variant = m.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		_legs[m] = c[(c as PackedColorArray).size() / 2] if c is PackedColorArray and not (c as PackedColorArray).is_empty() else Color(0.17, 0.20, 0.29)
	return _legs[m]


## Somebody of today in a T-shirt over their own trousers and shoes, from May to September, and back into the coat (seasons.gd). Not the children (playground.gd dresses them), nor anybody in a costume
static func light(f: Node3D, yes: bool) -> void:
	if not f.kind in ["today", "today_w"] or f.has_meta("bare") or yes == f.has_meta("coat"):
		return
	if yes:
		var was := [f._coat, f._parts[1].visible, 9.0]
		if f._real:
			was[2] = (f._real.get_instance_shader_parameter("how") as Vector4).y
		for i: int in [0, 2, 3, 7, 8]:
			was.append(f._parts[i].mesh)
		f.set_meta("coat", was)
		var m := _parts(SHIRTS[absi(hash(f._n * 71)) % SHIRTS.size()], _legs_of(f._parts[4].mesh), f.kind == "today_w", "shirt")
		f._coat = false
		var at_ := 0
		for k: String in ["torso", "arm0", "fore0", "arm1", "fore1"]:
			f._parts[[0, 2, 3, 7, 8][at_]].mesh = m[k]
			at_ += 1
		if f._real:
			Heads.bare(f)
	else:
		var was: Array = f.get_meta("coat")
		f.remove_meta("coat")
		f._coat = was[0]
		f._parts[1].visible = was[1]
		Heads.hat(f, was[2])
		for i in 5:
			f._parts[[0, 2, 3, 7, 8][i]].mesh = was[3 + i]


## A swimming cap, over short hair
static func cap(f: Node3D, col: Color) -> void:
	if f.has_meta("hair_how"):
		load("res://scripts/locks.gd").give(f, "", Color.WHITE)
	var t: SurfaceTool = F._new()
	col.a = F.A_HIDE
	F._loft(t, F._smooth([F._tip(F._y(0.098, 0.0995, 0.1250, col, 0, 0.016), 0.050), F._tip(F._y(0.125, 0.1045, 0.1330, col, 0, 0.016), 0.036), F._tip(F._y(0.165, 0.1045, 0.1345, col, 0, 0.017), 0.016), F._y(0.205, 0.0965, 0.1250, col, 0, 0.018), F._y(0.240, 0.0750, 0.0980, col, 0, 0.019), F._y(0.262, 0.0380, 0.0480, col, 0, 0.014), F._y(0.268, 0.0060, 0.0080, col, 0, 0.014)], 4), 26)
	var mi := MeshInstance3D.new()
	mi.mesh = F._done(t)
	mi.layers = 4
	f._head.add_child(mi)
	Heads.hat(f, 0.110)


static func still(f: Node3D) -> void:
	f.set_process(false)


## The crawl, lying in the water: t goes round once (TAU) for every two strokes. The figure lies with its head towards -z when its holder doesn't turn it
static func crawl(f: Node3D, t: float) -> void:
	f.rotation.x = -PI * 0.5
	f._head.rotation.x = 0.55
	for i in 2:
		arm(f, i, wrapf(-t + PI * i, -PI, PI))
		f._leg[i].rotation.x = 0.20 * sin(t * 3.0 + PI * i)
		f._shin[i].rotation.x = -0.18 - 0.14 * sin(t * 3.0 + PI * i - 0.8)
		f._foot[i].rotation.x = -1.0
	f._body.rotation.y = 0.30 * sin(t)
	bent(f)


## One arm of somebody lying down: PI ahead, half PI straight down, 0 back along the side; below nothing it comes over the water with the elbow up
static func arm(f: Node3D, i: int, a: float) -> void:
	var s := 1.0 if i == 0 else -1.0
	f._arm[i].rotation = Vector3(a, 0, s * 0.10)
	f._elbow[i].rotation = Vector3(1.0 * maxf(0.0, sin(-a)) + 0.35 * maxf(0.0, sin(a)), 0, 0)
	bent(f)


## On a slide: legs out in front, leaning back; up: arms in the air
static func sit_down(f: Node3D, up := false) -> void:
	still(f)
	f.position = Vector3(0, -0.80, 0.0)
	f._body.transform = Transform3D(Basis(Vector3.RIGHT, 0.30), Vector3(0, 0.90, 0) - Basis(Vector3.RIGHT, 0.30) * Vector3(0, 0.90, 0))
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		f._leg[i].rotation = Vector3(1.22, 0, s * 0.04)
		f._shin[i].rotation = Vector3(-0.14 - 0.05 * i, 0, 0)
		f._foot[i].rotation = Vector3(-0.35, 0, 0)
		f._arm[i].rotation = Vector3(2.7, 0, s * 0.45) if up else Vector3(-0.30, 0, s * 0.30)
		f._elbow[i].rotation = Vector3(0.35 if up else 0.15, 0, 0)
	f._head.rotation.x = -0.18
	bent(f)


## Standing on a board: knees bent, arms out
static func surf(f: Node3D) -> void:
	still(f)
	f._body.transform = Transform3D(Basis(Vector3.RIGHT, -0.24), Vector3(0, 0.78, 0) - Basis(Vector3.RIGHT, -0.24) * Vector3(0, 0.90, 0))
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		f._leg[i].rotation = Vector3(0.95, 0, s * 0.34)
		f._shin[i].rotation = Vector3(-1.02, 0, 0)
		f._foot[i].rotation = Vector3(0.28, 0, -s * 0.30)
		f._arm[i].rotation = Vector3(0.35, 0, s * (1.25 if i == 0 else 1.05))
		f._elbow[i].rotation = Vector3(0.45, 0, 0)
	f._head.rotation = Vector3(0.10, 0.75, 0)
	bent(f)
