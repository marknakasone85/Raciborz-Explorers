extends Node3D
## An animal (kit.gd): its body, how it walks, and what it's doing. setup(kind, n); then it wanders round `home` as far as `roam`, grazes, looks about. come(p): to somebody with food; follow(node); flee(p); `calm`: doesn't move.
## Moves only near you, and is left out of the picture far away.

const Kit := preload("res://scripts/kit.gd")
## Four legs: long: the body; tall: the back; fat; neck: how long; head: how big; leg: how thick; fur, dark (legs, muzzle), pale (belly); ear: how long; walk: metres a second
const BUILD := {
	"goat": {"long": 0.62, "tall": 0.62, "fat": 0.165, "neck": 0.30, "head": 0.125, "leg": 0.034, "furs": [Color(0.90, 0.87, 0.80), Color(0.52, 0.34, 0.20), Color(0.30, 0.28, 0.27), Color(0.76, 0.62, 0.44)], "ear": 0.11, "walk": 0.8, "horns": "goat", "beard": true, "tail": 0.09},
	"sheep": {"long": 0.66, "tall": 0.60, "fat": 0.180, "neck": 0.24, "head": 0.125, "leg": 0.033, "furs": [Color(0.56, 0.35, 0.20), Color(0.46, 0.27, 0.15), Color(0.62, 0.42, 0.26)], "dark": Color(0.12, 0.09, 0.08), "belly": Color(0.12, 0.09, 0.08), "ear": 0.10, "walk": 0.7, "tail": 0.20},
	"pony": {"long": 0.98, "tall": 0.96, "fat": 0.270, "neck": 0.46, "head": 0.175, "leg": 0.052, "furs": [Color(0.40, 0.22, 0.12), Color(0.16, 0.13, 0.12), Color(0.70, 0.52, 0.32)], "ear": 0.09, "walk": 0.9, "mane": true, "tail": 0.55},
	"donkey": {"long": 0.95, "tall": 0.98, "fat": 0.235, "neck": 0.42, "head": 0.170, "leg": 0.044, "furs": [Color(0.48, 0.45, 0.43), Color(0.56, 0.50, 0.44)], "pale": Color(0.86, 0.83, 0.78), "ear": 0.27, "walk": 0.8, "mane": true, "tail": 0.40},
	"deer": {"long": 0.80, "tall": 0.86, "fat": 0.185, "neck": 0.42, "head": 0.125, "leg": 0.032, "furs": [Color(0.66, 0.40, 0.20), Color(0.60, 0.36, 0.18)], "pale": Color(0.93, 0.88, 0.78), "ear": 0.13, "walk": 1.0, "horns": "deer", "spots": true, "tail": 0.13},
	"dog": {"long": 0.50, "tall": 0.46, "fat": 0.115, "neck": 0.17, "head": 0.100, "leg": 0.026, "furs": [Color(0.66, 0.44, 0.22), Color(0.14, 0.12, 0.11), Color(0.84, 0.76, 0.62), Color(0.42, 0.32, 0.24)], "pale": Color(0.93, 0.89, 0.80), "ear": 0.085, "floppy": true, "walk": 1.3, "tail": 0.26},
	"roe": {"long": 0.66, "tall": 0.70, "fat": 0.150, "neck": 0.36, "head": 0.105, "leg": 0.025, "furs": [Color(0.50, 0.35, 0.24), Color(0.45, 0.33, 0.24)], "dark": Color(0.20, 0.15, 0.12), "pale": Color(0.86, 0.80, 0.72), "ear": 0.15, "walk": 1.0, "tail": 0.05},
	"bison": {"long": 1.62, "tall": 1.42, "fat": 0.40, "neck": 0.34, "head": 0.235, "leg": 0.070, "furs": [Color(0.235, 0.165, 0.115), Color(0.27, 0.19, 0.13), Color(0.21, 0.145, 0.10)], "dark": Color(0.11, 0.08, 0.06), "pale": Color(0.20, 0.14, 0.10), "ear": 0.14, "walk": 0.55, "tail": 0.55},
	"beaver": {"long": 0.56, "tall": 0.33, "fat": 0.165, "neck": 0.10, "head": 0.110, "leg": 0.024, "furs": [Color(0.34, 0.21, 0.12), Color(0.30, 0.18, 0.10)], "dark": Color(0.16, 0.11, 0.08), "pale": Color(0.44, 0.29, 0.17), "ear": 0.026, "walk": 0.5, "tail": 0.0},
	"cat": {"long": 0.31, "tall": 0.24, "fat": 0.070, "neck": 0.075, "head": 0.066, "leg": 0.016, "furs": [Color(0.80, 0.50, 0.24), Color(0.16, 0.15, 0.15), Color(0.55, 0.52, 0.49), Color(0.92, 0.90, 0.85)], "pale": Color(0.95, 0.93, 0.88), "ear": 0.040, "walk": 1.0, "tail": 0.27, "stripes": true},
}
static var _kept := {}
var kind := ""
var n := 0
var home := Vector3.ZERO
var roam := 6.0
var box := Vector2.ZERO               # or: not further than this from home, east and south (a pen)
var calm := false
var doing := "stand"                  # stand, graze, walk, come, follow, eat, flee, sit, swim, fly
var to := Vector3.ZERO
var whom: Node3D
var fed := 0
var pace := 0.0
var town: Node3D
var ground := INF                      # indoors: its floor
var water := -INF                      # a duck's: how high the pond is
var _t := 0.0
var _wait := 0.0
var _gait := 0.0
var _late := 0.0
var _body := Node3D.new()
var _head := Node3D.new()
var _legs: Array[Node3D] = []
var _tail := Node3D.new()
var _wings: Array[Node3D] = []
var _down := 0.0                       # the head: 0 up, 1 at the grass
var _spec := {}
var _air := 0.0
var _hop := false


func setup(k: String, i := 0) -> void:
	kind = k
	n = absi(i)
	_t = n * 1.7
	_wait = 0.5 + fposmod(n * 0.77, 3.0)
	_spec = BUILD.get(k, {})
	_hop = k in ["rabbit", "squirrel", "hare"]
	add_child(_body)
	var key := "%s%d" % [k, n % 12]
	if not _kept.has(key):
		var parts := {}
		if _spec.is_empty():
			parts = call("_make_" + {"mallard": "duck", "heron": "wader", "stork": "wader", "hare": "rabbit"}.get(k, k))
		else:
			parts = _four()
		_kept[key] = parts
	var p: Dictionary = _kept[key]
	if k == "hare":
		_body.scale = Vector3(1.35, 1.75, 1.75)
	if k == "bison" and n >= 4:                                         # a calf
		_body.scale = Vector3.ONE * (0.56 if n == 4 else 0.50)
	_put(_body, p["body"])
	_head.position = p.get("neck", Vector3.ZERO)
	_body.add_child(_head)
	_put(_head, p["head"])
	_tail.position = p.get("rump", Vector3.ZERO)
	_body.add_child(_tail)
	if p.has("tail"):
		_put(_tail, p["tail"])
	for q: Array in p.get("legs", []):
		var l := Node3D.new()
		l.position = q[0]
		_body.add_child(l)
		_put(l, q[1])
		_legs.append(l)
	for q: Array in p.get("wings", []):
		var w := Node3D.new()
		w.position = q[0]
		_body.add_child(w)
		_put(w, q[1])
		_wings.append(w)


func _put(on: Node3D, m: Mesh) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.visibility_range_end = 260.0 if kind in ["swan", "roe", "beaver", "bison"] else 130.0 if not kind in ["pigeon", "rabbit", "hedgehog", "squirrel", "cat"] else 70.0
	on.add_child(mi)


# ------------------------------------------------------------------ four legs
func _four() -> Dictionary:
	var s := _spec
	var fur: Color = s["furs"][n % s["furs"].size()]
	var dark: Color = s.get("dark", fur.darkened(0.55))
	var pale: Color = s.get("pale", fur.lightened(0.12))
	var L: float = s["long"]
	var H: float = s["tall"]
	var F: float = s["fat"]
	var hd: float = s["head"]
	var out := {}
	var k := Kit.new()                                                  # the body, its nose towards -z
	var y := H - F * 0.95
	k.limb([Vector3(0, y + F * 0.10, L * 0.52), Vector3(0, y + F * 0.10, L * 0.44), Vector3(0, y + F * 0.04, L * 0.22), Vector3(0, y - F * 0.05, -L * 0.05), Vector3(0, y, -L * 0.30), Vector3(0, y + F * 0.10, -L * 0.45), Vector3(0, y + F * 0.15, -L * 0.52)],
		[F * 0.35, F * 0.84, F * 0.98, F * 1.02, F * 0.98, F * 0.74, F * 0.30], fur, Kit.CLOTH, 20)
	k.limb([Vector3(0, y - F * 0.50, L * 0.30), Vector3(0, y - F * 0.56, 0), Vector3(0, y - F * 0.48, -L * 0.30)], [F * 0.40, F * 0.55, F * 0.45], s.get("belly", pale), Kit.CLOTH, 14)
	if s.get("spots", false):
		for i in 60:
			var h := absi(hash([n, i]))
			var a := (0.25 + 1.05 * float(h % 101) / 100.0) * (1.0 if i % 2 == 0 else -1.0)
			var z := lerpf(-L * 0.36, L * 0.42, float((h / 101) % 97) / 96.0)
			k.ball(Vector3(sin(a) * F * 0.985, y + cos(a) * F * 0.985, z), Vector3.ONE * 0.019, Color(0.95, 0.91, 0.82), Kit.CLOTH, 7)
	if kind == "beaver":                                                # its flat, scaly tail
		k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(0, y - F * 0.62, L * 0.52))
		k.ball(Vector3(0, 0, 0.16), Vector3(0.085, 0.018, 0.19), Color(0.17, 0.14, 0.13), Kit.GLAZE, 18)
		k.at_ = Transform3D()
	if kind == "roe":
		k.ball(Vector3(0, y + F * 0.12, L * 0.515), Vector3(F * 0.50, F * 0.62, 0.030), Color(0.97, 0.96, 0.93), Kit.CLOTH, 14)
	if kind == "bison":                                                 # the hump over the shoulders, and the shaggy front half
		k.limb([Vector3(0, y + F * 0.55, L * 0.20), Vector3(0, y + F * 0.92, -L * 0.10), Vector3(0, y + F * 0.98, -L * 0.28), Vector3(0, y + F * 0.45, -L * 0.46)], [F * 0.30, F * 0.52, F * 0.58, F * 0.42], fur, Kit.CLOTH, 16)
		for i in 130:
			var h := absi(hash([n, i, 5]))
			var a := (0.20 + 2.0 * float(h % 101) / 100.0) * (1.0 if i % 2 == 0 else -1.0)
			var z := lerpf(-L * 0.47, -L * 0.02, float((h / 101) % 97) / 96.0)
			var o := Vector3(sin(a) * F * 1.0, y + F * 0.12 + cos(a) * F * 1.12, z)
			k.limb([o, o + Vector3(sin(a) * 0.035, -0.07, 0.03), o + Vector3(sin(a) * 0.02, -0.17, 0.05)], [0.045, 0.035, 0.008], fur.darkened(0.06 * float(i % 4)), Kit.CLOTH, 5)
	if s.get("stripes", false) and n % 4 == 0:
		for i in 5:
			var z := -L * 0.30 + i * L * 0.15
			k.limb([Vector3(-F * 0.92, y + F * 0.25, z), Vector3(-F * 0.62, y + F * 0.80, z), Vector3(0, y + F * 1.035, z), Vector3(F * 0.62, y + F * 0.80, z), Vector3(F * 0.92, y + F * 0.25, z)], [0.002, 0.006, 0.007, 0.006, 0.002], fur.darkened(0.4), Kit.CLOTH, 6)
	if kind == "donkey":                                                # the dark cross on its back
		k.limb([Vector3(0, y + F * 1.10, L * 0.42), Vector3(0, y + F * 0.985, 0), Vector3(0, y + F * 1.02, -L * 0.38)], 0.013, dark, Kit.CLOTH, 6)
	out["body"] = k.mesh()
	k = Kit.new()                                                       # neck and head, turning where the neck begins
	var nk: float = s["neck"]
	var top := Vector3(0, nk * 0.86, -nk * 0.52)
	k.limb([Vector3(0, -F * 0.55, F * 0.75), Vector3(0, -F * 0.28, F * 0.30), Vector3(0, nk * 0.30, -nk * 0.14), top + Vector3(0, 0, hd * 0.20)], [F * 0.20, F * 0.74, F * 0.50 + hd * 0.10, hd * 0.56], fur, Kit.CLOTH, 16)
	var long := 1.75 if not kind in ["dog", "cat", "beaver"] else (1.35 if kind == "dog" else 0.95)
	var nose := top + Vector3(0, -hd * 0.55 * long * 0.62, -hd * long)
	k.ball(top, Vector3(hd * 0.60, hd * 0.62, hd * 0.70), fur, Kit.CLOTH, 18)
	k.limb([top + Vector3(0, -hd * 0.05, -hd * 0.15), top.lerp(nose, 0.55), nose], [hd * 0.56, hd * 0.42, hd * 0.27], fur, Kit.CLOTH, 16)
	k.ball(nose + Vector3(0, 0, hd * 0.06), Vector3(hd * 0.30, hd * 0.27, hd * 0.26), pale if kind in ["donkey", "deer", "dog", "cat"] else dark.lerp(fur, 0.45), Kit.CLOTH, 14)
	k.ball(nose + Vector3(0, hd * 0.10, -hd * 0.16), Vector3(hd * 0.15, hd * 0.10, hd * 0.07), Color(0.09, 0.07, 0.07) if kind != "cat" else Color(0.86, 0.52, 0.52), Kit.GLAZE, 10)
	for e: float in [-1.0, 1.0]:
		var eye := top.lerp(nose, 0.26) + Vector3(e * hd * 0.46, hd * 0.20, 0)
		k.ball(eye, Vector3.ONE * hd * (0.115 if not kind in ["cat", "dog"] else 0.15), Color(0.07, 0.05, 0.04) if kind != "cat" else Color(0.55, 0.66, 0.24), Kit.GLAZE, 12)
		k.ball(eye + Vector3(e * hd * 0.075, hd * 0.05, -hd * 0.05), Vector3.ONE * hd * 0.032, Color(1, 1, 1), Kit.GLOW, 6)
		var ear: float = s["ear"]
		var root := top + Vector3(e * hd * 0.38, hd * 0.44, hd * 0.12)
		if s.get("floppy", false):
			k.limb([root, root + Vector3(e * ear * 0.45, ear * 0.12, 0), root + Vector3(e * ear * 0.62, -ear * 0.75, -ear * 0.10)], [ear * 0.24, ear * 0.36, ear * 0.20], fur.darkened(0.30), Kit.CLOTH, 9)
		elif kind == "cat":
			k.turn(root + Vector3(0, -hd * 0.08, 0), [[ear * 0.62, 0.0], [ear * 0.34, ear * 0.7], [0.0001, ear * 1.25]], fur.darkened(0.08), Kit.CLOTH, 9, Vector2(1.0, 0.5))
		else:
			var tip := root + (Vector3(e * ear * 0.85, ear * 0.35, ear * 0.12) if kind != "donkey" and kind != "pony" else Vector3(e * ear * 0.24, ear, ear * 0.05))
			k.limb([root, root.lerp(tip, 0.5) + Vector3(0, ear * 0.04, 0), tip], [ear * 0.13, ear * 0.21, ear * 0.05], fur.darkened(0.10), Kit.CLOTH, 9)
		match str(s.get("horns", "")):
			"goat":
				k.limb([top + Vector3(e * hd * 0.20, hd * 0.50, -hd * 0.05), top + Vector3(e * hd * 0.30, hd * 1.15, hd * 0.30), top + Vector3(e * hd * 0.48, hd * 1.45, hd * 0.95)], [hd * 0.13, hd * 0.10, hd * 0.03], Color(0.42, 0.37, 0.31), Kit.WOOD, 9)
			"deer":
				if n % 3 == 0:                                         # a buck: flat antlers
					var a := top + Vector3(e * hd * 0.22, hd * 0.50, 0)
					k.limb([a, a + Vector3(e * 0.10, 0.12, 0.05), a + Vector3(e * 0.17, 0.27, 0.04)], [0.013, 0.012, 0.016], Color(0.66, 0.56, 0.42), Kit.WOOD, 8)
					k.limb([a + Vector3(e * 0.02, 0.03, 0), a + Vector3(e * 0.05, 0.08, -0.11)], [0.010, 0.004], Color(0.66, 0.56, 0.42), Kit.WOOD, 7)
					k.ball(a + Vector3(e * 0.185, 0.34, 0.03), Vector3(0.014, 0.100, 0.050), Color(0.70, 0.60, 0.46), Kit.WOOD, 14)
					for i in 4:
						k.limb([a + Vector3(e * 0.19, 0.30 + i * 0.045, 0.07), a + Vector3(e * 0.21, 0.34 + i * 0.05, 0.135)], [0.009, 0.003], Color(0.70, 0.60, 0.46), Kit.WOOD, 6)
	if kind == "bison":                                                 # a broad woolly forehead, short horns that turn in, a beard
		k.ball(top + Vector3(0, hd * 0.30, -hd * 0.10), Vector3(hd * 0.80, hd * 0.62, hd * 0.66), dark.lerp(fur, 0.55), Kit.CLOTH, 16)
		for e: float in [-1.0, 1.0]:
			k.limb([top + Vector3(e * hd * 0.62, hd * 0.42, 0), top + Vector3(e * hd * 1.06, hd * 0.62, -hd * 0.05), top + Vector3(e * hd * 1.10, hd * 1.12, -hd * 0.10), top + Vector3(e * hd * 0.86, hd * 1.36, -hd * 0.08)], [hd * 0.17, hd * 0.15, hd * 0.09, hd * 0.02], Color(0.10, 0.09, 0.08), Kit.GLAZE, 9)
		for i in 26:
			var o := top.lerp(nose, 0.15 + 0.6 * fposmod(i * 0.618, 1.0)) + Vector3((fposmod(i * 0.377, 1.0) - 0.5) * hd * 0.8, -hd * 0.42, 0)
			k.limb([o, o + Vector3(0, -hd * 0.45, hd * 0.05), o + Vector3(0, -hd * (0.8 + 0.4 * fposmod(i * 0.29, 1.0)), hd * 0.12)], [hd * 0.13, hd * 0.10, hd * 0.02], dark.lerp(fur, 0.25), Kit.CLOTH, 5)
	if s.get("beard", false):
		k.limb([nose + Vector3(0, -hd * 0.20, hd * 0.18), nose + Vector3(0, -hd * 0.95, hd * 0.25)], [hd * 0.13, hd * 0.02], fur.darkened(0.12), Kit.CLOTH, 8)
	if s.get("mane", false):
		for i in 11:
			var f := i / 10.0
			var o := Vector3(0, -F * 0.05, F * 0.42).lerp(top + Vector3(0, hd * 0.55, hd * 0.30), f)
			if kind == "pony":
				for e: float in [-1.0, 1.0]:
					k.limb([o, o + Vector3(e * 0.075, -0.02, 0.01), o + Vector3(e * 0.105, -0.15, 0.0)], [0.030, 0.030, 0.010], dark, Kit.CLOTH, 7)
			else:
				k.ball(o, Vector3(0.014, 0.038, 0.030), dark, Kit.CLOTH, 8)
		if kind == "pony":                                             # the fringe
			for e: float in [-0.5, 0.0, 0.5]:
				k.limb([top + Vector3(e * 0.05, hd * 0.55, 0), top + Vector3(e * 0.09, hd * 0.35, -hd * 0.62), top + Vector3(e * 0.10, -hd * 0.1, -hd * 0.80)], [0.026, 0.024, 0.008], dark, Kit.CLOTH, 7)
	out["head"] = k.mesh()
	out["neck"] = Vector3(0, y + F * (0.42 if kind != "bison" else 0.02), -L * (0.40 if kind != "bison" else 0.46))
	k = Kit.new()
	var tl: float = s["tail"]
	match kind:
		"pony", "donkey":
			k.limb([Vector3.ZERO, Vector3(0, -tl * 0.18, 0.05), Vector3(0, -tl, 0.05)], [0.030 if kind == "pony" else 0.014, 0.060 if kind == "pony" else 0.014, 0.018 if kind == "pony" else 0.034], dark, Kit.CLOTH, 9)
		"dog":
			k.limb([Vector3.ZERO, Vector3(0, tl * 0.40, tl * 0.45), Vector3(0, tl * 0.85, tl * 0.40)], [0.026, 0.024, 0.008], fur, Kit.CLOTH, 9)
		"cat":
			k.limb([Vector3.ZERO, Vector3(0, tl * 0.30, tl * 0.35), Vector3(0, tl * 0.85, tl * 0.40), Vector3(0, tl * 1.0, tl * 0.28)], [0.016, 0.016, 0.015, 0.008], fur.darkened(0.08), Kit.CLOTH, 9)
		_:
			k.limb([Vector3.ZERO, Vector3(0, -tl * 0.4 if kind != "goat" else tl * 0.6, 0.04), Vector3(0, -tl if kind != "goat" else tl, 0.03)], [0.030, 0.028, 0.010], fur if kind != "deer" else Color(0.95, 0.92, 0.86), Kit.CLOTH, 8)
	out["tail"] = k.mesh()
	out["rump"] = Vector3(0, y + F * 0.45, L * 0.52)
	var lg: float = s["leg"]
	var legs: Array = []
	for z: float in [-L * 0.36, L * 0.38]:
		for e: float in [-1.0, 1.0]:
			k = Kit.new()
			var h := y - F * 0.10
			var back := z > 0.0
			var kn := Vector3(0, -h * 0.50, -0.012 if not back else 0.045 * H)
			k.limb([Vector3(0, F * 0.55, 0), Vector3(0, F * 0.30, 0), Vector3(0, -h * 0.18, 0.0), kn, Vector3(0, -h * 0.90, 0.0), Vector3(0, -h * 0.94, 0)], [F * 0.10, F * 0.44 if back else F * 0.36, lg * 1.75, lg * 1.0, lg * 0.80, lg * 0.85], fur, Kit.CLOTH, 11)
			if kind in ["dog", "cat"]:
				k.ball(Vector3(0, -h + lg * 0.75, -lg * 0.5), Vector3(lg * 1.15, lg * 0.80, lg * 1.55), pale, Kit.CLOTH, 11)
			else:
				k.turn(Vector3(0, -h, -lg * 0.15), [[lg * 1.15, 0.0], [lg * 1.12, lg * 0.4], [lg * 0.86, lg * 1.5]], dark.darkened(0.3), Kit.WOOD, 11)
			legs.append([Vector3(e * F * 0.55, h, z), k.mesh()])
	out["legs"] = legs
	return out


# ------------------------------------------------------------------ small ones and birds
func _make_rabbit() -> Dictionary:
	var fur: Color = [Color(0.62, 0.48, 0.34), Color(0.93, 0.91, 0.87), Color(0.36, 0.34, 0.33), Color(0.80, 0.62, 0.42)][n % 4] if kind == "rabbit" else Color(0.58, 0.42, 0.26)
	var k := Kit.new()
	k.ball(Vector3(0, 0.085, 0.035), Vector3(0.062, 0.076, 0.095), fur, Kit.CLOTH, 18)
	k.ball(Vector3(0, 0.080, -0.045), Vector3(0.048, 0.058, 0.060), fur, Kit.CLOTH, 16)
	k.ball(Vector3(0, 0.085, 0.135), Vector3.ONE * 0.026, Color(0.96, 0.95, 0.92), Kit.CLOTH, 12)
	for e: float in [-1.0, 1.0]:
		k.ball(Vector3(e * 0.045, 0.030, 0.050), Vector3(0.024, 0.030, 0.058), fur, Kit.CLOTH, 12)
		k.ball(Vector3(e * 0.044, 0.012, 0.015), Vector3(0.016, 0.012, 0.050), fur.lightened(0.15), Kit.CLOTH, 10)
		k.ball(Vector3(e * 0.024, 0.016, -0.070), Vector3(0.013, 0.016, 0.026), fur.lightened(0.10), Kit.CLOTH, 10)
	var h := Kit.new()
	h.ball(Vector3(0, 0.030, -0.030), Vector3(0.040, 0.042, 0.052), fur, Kit.CLOTH, 16)
	h.ball(Vector3(0, 0.020, -0.076), Vector3(0.022, 0.020, 0.014), fur.lightened(0.2), Kit.CLOTH, 12)
	h.ball(Vector3(0, 0.028, -0.089), Vector3(0.006, 0.004, 0.004), Color(0.80, 0.45, 0.45), Kit.SOFT, 8)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.034, 0.042, -0.046), Vector3.ONE * 0.0085, Color(0.06, 0.04, 0.04), Kit.GLAZE, 10)
		h.limb([Vector3(e * 0.016, 0.060, -0.010), Vector3(e * 0.024, 0.110, 0.004), Vector3(e * 0.026, 0.155, 0.022)], [0.011, 0.017, 0.006], fur.darkened(0.08), Kit.CLOTH, 10)
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.110, -0.075)}


func _make_squirrel() -> Dictionary:
	var fur := Color(0.70, 0.31, 0.12)
	var k := Kit.new()
	k.limb([Vector3(0, 0.055, 0.060), Vector3(0, 0.085, 0.020), Vector3(0, 0.125, -0.020)], [0.030, 0.042, 0.030], fur, Kit.CLOTH, 14)
	k.ball(Vector3(0, 0.080, -0.018), Vector3(0.024, 0.040, 0.026), Color(0.95, 0.91, 0.84), Kit.CLOTH, 12)
	for e: float in [-1.0, 1.0]:
		k.ball(Vector3(e * 0.030, 0.030, 0.035), Vector3(0.017, 0.028, 0.034), fur, Kit.CLOTH, 11)
		k.limb([Vector3(e * 0.022, 0.105, -0.030), Vector3(e * 0.020, 0.080, -0.055)], [0.009, 0.006], fur, Kit.CLOTH, 7)
	var h := Kit.new()
	h.ball(Vector3(0, 0.022, -0.012), Vector3(0.026, 0.025, 0.032), fur, Kit.CLOTH, 14)
	h.ball(Vector3(0, 0.014, -0.042), Vector3(0.011, 0.010, 0.010), Color(0.90, 0.78, 0.64), Kit.CLOTH, 9)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.021, 0.028, -0.026), Vector3.ONE * 0.0065, Color(0.05, 0.04, 0.03), Kit.GLAZE, 9)
		h.limb([Vector3(e * 0.014, 0.042, -0.004), Vector3(e * 0.019, 0.066, 0.002), Vector3(e * 0.020, 0.084, 0.006)], [0.008, 0.007, 0.002], fur.darkened(0.2), Kit.CLOTH, 7)
	var t := Kit.new()
	t.limb([Vector3.ZERO, Vector3(0, 0.030, 0.050), Vector3(0, 0.100, 0.062), Vector3(0, 0.165, 0.040), Vector3(0, 0.190, 0.080)], [0.012, 0.028, 0.038, 0.034, 0.010], fur.darkened(0.10), Kit.CLOTH, 13)
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.138, -0.026), "tail": t.mesh(), "rump": Vector3(0, 0.045, 0.080)}


func _make_hedgehog() -> Dictionary:
	var k := Kit.new()
	var skin := Color(0.66, 0.50, 0.36)
	k.ball(Vector3(0, 0.062, 0.015), Vector3(0.075, 0.060, 0.100), Color(0.34, 0.25, 0.17), Kit.CLOTH, 18)
	for i in 230:                                                       # its prickles
		var f := (i + 0.5) / 230.0
		var a := i * 2.39996
		var up := 1.0 - 0.98 * f
		var r := sqrt(1.0 - up * up)
		var d := Vector3(cos(a) * r, up, sin(a) * r)
		if d.z < -0.72:
			continue
		var o := Vector3(0, 0.060, 0.015) + d * Vector3(0.072, 0.058, 0.098)
		k.tube([o, o + (d * Vector3(1.1, 1.0, 0.8) + Vector3(0, 0.15, 0.45)).normalized() * 0.030], [0.0030, 0.0006], Color(0.86, 0.77, 0.60) if i % 3 == 0 else Color(0.40, 0.29, 0.19), Kit.WOOD, 4)
	for z: float in [-0.050, 0.065]:
		for e: float in [-1.0, 1.0]:
			k.ball(Vector3(e * 0.040, 0.010, z), Vector3(0.013, 0.012, 0.018), skin.darkened(0.25), Kit.CLOTH, 8)
	var h := Kit.new()
	h.limb([Vector3(0, 0, 0.02), Vector3(0, -0.006, -0.025), Vector3(0, -0.013, -0.062)], [0.040, 0.030, 0.008], skin, Kit.CLOTH, 13)
	h.ball(Vector3(0, -0.012, -0.066), Vector3.ONE * 0.0085, Color(0.06, 0.05, 0.05), Kit.GLAZE, 9)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.021, 0.009, -0.024), Vector3.ONE * 0.0055, Color(0.05, 0.04, 0.04), Kit.GLAZE, 9)
		h.ball(Vector3(e * 0.030, 0.022, 0.002), Vector3(0.012, 0.013, 0.005), skin.darkened(0.15), Kit.CLOTH, 9)
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.048, -0.072)}


func _bird_legs(at: Vector3, wide: float, long: float, thick: float, col: Color, foot: float) -> Array:
	var out: Array = []
	for e: float in [-1.0, 1.0]:
		var k := Kit.new()
		k.limb([Vector3(0, 0.02, 0), Vector3(0, -long * 0.5, 0.012), Vector3(0, -long, 0)], thick, col, Kit.CLOTH, 7)
		for a: float in [-0.5, 0.0, 0.5]:
			k.limb([Vector3(0, -long + thick, 0), Vector3(sin(a) * foot, -long + thick * 0.7, -cos(a) * foot)], [thick, thick * 0.5], col, Kit.CLOTH, 5)
		out.append([at + Vector3(e * wide, 0, 0), k.mesh()])
	return out


func _wing(long: float, wide: float, col: Color, tip: Color) -> Array:          # folded along the body; opens when it flies
	var out: Array = []
	for e: float in [-1.0, 1.0]:
		var k := Kit.new()
		k.ball(Vector3(e * 0.004, -wide * 0.25, long * 0.36), Vector3(0.010, wide * 0.50, long * 0.50), col, Kit.CLOTH, 14)
		k.limb([Vector3(e * 0.004, -wide * 0.16, long * 0.40), Vector3(0, -wide * 0.02, long * 1.0)], [wide * 0.22, 0.004], tip, Kit.CLOTH, 8)
		out.append(k.mesh())
	return out


func _make_pigeon() -> Dictionary:
	var grey: Color = [Color(0.52, 0.55, 0.61), Color(0.60, 0.62, 0.66), Color(0.40, 0.42, 0.47), Color(0.72, 0.60, 0.52), Color(0.90, 0.90, 0.90)][n % 5]
	var k := Kit.new()
	k.limb([Vector3(0, 0.105, 0.125), Vector3(0, 0.105, 0.070), Vector3(0, 0.110, 0.000), Vector3(0, 0.128, -0.050), Vector3(0, 0.150, -0.070)], [0.012, 0.040, 0.054, 0.045, 0.024], grey, Kit.CLOTH, 14)
	k.box(Vector3(0, 0.098, 0.165), Vector3(0.055, 0.008, 0.095), grey.darkened(0.25), Kit.CLOTH, 0.003)
	var h := Kit.new()
	h.limb([Vector3(0, -0.02, 0.01), Vector3(0, 0.020, 0.0)], [0.028, 0.019], Color(0.24, 0.44, 0.40), Kit.GLAZE, 12)
	h.ball(Vector3(0, 0.034, -0.004), Vector3(0.019, 0.019, 0.022), grey.darkened(0.25), Kit.CLOTH, 12)
	h.limb([Vector3(0, 0.030, -0.022), Vector3(0, 0.024, -0.042)], [0.006, 0.002], Color(0.26, 0.24, 0.24), Kit.GLAZE, 7)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.016, 0.038, -0.012), Vector3.ONE * 0.0045, Color(0.90, 0.42, 0.10), Kit.GLAZE, 8)
	var w := _wing(0.150, 0.075, grey, Color(0.15, 0.15, 0.18))
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.155, -0.068), "legs": _bird_legs(Vector3(0, 0.068, -0.005), 0.022, 0.066, 0.0045, Color(0.82, 0.32, 0.30), 0.030), "wings": [[Vector3(-0.050, 0.140, -0.045), w[0]], [Vector3(0.050, 0.140, -0.045), w[1]]]}


func _make_duck() -> Dictionary:
	var he := n % 2 == 0
	var back := Color(0.62, 0.60, 0.57) if he else Color(0.56, 0.42, 0.28)
	var k := Kit.new()                                                  # sits on the water at nought
	k.limb([Vector3(0, 0.085, 0.215), Vector3(0, 0.055, 0.130), Vector3(0, 0.040, 0.020), Vector3(0, 0.050, -0.090), Vector3(0, 0.085, -0.140)], [0.008, 0.060, 0.088, 0.072, 0.030], back, Kit.CLOTH, 16)
	if he:
		k.ball(Vector3(0, 0.058, -0.095), Vector3(0.066, 0.058, 0.055), Color(0.42, 0.22, 0.14), Kit.CLOTH, 14)
		k.limb([Vector3(0, 0.090, 0.190), Vector3(0, 0.118, 0.215), Vector3(0, 0.122, 0.195)], [0.010, 0.007, 0.002], Color(0.08, 0.08, 0.09), Kit.CLOTH, 7)
	else:
		for i in 40:
			var a := (fposmod(i * 0.618, 1.0) - 0.5) * 2.6
			k.ball(Vector3(sin(a) * 0.086, 0.045 + cos(a) * 0.084, -0.07 + 0.20 * fposmod(i * 0.377, 1.0)), Vector3(0.008, 0.006, 0.012), back.darkened(0.45), Kit.CLOTH, 6)
	var h := Kit.new()
	var hc := Color(0.05, 0.34, 0.20) if he else Color(0.60, 0.46, 0.31)
	h.limb([Vector3(0, -0.040, 0.020), Vector3(0, 0.030, 0.0), Vector3(0, 0.075, -0.005)], [0.040, 0.028, 0.026], hc, Kit.GLAZE if he else Kit.CLOTH, 13)
	if he:
		h.turn(Vector3(0, -0.012, 0.012), [[0.0375, -0.005], [0.0390, 0.0], [0.0365, 0.006]], Color(0.95, 0.95, 0.93), Kit.CLOTH, 14)
	h.ball(Vector3(0, 0.088, -0.014), Vector3(0.031, 0.031, 0.038), hc, Kit.GLAZE if he else Kit.CLOTH, 14)
	h.ball(Vector3(0, 0.076, -0.066), Vector3(0.018, 0.008, 0.032), Color(0.88, 0.72, 0.16) if he else Color(0.78, 0.46, 0.20), Kit.GLAZE, 11)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.027, 0.095, -0.026), Vector3.ONE * 0.0055, Color(0.04, 0.03, 0.03), Kit.GLAZE, 8)
	var w := _wing(0.210, 0.095, back.darkened(0.12), Color(0.20, 0.32, 0.66))
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.095, -0.125), "legs": _bird_legs(Vector3(0, -0.020, 0.02), 0.035, 0.070, 0.0065, Color(0.90, 0.45, 0.12), 0.045), "wings": [[Vector3(-0.080, 0.095, -0.070), w[0]], [Vector3(0.080, 0.095, -0.070), w[1]]]}


func _make_swan() -> Dictionary:
	var white := Color(0.97, 0.97, 0.96)
	var k := Kit.new()                                                  # on the water at nought
	k.limb([Vector3(0, 0.24, 0.62), Vector3(0, 0.16, 0.38), Vector3(0, 0.11, 0.06), Vector3(0, 0.13, -0.26), Vector3(0, 0.22, -0.42)], [0.02, 0.16, 0.225, 0.185, 0.075], white, Kit.CLOTH, 20)
	for e: float in [-1.0, 1.0]:                                          # its wings, a little lifted
		k.limb([Vector3(e * 0.10, 0.24, -0.24), Vector3(e * 0.22, 0.30, 0.02), Vector3(e * 0.18, 0.31, 0.34), Vector3(e * 0.09, 0.27, 0.58)], [0.05, 0.095, 0.075, 0.012], white.darkened(0.02), Kit.CLOTH, 14)
		for i in 5:
			k.limb([Vector3(e * (0.24 - i * 0.012), 0.22 + i * 0.035, 0.05), Vector3(e * (0.20 - i * 0.015), 0.25 + i * 0.022, 0.46 + i * 0.02)], [0.022, 0.006], white.darkened(0.06), Kit.CLOTH, 7)
	var h := Kit.new()
	h.limb([Vector3(0, -0.10, 0.06), Vector3(0, 0.10, -0.10), Vector3(0, 0.32, -0.05), Vector3(0, 0.52, 0.02), Vector3(0, 0.66, -0.06), Vector3(0, 0.66, -0.15)], [0.085, 0.052, 0.042, 0.038, 0.040, 0.044], white, Kit.CLOTH, 14)
	h.limb([Vector3(0, 0.660, -0.17), Vector3(0, 0.635, -0.25), Vector3(0, 0.620, -0.30)], [0.032, 0.022, 0.012], Color(0.92, 0.46, 0.14), Kit.GLAZE, 11)
	h.ball(Vector3(0, 0.685, -0.180), Vector3(0.018, 0.020, 0.022), Color(0.06, 0.06, 0.07), Kit.GLAZE, 10)
	for e: float in [-1.0, 1.0]:
		h.limb([Vector3(e * 0.028, 0.662, -0.185), Vector3(e * 0.038, 0.672, -0.150)], 0.010, Color(0.06, 0.06, 0.07), Kit.GLAZE, 7)
		h.ball(Vector3(e * 0.041, 0.678, -0.138), Vector3.ONE * 0.007, Color(0.03, 0.03, 0.03), Kit.GLAZE, 8)
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.20, -0.36)}


func _make_lapwing() -> Dictionary:
	var green := Color(0.13, 0.26, 0.22)
	var k := Kit.new()
	k.limb([Vector3(0, 0.155, 0.150), Vector3(0, 0.160, 0.070), Vector3(0, 0.165, -0.010), Vector3(0, 0.190, -0.075)], [0.010, 0.046, 0.055, 0.028], green, Kit.GLAZE, 15)
	k.ball(Vector3(0, 0.146, 0.005), Vector3(0.046, 0.042, 0.080), Color(0.96, 0.96, 0.94), Kit.CLOTH, 14)
	k.ball(Vector3(0, 0.166, -0.062), Vector3(0.036, 0.034, 0.030), Color(0.07, 0.07, 0.09), Kit.CLOTH, 13)
	k.ball(Vector3(0, 0.140, 0.115), Vector3(0.016, 0.010, 0.030), Color(0.74, 0.40, 0.16), Kit.CLOTH, 9)
	var h := Kit.new()
	h.limb([Vector3(0, -0.015, 0.008), Vector3(0, 0.030, -0.004)], [0.024, 0.021], Color(0.95, 0.95, 0.93), Kit.CLOTH, 11)
	h.ball(Vector3(0, 0.046, -0.010), Vector3(0.024, 0.023, 0.029), Color(0.95, 0.95, 0.93), Kit.CLOTH, 13)
	h.ball(Vector3(0, 0.056, -0.010), Vector3(0.021, 0.016, 0.028), Color(0.07, 0.07, 0.09), Kit.CLOTH, 12)
	h.limb([Vector3(0, 0.062, 0.010), Vector3(0, 0.085, 0.045), Vector3(0, 0.125, 0.065)], [0.006, 0.004, 0.001], Color(0.07, 0.07, 0.09), Kit.CLOTH, 6)
	h.limb([Vector3(0, 0.045, -0.034), Vector3(0, 0.042, -0.062)], [0.005, 0.002], Color(0.08, 0.08, 0.09), Kit.GLAZE, 7)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.021, 0.050, -0.020), Vector3.ONE * 0.0042, Color(0.03, 0.03, 0.03), Kit.GLAZE, 7)
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.195, -0.080), "legs": _bird_legs(Vector3(0, 0.130, 0.02), 0.022, 0.130, 0.0045, Color(0.62, 0.30, 0.20), 0.030)}


func _make_peacock() -> Dictionary:
	var blue := Color(0.05, 0.22, 0.62)
	var k := Kit.new()
	k.limb([Vector3(0, 0.44, 0.22), Vector3(0, 0.44, 0.10), Vector3(0, 0.46, -0.05), Vector3(0, 0.54, -0.16)], [0.03, 0.105, 0.125, 0.060], blue, Kit.GLAZE, 16)
	k.ball(Vector3(0, 0.49, 0.05), Vector3(0.118, 0.100, 0.160), Color(0.62, 0.56, 0.44), Kit.CLOTH, 16)
	var h := Kit.new()
	h.limb([Vector3(0, -0.02, 0.01), Vector3(0, 0.14, -0.03), Vector3(0, 0.27, -0.02)], [0.052, 0.032, 0.026], blue, Kit.GLAZE, 13)
	h.ball(Vector3(0, 0.295, -0.030), Vector3(0.032, 0.032, 0.042), blue, Kit.GLAZE, 13)
	h.limb([Vector3(0, 0.290, -0.068), Vector3(0, 0.278, -0.100)], [0.010, 0.003], Color(0.70, 0.68, 0.62), Kit.GLAZE, 8)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.027, 0.305, -0.040), Vector3(0.006, 0.012, 0.016), Color(0.95, 0.95, 0.93), Kit.CLOTH, 9)
		h.ball(Vector3(e * 0.030, 0.302, -0.042), Vector3.ONE * 0.006, Color(0.04, 0.03, 0.03), Kit.GLAZE, 8)
	for i in 5:                                                         # its little crown
		var a := (i - 2) * 0.28
		h.limb([Vector3(0, 0.320, -0.020), Vector3(sin(a) * 0.055, 0.320 + cos(a) * 0.055, -0.015)], 0.0015, Color(0.2, 0.3, 0.3), Kit.CLOTH, 4)
		h.ball(Vector3(sin(a) * 0.060, 0.320 + cos(a) * 0.060, -0.015), Vector3(0.007, 0.009, 0.004), Color(0.05, 0.45, 0.50), Kit.GLAZE, 7)
	var t := Kit.new()                                                  # the train: a fan, folded back when _tail turns it down
	for i in 27:
		var a := lerpf(-1.42, 1.42, i / 26.0)
		for r: Array in [[1.02, 1.0], [0.74, 0.8]] if i % 2 == 0 else [[0.90, 0.9]]:
			var L: float = r[0]
			var e := Vector3(sin(a) * L, cos(a) * L, 0.02)
			t.tube([Vector3(sin(a) * 0.08, cos(a) * 0.08, 0), e * 0.55 + Vector3(0, 0, 0.015), e], [0.006, 0.014, 0.010], Color(0.20, 0.42, 0.16), Kit.CLOTH, 5)
			t.ball(e, Vector3(0.050, 0.058, 0.005) * float(r[1]), Color(0.62, 0.52, 0.16), Kit.GLAZE, 12)
			t.ball(e + Vector3(0, 0.004, -0.004), Vector3(0.032, 0.036, 0.005) * float(r[1]), Color(0.05, 0.50, 0.52), Kit.GLAZE, 11)
			t.ball(e + Vector3(0, -0.002, -0.008), Vector3(0.017, 0.018, 0.005) * float(r[1]), Color(0.06, 0.08, 0.36), Kit.GLAZE, 10)
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.55, -0.155), "tail": t.mesh(), "rump": Vector3(0, 0.48, 0.17), "legs": _bird_legs(Vector3(0, 0.37, 0.0), 0.055, 0.37, 0.010, Color(0.52, 0.46, 0.40), 0.075)}


func _make_wader() -> Dictionary:
	var stork := kind == "stork"
	var back := Color(0.96, 0.96, 0.94) if stork else Color(0.60, 0.64, 0.69)
	var leg := Color(0.84, 0.20, 0.12) if stork else Color(0.50, 0.44, 0.32)
	var k := Kit.new()
	k.limb([Vector3(0, 0.62, 0.30), Vector3(0, 0.66, 0.14), Vector3(0, 0.70, -0.02), Vector3(0, 0.76, -0.15)], [0.02, 0.095, 0.115, 0.050], back, Kit.CLOTH, 16)
	k.ball(Vector3(0, 0.66, 0.24), Vector3(0.075, 0.042, 0.145), Color(0.07, 0.07, 0.08) if stork else Color(0.24, 0.27, 0.33), Kit.CLOTH, 13)
	var h := Kit.new()
	h.limb([Vector3(0, -0.02, 0.01), Vector3(0, 0.09, -0.055), Vector3(0, 0.20, -0.030 if stork else 0.010), Vector3(0, 0.31, -0.045)], [0.045, 0.030, 0.024, 0.024], back.lightened(0.1), Kit.CLOTH, 12)
	h.ball(Vector3(0, 0.335, -0.062), Vector3(0.030, 0.030, 0.048), back.lightened(0.15), Kit.CLOTH, 13)
	h.limb([Vector3(0, 0.330, -0.100), Vector3(0, 0.318, -0.290)], [0.014, 0.002], Color(0.86, 0.22, 0.12) if stork else Color(0.80, 0.62, 0.26), Kit.GLAZE, 9)
	if not stork:
		for e: float in [-1.0, 1.0]:
			h.limb([Vector3(e * 0.022, 0.352, -0.070), Vector3(e * 0.012, 0.348, 0.0), Vector3(e * 0.006, 0.300, 0.090)], [0.007, 0.007, 0.002], Color(0.08, 0.08, 0.11), Kit.CLOTH, 6)
	for e: float in [-1.0, 1.0]:
		h.ball(Vector3(e * 0.026, 0.342, -0.078), Vector3.ONE * 0.0055, Color(0.05, 0.04, 0.03) if stork else Color(0.95, 0.80, 0.20), Kit.GLAZE, 8)
	return {"body": k.mesh(), "head": h.mesh(), "neck": Vector3(0, 0.755, -0.150), "legs": _bird_legs(Vector3(0, 0.60, 0.02), 0.045, 0.60, 0.011, leg, 0.085)}


# ------------------------------------------------------------------ what it does
func bird() -> bool:
	return kind in ["pigeon", "mallard", "heron", "stork", "peacock"]


func come(p: Vector3) -> void:
	doing = "come"
	to = p


func eat(secs := 2.6) -> void:
	doing = "eat"
	_wait = secs


func follow(who: Node3D) -> void:
	doing = "follow"
	whom = who


func flee(from: Vector3) -> void:
	if doing == "flee" or doing == "fly":
		return
	var d := global_position - from
	d.y = 0.0
	d = d.normalized() if d.length() > 0.1 else Vector3.FORWARD
	doing = "fly" if kind in ["pigeon", "heron", "stork"] else "flee"
	to = _inside(global_position + d.rotated(Vector3.UP, randf_range(-0.6, 0.6)) * (26.0 if doing == "fly" and kind != "pigeon" else 9.0))
	_wait = 6.0


func _inside(p: Vector3) -> Vector3:
	if box != Vector2.ZERO:
		return Vector3(clampf(p.x, home.x - box.x, home.x + box.x), p.y, clampf(p.z, home.z - box.y, home.z + box.y))
	var d := Vector2(p.x - home.x, p.z - home.z)
	var most := roam * (1.0 if doing != "fly" else 3.0)
	if d.length() > most:
		d = d.normalized() * most
	return Vector3(home.x + d.x, p.y, home.z + d.y)


func _go(target: Vector3, speed: float, dt: float) -> bool:
	var d := target - global_position
	d.y = 0.0
	if d.length() < 0.12:
		return true
	pace = speed
	var way := atan2(-d.x, -d.z)
	rotation.y = lerp_angle(rotation.y, way, minf(1.0, dt * 5.0))
	var step := minf(d.length(), speed * dt) * maxf(0.15, cos(angle_difference(rotation.y, way)))
	global_position += d.normalized() * step
	return false


func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or town == null:
		return
	var far := cam.global_position.distance_to(global_position)
	if far > 90.0 and doing != "follow":
		return
	_late += dt
	if _late < (0.0 if far < 25.0 else 0.05):
		return
	dt = _late
	_late = 0.0
	_t += dt
	_wait -= dt
	pace = 0.0
	var walk: float = _spec.get("walk", {"rabbit": 1.1, "hare": 1.6, "swan": 0.4, "lapwing": 0.45, "squirrel": 1.6, "hedgehog": 0.25, "pigeon": 0.35, "mallard": 0.35, "peacock": 0.5, "heron": 0.3, "stork": 0.5}.get(kind, 0.6))
	var down := 0.0
	match doing:
		"stand", "graze":
			down = 1.0 if doing == "graze" else 0.0
			if calm:
				_wait = 1.0
			if _wait <= 0.0:
				if randf() < 0.55:
					doing = "walk"
					to = _inside(global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * roam)
					_wait = 9.0
				else:
					doing = "graze" if doing == "stand" and not kind in ["cat", "dog", "squirrel"] else "stand"
					_wait = randf_range(2.0, 6.0)
		"walk":
			if _go(to, walk, dt) or _wait <= 0.0:
				doing = "graze" if randf() < 0.6 and not kind in ["cat", "dog"] else "stand"
				_wait = randf_range(2.0, 7.0)
		"come":
			if _go(to, walk * 1.8, dt) or global_position.distance_to(to) < 0.5:
				doing = "stand"
				_wait = 3.0
		"eat":
			down = 0.55 if not bird() else 1.0
			if _wait <= 0.0:
				doing = "stand"
				_wait = 1.5
		"follow":
			if is_instance_valid(whom):
				var d := whom.global_position - global_position
				d.y = 0.0
				if d.length() > 40.0:                                  # (left far behind: there it is again)
					global_position = whom.global_position + whom.global_basis.z * 2.0
				elif d.length() > 1.7:
					_go(whom.global_position, clampf(d.length() * 1.5, 1.2, 8.0), dt)
				else:
					rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 3.0))
		"flee":
			if _go(to, 3.6 if kind != "hedgehog" else 0.4, dt) or _wait <= 0.0:
				doing = "stand"
				_wait = 2.5
		"fly":
			_air = move_toward(_air, 1.0, dt * 1.4)
			if _go(to, 6.0, dt) or _wait <= 0.0:
				doing = "land"
		"land":
			_air = move_toward(_air, 0.0, dt * 1.1)
			if _air <= 0.0:
				doing = "stand"
				_wait = 1.0
	var y: float = maxf(town.floor_at(global_position.x, global_position.z), water) if ground == INF else ground
	if water > -1000.0 and water >= y - 0.02:
		y += 0.012 * sin(_t * 1.6 + n)
	var tall := 5.0 if kind == "pigeon" else 9.0
	global_position.y = y + tall * smoothstep(0.0, 1.0, _air)
	_move(dt, down)


func _move(dt: float, down: float) -> void:
	_down = lerpf(_down, down, minf(1.0, dt * 3.5))
	_gait += pace * dt * TAU / maxf(0.25, float(_spec.get("tall", 0.25)) * 1.25)
	var swing := minf(0.55, pace * 0.55) if pace > 0.0 else 0.0
	if _hop:
		var h := absf(sin(_gait * 0.7)) if pace > 0.05 else 0.0
		_body.position.y = h * (0.10 if kind == "rabbit" else 0.05)
		_body.rotation.x = 0.35 * cos(_gait * 0.7) * float(pace > 0.05)
	elif not _spec.is_empty():
		_body.position.y = 0.012 * sin(_gait * 2.0) * minf(1.0, pace)
	for i in _legs.size():
		var ph: float = [0.0, PI, PI, 0.0][i] if _legs.size() == 4 else i * PI
		_legs[i].rotation.x = swing * sin(_gait + ph) if _air < 0.1 else 0.9
	var low: float = {"bison": -0.95, "goat": -1.45, "sheep": -1.40, "pony": -1.50, "donkey": -1.45, "deer": -1.50, "dog": -0.7, "cat": -0.6, "pigeon": -1.7, "mallard": -0.9, "peacock": -1.9, "heron": -0.9, "stork": -1.9, "rabbit": -0.35, "squirrel": 0.0, "hedgehog": -0.15, "hare": -0.35, "swan": -0.5, "lapwing": -1.6, "roe": -1.5, "beaver": -0.4}.get(kind, -1.0)
	var chew := 0.05 * sin(_t * 9.0) * _down
	var bob := (0.10 * sin(_gait * 2.0) if kind == "pigeon" and pace > 0.0 else 0.0) + (0.5 * maxf(0.0, sin(_t * 3.2 + n)) * _down if kind in ["pigeon", "stork", "peacock"] else 0.0)
	_head.rotation = Vector3(low * _down + chew + bob, 0.45 * sin(_t * 0.45 + n) * (1.0 - _down), 0.0)
	match kind:
		"dog":
			_tail.rotation.y = 0.7 * sin(_t * (13.0 if doing in ["follow", "eat", "come"] else 3.0))
		"peacock":                                                      # opens its train now and then
			var open := smoothstep(0.2, 0.6, sin(_t * 0.16 + n)) * float(pace < 0.1)
			_tail.rotation.x = lerpf(1.72, 0.28, open)
			_tail.scale = Vector3(lerpf(0.16, 1.0, open), 1.0, 1.0)
		_:
			_tail.rotation.y = 0.35 * sin(_t * 1.7 + n)
	for i in _wings.size():
		var s := -1.0 if i == 0 else 1.0
		if _air > 0.02:
			_wings[i].rotation = Vector3(0.0, s * 1.35, s * (0.9 * sin(_t * 22.0)))
		else:
			_wings[i].rotation = _wings[i].rotation.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
