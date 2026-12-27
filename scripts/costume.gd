extends RefCounted
## Your clothes (data/clothes.gd), on a figure from folk.gd: figure() makes one of you, wear() gives any of today's figures another outfit. Made of the same rings as folk.gd's own clothes, so they move with the body. sleeves(): what your own arms look like.
## True to life where it can be: Silesia: dark cloth, silk apron, rows of buttons, a bright kerchief; Kraków: striped trousers, blue coat with tassels, red cap with a peacock feather, corals and a wreath; Podhale: white wool with parzenice, a wide belt, a black hat with shells.

const F := preload("res://scripts/folk.gd")
const Face := preload("res://scripts/face.gd")
const Heads := preload("res://scripts/heads.gd")
const Clothes := preload("res://scripts/data/clothes.gd")
static var _made := {}
const WHITE := Color(0.93, 0.92, 0.88)
const RED := Color(0.76, 0.10, 0.10)
const BLACK := Color(0.055, 0.052, 0.058)
const GOLD := Color(0.86, 0.66, 0.24, 0.5)
const LEATHER := Color(0.42, 0.25, 0.12, 0.85)
const NAVY := Color(0.09, 0.13, 0.28)
const WOOL := Color(0.90, 0.87, 0.78)


## You, in what you're wearing (look: which of Clothes.LOOKS)
static func figure(look: int, id: String) -> Node3D:
	var q: Array = Clothes.LOOKS[posmod(look, Clothes.LOOKS.size())]
	var f: Node3D = F.new()
	f.setup(q[0], q[1])
	f.hold("")
	Heads.bare(f)
	Heads.become(f, ["y1", "y3", "y2", "y4", "y5", "y6"][posmod(look, 6)], [Color(0.36, 0.24, 0.12), Color(0.16, 0.11, 0.08), Color(0.30, 0.20, 0.12), Color(0.60, 0.46, 0.27), Color(0.44, 0.22, 0.10), Color(0.24, 0.16, 0.10)][posmod(look, 6)], false)
	wear(f, id, q[0] == "today_w")
	return f


## [the sleeve, the hand] for your own arms
static func sleeves(id: String) -> Array:
	match id:
		"warm": return [Color(0.16, 0.22, 0.38), Color(0.72, 0.14, 0.14, F.A_KNIT)]
		"rain": return [Color(0.93, 0.72, 0.08, F.A_HIDE), F.SKIN]
		"sport": return [Color(0.10, 0.30, 0.62), F.SKIN]
		"fan": return [Color(0.80, 0.79, 0.77, F.A_KNIT), Color(0.76, 0.10, 0.12, F.A_KNIT)]
		"silesia", "krakow", "mountain": return [WHITE, F.SKIN]
		"hussar": return [Color(0.66, 0.08, 0.10), F.SKIN]
	return [Color(0.16, 0.22, 0.34, F.A_PLAID), F.SKIN]


static func wear(f: Node3D, id: String, she: bool) -> void:
	var m := _parts(id, she)
	f._coat = m["cloth"]
	f._longest = m["stride"]
	f._parts[0].mesh = m["torso"]
	for s in 2:
		var i := 2 + 5 * s
		f._parts[i].mesh = m["arm%d" % s]
		f._parts[i + 1].mesh = m["fore%d" % s]
		f._parts[i + 2].mesh = m["thigh"]
		f._parts[i + 3].mesh = m["shin"]
		f._parts[i + 4].mesh = m["foot"]
	Heads.hat(f, 0.207 if m.has("hat") else 9.0)
	if m.has("hat"):
		var big := 1.075 if she else 1.03                                  # (a little larger over long hair, and tipped back so that it's off the eyes; longer than it's wide, like a skull)
		f._put(f._head, m["hat"], Vector3.ZERO).transform = Transform3D(Basis(Vector3.RIGHT, 0.10) * Basis.from_scale(Vector3(big + 0.02, 1.02, big + 0.09)), Vector3(0, 0.030, -0.004))
	if id == "hussar":
		f._back_wings()


## What an outfit's made of: top (the body's upper half), low (from the waist to the hem), hem and how wide it is there, sleeve, legs, shin, shoe, hand
static func _spec(id: String, she: bool) -> Dictionary:
	var jeans := Color(0.20, 0.27, 0.42)
	var s := {"top": Color(0.16, 0.22, 0.34, F.A_PLAID), "hem": 0.84, "flare": 0.190, "legs": jeans, "shoe": Color(0.80, 0.79, 0.76, F.A_HIDE), "hand": F.SKIN}
	match id:
		"warm": s.merge({"top": Color(0.16, 0.22, 0.38), "hem": 0.52, "flare": 0.232, "legs": Color(0.13, 0.13, 0.16), "shin": Color(0.30, 0.20, 0.13, F.A_HIDE), "shoe": Color(0.30, 0.20, 0.13, F.A_HIDE), "hand": Color(0.72, 0.14, 0.14, F.A_KNIT)}, true)
		"rain": s.merge({"top": Color(0.93, 0.72, 0.08, F.A_HIDE), "hem": 0.50, "flare": 0.250, "shin": Color(0.10, 0.34, 0.24, F.A_HIDE), "shoe": Color(0.10, 0.34, 0.24, F.A_HIDE)}, true)
		"sport": s.merge({"top": Color(0.10, 0.30, 0.62), "legs": Color(0.10, 0.30, 0.62), "shoe": Color(0.90, 0.90, 0.92, F.A_HIDE)}, true)
		"fan": s.merge({"top": Color(0.80, 0.79, 0.77, F.A_KNIT), "hand": Color(0.76, 0.10, 0.12, F.A_KNIT)}, true)
		"silesia":
			if she:
				s.merge({"top": Color(0.10, 0.09, 0.12), "low": Color(0.12, 0.11, 0.18), "hem": 0.17, "flare": 0.340, "sleeve": WHITE, "legs": WHITE, "shoe": BLACK}, true)
			else:
				s.merge({"top": Color(0.10, 0.13, 0.24), "hem": 0.80, "flare": 0.196, "sleeve": WHITE, "legs": Color(0.62, 0.47, 0.28, F.A_HIDE), "shin": Color(0.07, 0.065, 0.06, F.A_HIDE), "shoe": Color(0.07, 0.065, 0.06, F.A_HIDE)}, true)
		"krakow":
			if she:
				s.merge({"top": Color(0.09, 0.07, 0.10), "low": Color(0.70, 0.12, 0.16), "hem": 0.30, "flare": 0.345, "sleeve": WHITE, "legs": WHITE, "shin": Color(0.62, 0.08, 0.08, F.A_HIDE), "shoe": Color(0.62, 0.08, 0.08, F.A_HIDE)}, true)
			else:
				s.merge({"top": NAVY, "hem": 0.46, "flare": 0.250, "sleeve": WHITE, "legs": WHITE, "stripes": RED, "shin": Color(0.07, 0.065, 0.06, F.A_HIDE), "shoe": Color(0.07, 0.065, 0.06, F.A_HIDE)}, true)
		"mountain":
			if she:
				s.merge({"top": Color(0.45, 0.06, 0.12), "low": Color(0.12, 0.34, 0.22), "hem": 0.32, "flare": 0.330, "sleeve": WHITE, "legs": WHITE, "shoe": LEATHER}, true)
			else:
				s.merge({"top": WHITE, "legs": WOOL, "shoe": LEATHER, "seam": Color(0.10, 0.16, 0.42)}, true)
		"hussar": s.merge({"top": Color(0.66, 0.08, 0.10), "hem": 0.56, "flare": 0.226, "legs": Color(0.62, 0.10, 0.10), "shin": Color(0.72, 0.56, 0.20, F.A_HIDE), "shoe": Color(0.72, 0.56, 0.20, F.A_HIDE)}, true)
	for k: Array in [["low", "top"], ["sleeve", "top"], ["shin", "legs"]]:
		if not s.has(k[0]):
			s[k[0]] = s[k[1]]
	return s


static func _parts(id: String, she: bool) -> Dictionary:
	var key := id + str(she)
	if _made.has(key):
		return _made[key]
	var q := _spec(id, she)
	var out := {}
	var top: Color = q["top"]
	var low: Color = q["low"]
	var hem: float = q["hem"]
	var fl: float = q["flare"]
	var n := 0.90 if she else 1.0
	var skirt := hem < 0.76
	var t: SurfaceTool = F._new()
	var up := maxf(0.0, fl - 0.225)
	var body: Array = F._smooth([F._y(hem, fl, fl * 0.86, low), F._y(maxf(hem + 0.02, 0.80), 0.196 + up * 0.42, 0.152 + up * 0.40, low), F._y(0.91, 0.189, 0.143, low), F._y(0.985, 0.171 * n, 0.127, low if low != top else top), F._y(1.02, 0.169 * n, 0.127 * n, top), F._y(1.06, 0.171 * n, 0.128 * n, top),
		F._y(1.17, 0.184 * n, 0.137 * n, top, 0, -0.002), F._y(1.25, 0.194 * n, 0.141 if not she else 0.150, top, 0, -0.003 if not she else -0.012), F._y(1.32, 0.196 * n, 0.134 if not she else 0.137, top, 0, 0.0 if not she else -0.006), F._y(1.375, 0.187 * n, 0.116, top, 0, 0.004),
		F._y(1.415, 0.160 * n, 0.097, top, 0, 0.007), F._y(1.445, 0.108, 0.084, top, 0, 0.010), F._y(1.462, 0.080, 0.074, top.darkened(0.12), 0, 0.009)], 3)
	F._front_of = body
	F._front_folds = 0.0 if not skirt else (0.046 if hem < 0.36 else 0.022)
	F._on_body = true
	F._sq = 2.45 if not she else 2.2
	F._cloth = skirt
	out["cloth"] = skirt
	out["stride"] = 0.36 if not skirt else (0.22 if hem < 0.2 else (0.27 if hem < 0.36 else 0.31))
	F._loft(t, body, 28, true, F._front_folds)
	F._sq = 2.0
	F._loft(t, F._smooth([F._y(1.40, 0.060, 0.060, F.SKIN, 0, 0.012), F._y(1.46, 0.057, 0.059, F.SKIN, 0, 0.010), F._y(1.53, 0.055, 0.058, F.SKIN, 0, 0.004)], 2), 18)
	var sl: Color = q["sleeve"]
	for s: float in [-1.0, 1.0]:
		F._ball(t, Vector3(0.158 * s * n, 1.366, 0.004), Vector3(0.074, 0.050, 0.060) if not she else Vector3(0.058, 0.034, 0.050), sl if sl != top and id != "silesia" or she else top, 16)
	if hem > 0.55:
		F._loft(t, F._smooth([F._y(0.735, 0.030, 0.060, q["legs"]), F._y(0.765, 0.095, 0.088, q["legs"]), F._y(0.81, 0.158, 0.112, q["legs"]), F._y(0.93, 0.172, 0.128, q["legs"])], 2), 20)
	_front(t, id, she, q, n)
	F._cloth = false
	F._on_body = false
	out["torso"] = F._done(F._grown(t, "today", 0, she))
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var ar: SurfaceTool = F._new()
		var fo: SurfaceTool = F._new()
		var w := 1.12 if sl == WHITE else (1.0 if id in ["warm", "rain"] else 0.90)          # (folk shirts are wide in the sleeve)
		F.sleeve(ar, fo, side, she, sl, sl, sl.darkened(0.10), w)
		if id == "sport":
			for e in 2:
				F._loft(ar, [F._y(0.0, 0.006, 0.008, WHITE, 0.049 * side, -0.014 + 0.028 * e), F._y(-0.17, 0.006, 0.008, WHITE, 0.045 * side, -0.014 + 0.028 * e)], 6)
				F._loft(fo, [F._y(-0.158, 0.006, 0.008, WHITE, 0.046 * side, -0.014 + 0.028 * e), F._y(-0.30, 0.006, 0.008, WHITE, 0.043 * side, -0.018 + 0.024 * e), F._y(-0.45, 0.006, 0.008, WHITE, 0.040 * side, -0.080 + 0.024 * e)], 6)
		if id == "hussar":                                                # a painted plate on the shoulder and the forearm
			F._loft(ar, F._smooth([F._y(-0.09, 0.070, 0.074, F.IRON), F._y(-0.02, 0.073, 0.077, F.IRON), F._y(0.030, 0.052, 0.056, F.IRON, -0.012 * side), F._y(0.050, 0.020, 0.024, F.IRON, -0.02 * side)], 2), 16, false)
			F._loft(fo, [F._y(-0.33, 0.056, 0.060, F.IRON, 0, -0.020), F._y(-0.47, 0.046, 0.048, F.IRON, 0, -0.078)], 16, false)
		Face.hand(fo, side, q["hand"])
		if id in ["warm", "fan"]:                                          # mittens: thicker, with a turned-over edge
			F._loft(fo, F._smooth([F._y(-0.465, 0.043, 0.046, (q["hand"] as Color).lightened(0.5) if id == "warm" else WHITE, 0, -0.074), F._y(-0.510, 0.043, 0.046, q["hand"], 0, -0.096)], 2), 14, false)
		out["arm%d" % i] = F._done(ar)
		out["fore%d" % i] = F._done(fo)
	_legs(out, id, q)
	var h: SurfaceTool = F._new()
	if _hat(h, id, she):
		out["hat"] = F._done(h)
	_made[key] = out
	return out


static func _legs(out: Dictionary, id: String, q: Dictionary) -> void:
	var legs: Color = q["legs"]
	var shin: Color = q["shin"]
	var shoe: Color = q["shoe"]
	var hid := 0.72 if float(q["hem"]) < 0.66 else 1.0
	var th: SurfaceTool = F._new()
	F._loft(th, F._smooth([F._y(0.02, 0.080 * hid, 0.092 * hid, legs), F._y(-0.10, 0.086 * hid, 0.094 * hid, legs), F._y(-0.20, 0.081 * hid, 0.088 * hid, legs), F._y(-0.305, 0.070, 0.0755, legs, 0, -0.002), F._y(-0.325, 0.066, 0.071, legs, 0, -0.002), F._y(-0.360, 0.046, 0.050, legs, 0, -0.002), F._y(-0.385, 0.010, 0.011, legs)], 4), 18)
	var sh: SurfaceTool = F._new()
	var high := shin != legs
	var thin := 0.020 if high else 0.0                                     # (what's inside a boot)
	F._loft(sh, F._smooth([F._y(0.128, 0.0712, 0.0767, legs, 0, -0.002), F._y(0.090, 0.0675, 0.0728, legs, 0, -0.002), F._y(0.045, 0.0625, 0.0675, legs, 0, -0.003), F._y(0.0, 0.059, 0.063, legs, 0, 0.001), F._y(-0.06, 0.060, 0.066, legs, 0, 0.010), F._y(-0.16, 0.059 - thin, 0.067 - thin, legs, 0, 0.015), F._y(-0.28, 0.052 - thin, 0.058 - thin, legs, 0, 0.009), F._y(-0.40, 0.052 - thin, 0.062 - thin, legs, 0, 0.0)], 3), 18, false)
	if high:                                                              # boots to under the knee
		F._loft(sh, F._smooth([F._y(-0.035, 0.066, 0.073, shin.darkened(0.15), 0, 0.007), F._y(-0.050, 0.068, 0.075, shin, 0, 0.009), F._y(-0.16, 0.065, 0.073, shin, 0, 0.014), F._y(-0.28, 0.056, 0.063, shin, 0, 0.009), F._y(-0.38, 0.050, 0.058, shin, 0, 0.003), F._y(-0.425, 0.050, 0.062, shin, 0, 0.0)], 3), 18, false)
	for i in 9 if q.has("stripes") else 0:                                  # red stripes down white trousers
		var a := TAU * (i + 0.5) / 9.0
		for pt: Array in [[th, [[0.0, 0.0805, 0.092], [-0.10, 0.0865, 0.0945], [-0.20, 0.0815, 0.0885], [-0.31, 0.0705, 0.0760]]], [sh, [[0.128, 0.0717, 0.0772], [0.090, 0.0680, 0.0733], [0.045, 0.0630, 0.0680], [0.0, 0.0595, 0.0635], [-0.05, 0.0605, 0.0660]]]]:
			var rings: Array = []
			for y: Array in pt[1]:
				var k := hid if y[0] > -0.25 and pt[0] == th else 1.0
				rings.append([Vector3(cos(a) * y[1] * k, y[0], sin(a) * y[2] * k), Vector3(-sin(a) * 0.0085, 0, cos(a) * 0.0085), Vector3(cos(a) * 0.0022, 0, sin(a) * 0.0022), q["stripes"]])
			F._loft(pt[0], rings, 6)
	if q.has("seam"):                                                      # the blue braid down a highlander's trousers, and the parzenica: a heart of it on each thigh
		var c: Color = q["seam"]
		for s: float in [-1.0, 1.0]:
			F._loft(th, [F._y(0.0, 0.004, 0.012, c, 0.082 * s), F._y(-0.20, 0.004, 0.012, c, 0.082 * s), F._y(-0.31, 0.004, 0.010, c, 0.070 * s)], 6)
			F._loft(sh, [F._y(0.128, 0.004, 0.010, c, 0.0715 * s), F._y(0.0, 0.004, 0.010, c, 0.060 * s), F._y(-0.38, 0.004, 0.010, c, 0.053 * s, 0.006)], 6)
		for i in 14:
			var a := TAU * i / 14.0
			var x := 0.030 * pow(sin(a), 3.0)
			var y := -0.115 + 0.0024 * (13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
			F._ball(th, Vector3(x, y, -sqrt(maxf(0.0, 1.0 - pow(x / 0.086, 2.0))) * 0.0945), Vector3(0.0075, 0.0085, 0.005), c if i % 2 == 0 else RED, 8)
	if id == "sport":
		for s: float in [-1.0, 1.0]:
			for e in 2:
				F._loft(th, [F._y(0.0, 0.005, 0.007, WHITE, 0.081 * s, -0.012 + 0.024 * e), F._y(-0.20, 0.005, 0.007, WHITE, 0.081 * s, -0.012 + 0.024 * e), F._y(-0.31, 0.005, 0.007, WHITE, 0.0705 * s, -0.012 + 0.024 * e)], 6)
				F._loft(sh, [F._y(0.128, 0.005, 0.007, WHITE, 0.0715 * s, -0.012 + 0.024 * e), F._y(0.0, 0.005, 0.007, WHITE, 0.060 * s, -0.010 + 0.024 * e), F._y(-0.38, 0.005, 0.007, WHITE, 0.053 * s, -0.004 + 0.024 * e)], 6)
	out["thigh"] = F._done(th)
	out["shin"] = F._done(sh)
	var ft: SurfaceTool = F._new()
	F._loft(ft, F._smooth([F._y(-0.372, 0.030, 0.036, shoe, 0, 0.002), F._y(-0.392, 0.045, 0.053, shoe, 0, 0.001), F._y(-0.425, 0.046, 0.056, shoe, 0, -0.001), F._y(-0.452, 0.043, 0.058, shoe, 0, 0.002)], 2), 16)
	F._loft(ft, F._smooth([F._z(0.066, 0.022, 0.018, shoe, -0.446), F._z(0.058, 0.034, 0.030, shoe, -0.440), F._z(0.015, 0.042, 0.043, shoe, -0.430), F._z(-0.035, 0.044, 0.043, shoe, -0.431), F._z(-0.085, 0.048, 0.034, shoe, -0.440), F._z(-0.135, 0.051, 0.027, shoe, -0.446), F._z(-0.175, 0.046, 0.024, shoe, -0.448), F._z(-0.212, 0.018, 0.013, shoe, -0.455)], 3), 16)
	var under := shoe.darkened(0.5) if id != "sport" else Color(0.10, 0.30, 0.62)
	F._loft(ft, F._smooth([F._z(0.070, 0.024, 0.0075, under, -0.4670), F._z(0.050, 0.040, 0.0075, under, -0.4670), F._z(-0.03, 0.043, 0.0070, under, -0.4675), F._z(-0.12, 0.055, 0.0065, under, -0.4680), F._z(-0.175, 0.049, 0.0065, under, -0.4680), F._z(-0.216, 0.018, 0.0060, under, -0.4675)], 3), 12)
	out["foot"] = F._done(ft)


## A ring round the body at a height, a little outside it
static func _ring(t: SurfaceTool, y0: float, y1: float, c: Color, by := 0.004) -> void:
	var at := func(y: float) -> Array:
		for i in F._front_of.size() - 1:
			var a: Array = F._front_of[i]
			var b: Array = F._front_of[i + 1]
			if y <= b[0].y:
				var k := clampf((y - a[0].y) / maxf(b[0].y - a[0].y, 0.0001), 0.0, 1.0)
				return F._y(y, lerpf(a[1].x, b[1].x, k) + by, absf(lerpf(a[2].z, b[2].z, k)) + by, c, 0, lerpf(a[0].z, b[0].z, k))
		return F._y(y, 0.1, 0.1, c)
	F._sq = 2.45
	F._loft(t, [at.call(y0), at.call((y0 + y1) * 0.5), at.call(y1)], 28, false)
	F._sq = 2.0


static func _scarf(t: SurfaceTool, a: Color, b: Color, ends := true) -> void:
	F._loft(t, F._smooth([F._y(1.432, 0.116, 0.098, a.darkened(0.10), 0, 0.004), F._y(1.456, 0.110, 0.104, a, 0, 0.0), F._y(1.488, 0.094, 0.094, b, 0, 0.0), F._y(1.508, 0.072, 0.072, b.darkened(0.15), 0, 0.003)], 3), 22)
	if ends:
		for i in 6:
			F._sewn(t, 0.042, 1.16 + i * 0.045, 1.205 + i * 0.045, 0.036, 0.015, a if i % 2 == 0 else b, -0.004)
		for i in 5:
			F._sewn(t, 0.014 + i * 0.014, 1.135, 1.162, 0.004, 0.013, a)


## Everything that's sewn on in front
static func _front(t: SurfaceTool, id: String, she: bool, q: Dictionary, _n: float) -> void:
	var top: Color = q["top"]
	var dark := top.darkened(0.30)
	match id:
		"home":
			F._sewn(t, 0.0, 0.85, 1.44, 0.016, 0.0035, top.darkened(0.08))
			F._buttons(t, 0.90, 1.42, 7, Color(0.80, 0.76, 0.66))
			for s: float in [-1.0, 1.0]:
				F._pocket(t, 0.082 * s, 1.325, 0.040, 0.095, top)
			F._collar(t, top.darkened(0.05))
		"warm":
			F._sewn(t, 0.022, 0.54, 1.38, 0.0025, 0.004, dark)
			F._buttons(t, 0.72, 1.32, 6, Color(0.30, 0.20, 0.12), 0.045, 0.013)
			for s: float in [-1.0, 1.0]:
				F._pocket(t, 0.110 * s, 0.93, 0.048, 0.11, top)
			_scarf(t, Color(0.78, 0.14, 0.14, F.A_KNIT), Color(0.92, 0.89, 0.80, F.A_KNIT))
		"rain":
			F._sewn(t, 0.0, 0.52, 1.44, 0.020, 0.004, top.darkened(0.08))
			F._buttons(t, 0.66, 1.38, 6, Color(0.95, 0.94, 0.90), 0.0, 0.010)
			for s: float in [-1.0, 1.0]:
				F._pocket(t, 0.110 * s, 0.90, 0.052, 0.12, top)
			F._loft(t, F._smooth([F._y(1.415, 0.132, 0.104, top.darkened(0.06), 0, 0.024), F._y(1.462, 0.116, 0.108, top, 0, 0.028), F._y(1.500, 0.094, 0.094, top.darkened(0.08), 0, 0.026)], 3), 22, false)
		"sport":
			F._sewn(t, 0.0, 0.85, 1.44, 0.0035, 0.005, Color(0.90, 0.90, 0.92, 0.5))
			F._loft(t, F._smooth([F._y(1.430, 0.112, 0.086, top.darkened(0.1), 0, 0.008), F._y(1.475, 0.080, 0.076, WHITE, 0, 0.007), F._y(1.492, 0.074, 0.071, top, 0, 0.007)], 2), 22, false)
			_ring(t, 1.205, 1.245, WHITE)
			_ring(t, 1.250, 1.268, RED)
		"fan":
			_scarf(t, Color(0.94, 0.93, 0.90, F.A_KNIT), Color(0.80, 0.08, 0.12, F.A_KNIT))
			_ring(t, 0.842, 0.880, top.darkened(0.12))
		"silesia":
			if she:
				F._sewn(t, 0.0, 1.05, 1.44, 0.050, 0.0025, WHITE, 0.0, 0.35)                 # the blouse in the opening of the bodice
				for i in 5:
					F._sewn(t, 0.0, 1.09 + i * 0.058, 1.097 + i * 0.058, 0.040 - 0.004 * (4 - i), 0.006, Color(0.80, 0.16, 0.22))
				F._sewn(t, 0.0, 0.22, 1.02, 0.130, 0.034, Color(0.22, 0.34, 0.62, F.A_HIDE), 0.0, 1.15)      # a silk apron, its ribbon and flowers
				for i in 4:
					for j in 3:
						F._ball(t, Vector3(-0.075 + 0.05 * i, 0.32 + 0.035 * float(i % 2) + j * 0.028, F._front(-0.075 + 0.05 * i, 0.34 + j * 0.028) - 0.037), Vector3(0.012, 0.012, 0.004), [Color(0.90, 0.30, 0.42), Color(0.95, 0.82, 0.35), Color(0.92, 0.92, 0.90)][(i + j) % 3], 8)
				_ring(t, 0.985, 1.030, Color(0.78, 0.18, 0.24, F.A_HIDE), 0.006)
				F._loft(t, F._smooth([F._y(1.395, 0.172, 0.112, Color(0.80, 0.12, 0.16, F.A_HIDE), 0, 0.010), F._y(1.440, 0.122, 0.094, Color(0.84, 0.16, 0.18, F.A_HIDE), 0, 0.010), F._y(1.470, 0.084, 0.080, Color(0.72, 0.10, 0.14, F.A_HIDE), 0, 0.008)], 2), 24, false)
			else:
				F._sewn(t, 0.0, 1.10, 1.445, 0.055, 0.0025, WHITE, 0.0, 0.1)
				for s: float in [-1.0, 1.0]:                                                      # two rows of shining buttons, close together; red edges
					F._buttons(t, 0.86, 1.33, 11, GOLD, 0.074 * s, 0.0095)
					F._sewn(t, 0.052 * s, 0.82, 1.36, 0.004, 0.005, RED)
				F._loft(t, F._smooth([F._y(1.425, 0.120, 0.092, Color(0.82, 0.10, 0.12), 0, 0.006), F._y(1.462, 0.092, 0.084, Color(0.88, 0.16, 0.14), 0, 0.006), F._y(1.488, 0.074, 0.074, Color(0.74, 0.08, 0.10), 0, 0.006)], 2), 22, false)
				F._ball(t, Vector3(0, 1.436, -0.092), Vector3(0.028, 0.020, 0.018), Color(0.88, 0.16, 0.14), 10)
				for s: float in [-1.0, 1.0]:
					F._sewn(t, 0.026 * s, 1.30, 1.43, 0.018, 0.010, Color(0.86, 0.14, 0.14), 0.02 * -s)
		"krakow":
			if she:
				for i in 5:
					F._sewn(t, 0.0, 1.09 + i * 0.055, 1.097 + i * 0.055, 0.042, 0.006, RED)
				for s: float in [-1.0, 1.0]:                                                      # sequins and beads in flowers on the velvet
					for i in 9:
						var a := i * 2.4
						var p := Vector2(0.092 + cos(a) * 0.012 * sqrt(i), 1.21 + sin(a) * 0.020 * sqrt(i))
						F._ball(t, Vector3(p.x * s, p.y, F._front(p.x * s, p.y) - 0.003), Vector3(0.0075, 0.0075, 0.004), [GOLD, Color(0.85, 0.2, 0.3), Color(0.3, 0.6, 0.35), Color(0.35, 0.5, 0.85)][i % 4], 8)
				F._sewn(t, 0.0, 0.40, 1.01, 0.120, 0.020, WHITE, 0.0, 1.15)
				for i in 9:                                                                       # lace along the apron's edge
					F._ball(t, Vector3(-0.128 + i * 0.032, 0.398, F._front(-0.128 + i * 0.032, 0.40) - 0.018), Vector3(0.017, 0.013, 0.005), WHITE, 8)
				for i in 26:                                                                      # flowers on the skirt, on both sides of the apron
					var x := (0.15 + 0.030 * float(i % 5)) * (1.0 if i % 2 == 0 else -1.0)
					var y := 0.36 + 0.021 * i
					if absf(x) < 0.345 - (y - 0.30) * 0.24:
						F._ball(t, Vector3(x, y, F._front(x, y) - 0.004), Vector3(0.018, 0.018, 0.006), [Color(0.95, 0.84, 0.40), Color(0.95, 0.92, 0.88), Color(0.40, 0.66, 0.36)][i % 3], 9)
				for r in 3:                                                                        # three strings of corals
					for i in 17:
						var a := PI * (i / 16.0)
						var rr := 0.066 + 0.015 * r
						F._ball(t, Vector3(cos(a) * rr, 1.452 - sin(a) * (0.030 + 0.026 * r), -0.074 - sin(a) * (0.022 + 0.012 * r)), Vector3.ONE * (0.0085 + 0.001 * r), Color(0.80, 0.10, 0.08, F.A_HIDE), 8)
			else:
				F._sewn(t, 0.0, 0.49, 1.44, 0.030, 0.0110, WHITE, 0.0, 0.9)
				for s: float in [-1.0, 1.0]:                                                      # crimson edges and rows of tassels
					F._sewn(t, 0.036 * s, 0.49, 1.43, 0.006, 0.0135, RED)
					for i in 7:
						var y := 0.86 + i * 0.075
						F._sewn(t, 0.072 * s, y, y + 0.010, 0.030, 0.012, RED)
						F._ball(t, Vector3(0.100 * s, y - 0.012, F._front(0.100 * s, y) - 0.007), Vector3(0.007, 0.017, 0.006), RED, 8)
				_ring(t, 0.995, 1.050, LEATHER, 0.010)
				for i in 13:                                                                      # brass rings hanging on the belt
					var x := -0.15 + i * 0.025
					F._ball(t, Vector3(x, 0.988, F._front(x, 1.0) - 0.014), Vector3(0.0085, 0.0085, 0.003), GOLD, 8)
				F._sewn(t, 0.0, 1.36, 1.44, 0.008, 0.012, RED)
				F._collar(t, WHITE, 1.05)
		"mountain":
			if she:
				for i in 6:
					F._sewn(t, 0.0, 1.07 + i * 0.052, 1.076 + i * 0.052, 0.034, 0.006, GOLD)
				for s: float in [-1.0, 1.0]:
					for i in 5:                                                                    # a thistle and an edelweiss, embroidered
						var y := 1.12 + i * 0.045
						F._ball(t, Vector3(0.080 * s, y, F._front(0.080 * s, y) - 0.003), Vector3(0.013, 0.011, 0.004), [Color(0.92, 0.92, 0.90), Color(0.45, 0.65, 0.35), Color(0.75, 0.45, 0.75)][i % 3], 8)
				for i in 30:
					var x := (0.025 + 0.036 * float(i % 8)) * (1.0 if i % 2 == 0 else -1.0)
					var y := 0.38 + 0.020 * i
					if absf(x) < 0.335 - (y - 0.32) * 0.23:
						F._ball(t, Vector3(x, y, F._front(x, y) - 0.003), Vector3(0.020, 0.020, 0.005), [Color(0.86, 0.16, 0.22), Color(0.95, 0.60, 0.65), Color(0.95, 0.88, 0.5)][i % 3], 9)
				for i in 17:
					var a := PI * (i / 16.0)
					F._ball(t, Vector3(cos(a) * 0.070, 1.450 - sin(a) * 0.040, -0.074 - sin(a) * 0.026), Vector3.ONE * 0.009, Color(0.80, 0.10, 0.08, F.A_HIDE), 8)
			else:
				F._sewn(t, 0.0, 1.16, 1.44, 0.007, 0.004, Color(0.75, 0.72, 0.66))
				F._ball(t, Vector3(0, 1.36, F._front(0.0, 1.36) - 0.006), Vector3(0.019, 0.023, 0.006), GOLD, 12)          # the brass clasp
				_ring(t, 0.90, 1.075, LEATHER, 0.012)                                              # the belt, as wide as a hand is long
				for i in 3:
					var y := 0.925 + i * 0.055
					F._sewn(t, 0.045, y, y + 0.020, 0.016, 0.020, GOLD)
				for i in 11:
					F._ball(t, Vector3(-0.14 + 0.028 * i, 1.068, F._front(-0.14 + 0.028 * i, 1.068) - 0.014), Vector3.ONE * 0.0045, GOLD, 6)
				for s: float in [-1.0, 1.0]:                                                      # the short coat, hung over the shoulders
					F._loft(t, F._smooth([F._y(0.93, 0.050, 0.105, WOOL, 0.185 * s, 0.030), F._y(1.15, 0.052, 0.112, WOOL, 0.190 * s, 0.022), F._y(1.33, 0.050, 0.105, WOOL, 0.180 * s, 0.014), F._y(1.425, 0.040, 0.074, WOOL, 0.120 * s, 0.014)], 3), 16)
					for i in 5:
						F._ball(t, Vector3(0.178 * s, 1.02 + 0.07 * i, -0.090), Vector3(0.018, 0.018, 0.008), [RED, Color(0.12, 0.30, 0.60), Color(0.20, 0.50, 0.28)][i % 3], 9)
		"hussar":
			F._sq = 2.4                                                                              # the breastplate, a ridge down the middle, brass edges, a painted cross
			F._loft(t, F._smooth([F._y(1.02, 0.186, 0.146, F.IRON.darkened(0.1)), F._y(1.10, 0.190, 0.150, F.IRON), F._y(1.24, 0.204, 0.160, F.IRON.lightened(0.05), 0, -0.006), F._y(1.34, 0.200, 0.144, F.IRON), F._y(1.405, 0.160, 0.112, F.IRON.darkened(0.08), 0, 0.004)], 3), 28, false)
			for i in 3:
				F._loft(t, [F._y(0.80 + i * 0.075, 0.214 - i * 0.008, 0.170 - i * 0.006, F.IRON.darkened(0.15)), F._y(0.885 + i * 0.075, 0.198 - i * 0.006, 0.156 - i * 0.004, F.IRON)], 26, false)
			F._loft(t, [F._y(1.385, 0.181, 0.128, GOLD), F._y(1.410, 0.160, 0.115, GOLD)], 26, false)
			F._sq = 2.0
			F._loft(t, [[Vector3(0, 1.13, -0.158), Vector3(0.010, 0, 0), Vector3(0, 0, -0.006), GOLD], [Vector3(0, 1.31, -0.166), Vector3(0.010, 0, 0), Vector3(0, 0, -0.006), GOLD]], 8)
			F._loft(t, [[Vector3(-0.045, 1.25, -0.164), Vector3(0, 0.010, 0), Vector3(0, 0, -0.006), GOLD], [Vector3(0.045, 1.25, -0.164), Vector3(0, 0.010, 0), Vector3(0, 0, -0.006), GOLD]], 8)
			for i in 9:                                                                               # a spotted "leopard" over one shoulder
				F._ball(t, Vector3(-0.150 + 0.012 * (i % 3), 1.12 + 0.032 * i, 0.105 - 0.006 * i), Vector3(0.060, 0.034, 0.040), Color(0.80, 0.58, 0.26, F.A_HAIR), 10)


## What's on your head; false: nothing
static func _hat(h: SurfaceTool, id: String, she: bool) -> bool:
	match id:
		"warm", "fan":
			var a := Color(0.78, 0.14, 0.14, F.A_KNIT) if id == "warm" else Color(0.94, 0.93, 0.90, F.A_KNIT)
			var b := Color(0.92, 0.89, 0.80, F.A_KNIT) if id == "warm" else Color(0.80, 0.08, 0.12, F.A_KNIT)
			F._loft(h, F._smooth([F._tip(F._y(0.128, 0.1120, 0.1370, b, 0, 0.016), 0.018), F._tip(F._y(0.168, 0.1150, 0.1400, b, 0, 0.016), 0.014), F._y(0.182, 0.1090, 0.1340, a, 0, 0.017), F._y(0.225, 0.1010, 0.1260, a, 0, 0.018), F._y(0.262, 0.0760, 0.0960, b if id == "fan" else a, 0, 0.018), F._y(0.284, 0.0360, 0.0450, b if id == "fan" else a, 0, 0.016), F._y(0.290, 0.0060, 0.0080, a, 0, 0.015)], 3), 24)
			F._ball(h, Vector3(0, 0.308, 0.014), Vector3(0.036, 0.034, 0.036), Color(b, F.A_HAIR), 14)
		"rain":
			var c := Color(0.93, 0.72, 0.08, F.A_HIDE)
			F._loft(h, F._smooth([F._tip(F._y(0.128, 0.176, 0.200, c.darkened(0.12), 0, 0.034), 0.022), F._tip(F._y(0.150, 0.132, 0.158, c, 0, 0.020), 0.016), F._y(0.175, 0.1130, 0.1370, c, 0, 0.017), F._y(0.235, 0.1000, 0.1240, c, 0, 0.018), F._y(0.268, 0.0680, 0.0860, c, 0, 0.017), F._y(0.280, 0.0060, 0.0080, c, 0, 0.016)], 3), 26)
		"silesia":
			if she:                                                        # a wreath of flowers and ribbons down the back
				_wreath(h, [Color(0.88, 0.16, 0.22), Color(0.95, 0.95, 0.93), Color(0.95, 0.70, 0.76)])
			else:
				_round_hat(h, Color(0.06, 0.055, 0.06), 0.170, 0.088, Color(0.80, 0.12, 0.16))
		"krakow":
			if she:
				_wreath(h, [Color(0.86, 0.12, 0.14), Color(0.95, 0.80, 0.25), Color(0.30, 0.46, 0.85)])
			else:                                                          # the four-cornered red cap, black lamb round it, a peacock's feather
				var c := Color(0.80, 0.09, 0.10)
				F._loft(h, F._smooth([F._tip(F._y(0.135, 0.1130, 0.1380, Color(0.09, 0.08, 0.08, F.A_HAIR), 0, 0.016), 0.014), F._tip(F._y(0.185, 0.1150, 0.1400, Color(0.10, 0.09, 0.09, F.A_HAIR), 0, 0.016), 0.012)], 2), 24, false)
				F._sq = 5.0
				F._loft(h, F._smooth([F._y(0.170, 0.104, 0.120, c, 0, 0.016), F._y(0.225, 0.110, 0.124, c, 0, 0.016), F._y(0.262, 0.132, 0.140, c, 0, 0.016), F._y(0.268, 0.120, 0.128, c.darkened(0.1), 0, 0.016), F._y(0.262, 0.004, 0.005, c.darkened(0.1), 0, 0.016)], 2), 28)
				F._sq = 2.0
				_peacock(h, Vector3(0.100, 0.175, -0.030))
		"mountain":
			if she:                                                         # a flowered kerchief, tied at the back
				var c := Color(0.84, 0.12, 0.18)
				F._loft(h, F._smooth([F._tip(F._y(0.090, 0.1060, 0.1340, c, 0, 0.022), 0.060), F._tip(F._y(0.150, 0.1130, 0.1420, c, 0, 0.018), 0.026), F._y(0.205, 0.1050, 0.1330, c, 0, 0.018), F._y(0.250, 0.0780, 0.1000, c, 0, 0.018), F._y(0.274, 0.0060, 0.0080, c, 0, 0.016)], 3), 26)
				for i in 16:
					var a := i * 2.4
					var y := 0.165 + 0.0055 * i
					var r := sqrt(maxf(0.0, 1.0 - pow((y - 0.15) / 0.125, 2.0)))
					F._ball(h, Vector3(cos(a) * 0.112 * r, y, 0.018 + sin(a) * 0.140 * r), Vector3(0.013, 0.010, 0.013), [Color(0.95, 0.92, 0.88), Color(0.95, 0.75, 0.3), Color(0.35, 0.60, 0.35)][i % 3], 8)
				F._loft(h, F._smooth([[Vector3(0, 0.10, 0.155), Vector3(0.045, 0, 0), Vector3(0, 0, 0.018), c], [Vector3(0, -0.01, 0.170), Vector3(0.060, 0, 0), Vector3(0, 0, 0.012), c], [Vector3(0, -0.11, 0.160), Vector3(0.012, 0, 0), Vector3(0, 0, 0.006), c]], 3), 12)
			else:
				_round_hat(h, Color(0.045, 0.043, 0.048), 0.185, 0.080, Color(0.80, 0.10, 0.12))
				for i in 22:                                                    # little shells (kostki) round it, an eagle's feather behind
					var a := TAU * i / 22.0
					F._ball(h, Vector3(cos(a) * 0.1155, 0.192, 0.017 + sin(a) * 0.1405), Vector3(0.0085, 0.011, 0.0085), Color(0.95, 0.93, 0.86, F.A_HIDE), 8)
				F._feather(h, Transform3D(Basis.from_euler(Vector3(0.75, 0.35, 0)), Vector3(-0.095, 0.20, 0.07)), 0.26, 0.045, Color(0.88, 0.86, 0.80), Vector3.RIGHT, Vector3.UP)
		"hussar":
			var c := F.IRON
			F._loft(h, F._smooth([F._tip(F._y(0.120, 0.1160, 0.1410, c.darkened(0.12), 0, 0.016), 0.012), F._y(0.165, 0.1150, 0.1400, c, 0, 0.016), F._y(0.215, 0.1040, 0.1290, c.lightened(0.05), 0, 0.016), F._y(0.265, 0.0680, 0.0850, c, 0, 0.016), F._y(0.290, 0.0140, 0.0160, GOLD, 0, 0.016), F._y(0.325, 0.0040, 0.0040, GOLD, 0, 0.016)], 3), 26)
			F._loft(h, F._smooth([F._tip(F._y(0.128, 0.124, 0.190, c.darkened(0.2), 0, -0.018), -0.020), F._tip(F._y(0.142, 0.116, 0.150, c, 0, 0.006), 0.0)], 2), 24, false)
			for i in 4:                                                        # plates down the neck, one over the ear on each side
				F._loft(h, [[Vector3(-0.085 + 0.004 * i, 0.085 - i * 0.035, 0.105 + 0.012 * i), Vector3(0, 0.022, 0.004), Vector3(-0.01, 0, 0.008), c.darkened(0.06 * i)], [Vector3(0, 0.080 - i * 0.035, 0.158 + 0.012 * i), Vector3(0, 0.022, 0.004), Vector3(0, 0, 0.008), c.darkened(0.06 * i)], [Vector3(0.085 - 0.004 * i, 0.085 - i * 0.035, 0.105 + 0.012 * i), Vector3(0, 0.022, 0.004), Vector3(0.01, 0, 0.008), c.darkened(0.06 * i)]], 8)
			for s: float in [-1.0, 1.0]:
				F._loft(h, F._smooth([F._y(0.120, 0.006, 0.034, c, 0.112 * s, 0.010), F._y(0.060, 0.006, 0.038, c, 0.108 * s, 0.000), F._y(0.005, 0.005, 0.014, c, 0.092 * s, -0.012)], 2), 10)
		_:
			return false
	return true


static func _round_hat(h: SurfaceTool, c: Color, brim: float, tall: float, band: Color) -> void:
	F._loft(h, F._smooth([F._y(0.158, brim, brim * 1.14, c, 0, 0.016), F._y(0.164, brim * 0.99, brim * 1.13, c, 0, 0.016), F._y(0.162, 0.118, 0.143, c, 0, 0.016)], 2), 30, false)
	F._loft(h, F._smooth([F._y(0.156, brim * 0.98, brim * 1.12, c.darkened(0.2), 0, 0.016), F._y(0.156, 0.108, 0.132, c.darkened(0.2), 0, 0.016)], 2), 30, false)
	F._loft(h, F._smooth([F._y(0.160, 0.112, 0.137, c, 0, 0.017), F._y(0.175 + tall * 0.6, 0.106, 0.130, c, 0, 0.017), F._y(0.172 + tall, 0.092, 0.114, c, 0, 0.017), F._y(0.180 + tall, 0.060, 0.076, c, 0, 0.017), F._y(0.178 + tall, 0.004, 0.005, c, 0, 0.017)], 3), 28)
	F._loft(h, [F._y(0.166, 0.1140, 0.1390, band, 0, 0.017), F._y(0.190, 0.1125, 0.1375, band, 0, 0.017)], 28, false)


static func _wreath(h: SurfaceTool, cols: Array) -> void:
	for i in 26:
		var a := TAU * i / 26.0
		var p := Vector3(cos(a) * 0.113, 0.188 + 0.014 * sin(a), 0.017 + sin(a) * 0.138)
		F._ball(h, p, Vector3(0.022, 0.013, 0.022), Color(0.24, 0.42, 0.18), 7)
		if i % 2 == 0:
			var c: Color = cols[(i / 2) % cols.size()]
			for k in 5:
				var g := TAU * k / 5.0
				F._ball(h, p + Vector3(cos(g) * 0.013, 0.014, sin(g) * 0.013), Vector3(0.0125, 0.009, 0.0125), c, 7)
			F._ball(h, p + Vector3(0, 0.021, 0), Vector3.ONE * 0.007, Color(0.95, 0.78, 0.22), 7)
	for i in 5:                                                            # ribbons
		var x := -0.060 + 0.030 * i
		F._loft(h, F._smooth([[Vector3(x, 0.17, 0.152), Vector3(0.013, 0, 0), Vector3(0, 0, 0.003), cols[i % cols.size()]], [Vector3(x * 1.15, 0.02, 0.178), Vector3(0.013, 0, 0), Vector3(0, 0, 0.003), cols[i % cols.size()]], [Vector3(x * 1.4, -0.24 - 0.03 * (i % 2), 0.205), Vector3(0.013, 0, 0), Vector3(0, 0, 0.003), cols[i % cols.size()]]], 3), 8)


static func _peacock(h: SurfaceTool, p: Vector3) -> void:
	for k in 3:
		var d := Vector3(0.10 + 0.05 * k, 0.30 - 0.03 * k, 0.05 * (k - 1)).normalized()
		F._loft(h, [[p, Vector3(0.0022, 0, 0), Vector3(0, 0, 0.0022), Color(0.30, 0.45, 0.20)], [p + d * 0.17, Vector3(0.0016, 0, 0), Vector3(0, 0, 0.0016), Color(0.30, 0.50, 0.22)]], 5)
		for q: Array in [[0.030, Color(0.16, 0.46, 0.24), 0.0], [0.021, Color(0.75, 0.62, 0.20), 0.004], [0.014, Color(0.10, 0.52, 0.62), 0.008], [0.008, Color(0.06, 0.08, 0.34), 0.012]]:
			F._ball(h, p + d * (0.19 - q[2] * 0.4) + Vector3(0, 0, -q[2] * 0.5), Vector3(q[0] * 0.85, q[0] * 1.25, 0.004 + q[2]), q[1], 12)
