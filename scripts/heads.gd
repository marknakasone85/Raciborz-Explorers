extends RefCounted
## Real heads for people (27 December 2026): MakeHuman's free human (CC0), as the big game about this town has them, made friendlier, and with children among them, by tools/our_heads.gd (art/heads): one mesh and one
## material each. Whose head somebody gets: cast(). Nobody is modelled on a real person. `--old-heads`: face.gd's and hair.gd's painted ones, as it was up to 0.9.6 (a ghost still has one: Folk.painted).
const DIR := "res://art/heads/"
const MEN := ["m1", "m2", "m3", "m4", "m5"]
const OLD_MEN := ["o1", "o2", "o3", "o4"]
const WOMEN := ["w1", "w2", "w3", "w4", "w5", "w6"]
const OLD_WOMEN := ["g1", "g2", "g3", "g4"]
const BOYS := ["b1", "b2", "b3"]
const GIRLS := ["d1", "d2", "d3"]
const NOT := ["utopek", "strzyga", "skrzat", "witch", "pope"]                     # not people (and John Paul II, a picture on the wall: nobody else's face)
const BARE := ["nun", "woman", "guard", "bowman", "hwoman", "babajaga"]           # a cloth or mail over all of the hair
const OWN := {"nun": "w2", "kacper": "m4", "melchior": "o3", "baltazar": "a1"}
const HAIRS := [Color(0.20, 0.13, 0.08), Color(0.36, 0.24, 0.12), Color(0.11, 0.085, 0.07), Color(0.56, 0.42, 0.24), Color(0.44, 0.22, 0.10), Color(0.30, 0.20, 0.13), Color(0.66, 0.52, 0.32)]
const GREYS := [Color(0.86, 0.85, 0.82), Color(0.74, 0.73, 0.70), Color(0.62, 0.60, 0.57), Color(0.90, 0.89, 0.86), Color(0.55, 0.52, 0.48)]

static var _mats := {}
static var _meshes := {}


static func on(k: String) -> bool:
	return not k in NOT and not Settings.has_arg("old-heads") and ResourceLoader.exists(DIR + "m1.res")


static func pick(_k: String, v: int, she: bool, _skin: Color) -> String:
	if OWN.has(_k):
		return OWN[_k]
	return WOMEN[v % WOMEN.size()] if she else MEN[v % MEN.size()]


## Whose head, whose hair and what colour for number n; age: "old" or ""
static func cast(q: Dictionary, k: String, n: int, age: String) -> Dictionary:
	if not k in ["today", "today_w"]:
		return q
	var o := q.duplicate()
	var she := k == "today_w"
	var h := absi(hash(n * 7919 + (31 if she else 0)))
	if age == "old":
		o["who"] = (OLD_WOMEN if she else OLD_MEN)[h % 4]
		o["hair"] = GREYS[(h / 7) % GREYS.size()]
		if not she:
			o["bald_top"] = [9.0, 0.205, 9.0, 9.0, 9.0][(h / 40) % 5]
			o["tash"] = (h / 250) % 3 == 0
			o["beard"] = [0.0, 0.0, 0.25, 1.0][(h / 1000) % 4] if not o["tash"] else 0.0
	else:
		o["who"] = (WOMEN if she else MEN)[h % (6 if she else 5)]
		o["hair"] = HAIRS[(h / 7) % HAIRS.size()]
		if not she:
			o["beard"] = [0.0, 0.0, 0.35, 0.0, 1.0, 0.2][(h / 60) % 6]
	return o


## Somebody else's head on this figure (yours: costume.gd)
## How the women and girls among them wear their hair (locks.gd)
static func style(n: int, old: bool) -> String:
	var h := absi(hash(n * 331 + 5))
	return ["bun", "", "bun", ""][h % 4] if old else ["long", "ponytail", "long", "bun", "ponytail", "long", ""][h % 7]


static func become(f: Node3D, who: String, hair: Color, _kid := false) -> void:
	if f._real == null:
		return
	if f.has_meta("hair_how"):
		load("res://scripts/locks.gd").give(f, f.get_meta("hair_how"), hair)
	f._real.mesh = mesh(who)
	f._real.material_override = paint(who)
	f._real.set_instance_shader_parameter("hair", hair)
	f._real.set_instance_shader_parameter("beard", 0.0)


## A child's, always the same one for the same number
static func child(f: Node3D) -> void:
	var she: bool = f.kind == "today_w"
	var i := absi(f._n)
	var known: Array = {"today1": ["b1", 1], "today12": ["b2", 3], "today6": ["b3", 2], "today7": ["b1", 6], "today_w3": ["d1", 1], "today_w2": ["d2", 4], "today_w6": ["d3", 1], "today_w7": ["d1", 0]}.get("%s%d" % [f.kind, i], [])
	if known.is_empty():
		var h := absi(hash(i * 5171))
		known = [(GIRLS if she else BOYS)[h % 3], (h / 5) % HAIRS.size()]
	if she:
		f.set_meta("hair_how", ["pigtails", "ponytail", "pigtails", "long"][i % 4] if i != 3 else "pigtails")
	become(f, known[0], HAIRS[known[1]], true)
	bare(f)


## Without the woolly hat every third man has on (someone who gets dressed otherwise: a child, you)
static func bare(f: Node3D) -> void:
	if f._real:
		f._parts[1].visible = false
		hat(f, 9.0)


## A hat, a cap: the hair is only what's below y (in the head's own metres); 9: bareheaded
static func hat(f: Node3D, y: float) -> void:
	if f._real:
		var h: Vector4 = f._real.get_instance_shader_parameter("how")
		h.y = y
		f._real.set_instance_shader_parameter("how", h)


static func mesh(who: String) -> Mesh:
	if not _meshes.has(who):
		_meshes[who] = load(DIR + who + ".res")
	return _meshes[who]


static func paint(who: String) -> ShaderMaterial:
	var p: Array = mesh(who).get_meta("pics")
	var key := "%s %s" % p
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/head.gdshader")
		m.set_shader_parameter("pic", load(DIR + p[0] + "_pic.res"))
		m.set_shader_parameter("hair_pic", load(DIR + p[1] + "_pic.res"))
		m.set_shader_parameter("noise_tex", preload("res://scripts/battle/look.gd").noise_texture())
		var s: Color = (mesh(who).get_meta("skin") as Color).srgb_to_linear()
		var h: Color = (mesh(who).get_meta("hair") as Color).srgb_to_linear()
		m.set_shader_parameter("skin_was", Vector3(s.r, s.g, s.b))
		m.set_shader_parameter("hair_was", Vector3(h.r, h.g, h.b))
		if p[1] == "maya":
			m.set_shader_parameter("grain", 0.16)
		_mats[key] = m
	return _mats[key]


## q: {who, skin, hair, bald, hat (hair only below this), beard, mask}
static func put(on_: Node3D, q: Dictionary, n: int) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(q["who"])
	mi.material_override = paint(q["who"])
	mi.visibility_range_end = 340.0
	mi.layers = 4
	var skin: Color = q["skin"]
	skin.a = 1.0
	var hair: Color = q["hair"]
	hair.a = 0.0 if q["bald"] else 1.0
	mi.set_instance_shader_parameter("skin", skin)
	mi.set_instance_shader_parameter("hair", hair)
	mi.set_instance_shader_parameter("how", Vector4(float(n % 97) * 0.618, q["hat"], 0.0, q.get("bald_top", 9.0)))
	mi.set_instance_shader_parameter("beard", q["beard"] if not q["tash"] else -1.0 - float(q["beard"]))
	on_.add_child(mi)
	return mi
