extends Node3D
## Things for the flat (/root/Town/Decor; asked): where each stands, how it looks, and the page on which you choose (from the chest by your door). life.told["decor"] = {id: which of Data.SPOTS, or "" for: put away}

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Data := preload("res://scripts/data/decor.gd")
var town: Node3D
var chosen := ""
var _shown := {}
var _t := 0.0


func _all() -> Dictionary:
	if not town.life.told.get("decor") is Dictionary:
		town.life.told["decor"] = {}
	return town.life.told["decor"]


func owned(id: String) -> bool:
	return Data.LIST.has(id) and _all().has(id)


func where(id: String) -> String:
	var s := str(_all().get(id, ""))
	return s if Data.SPOTS.has(s) and Data.SPOTS[s][0] == Data.LIST[id]["kind"] else ""


func at_(spot: String) -> String:                                       # what stands there
	for id: String in _all():
		if Data.LIST.has(id) and where(id) == spot:
			return id
	return ""


## Yours: onto the first free place that suits it
func get_it(id: String) -> void:
	_all()[id] = ""
	for s: String in Data.SPOTS:
		if Data.SPOTS[s][0] == Data.LIST[id]["kind"] and at_(s) == "":
			_all()[id] = s
			break
	town.life.save()
	fill()


func buy(id: String) -> bool:
	if owned(id) or town.life.money < int(Data.LIST[id].get("price", 9999)):
		return false
	town.life.money -= int(Data.LIST[id]["price"])
	Sfx.near("coin")
	get_it(id)
	return true


func put(id: String, spot: String) -> bool:
	if not owned(id) or spot != "" and Data.SPOTS[spot][0] != Data.LIST[id]["kind"]:
		return false
	var other := at_(spot) if spot != "" else ""
	if other != "" and other != id:                                      # (they change places)
		_all()[other] = where(id)
	_all()[id] = spot
	town.life.save()
	fill()
	return true


## The place of a spot in the flat
func place(spot: String) -> Transform3D:
	var q: Array = Data.SPOTS[spot]
	var f: Node3D = town.flat
	var s: float = f.s if q[4] == 1 else 1.0
	if q[0] == "wall":
		var side: float = float(q[1]) * f.s
		return Transform3D(Basis(Vector3.UP, -side * PI * 0.5), f.at(side * (f.half - 0.02), q[2], q[3]))
	return Transform3D(Basis(Vector3.UP, deg_to_rad(float(q[5])) * s), f.at(float(q[1]) * s, q[2], minf(float(q[3]), f.deep - 0.32) if q[0] == "small" else float(q[3])))


func fill() -> void:
	if town.flat == null:
		return
	for id: String in Data.LIST:
		var s := where(id) if owned(id) else ""
		if _shown.has(id) and _shown[id][1] != s:
			(_shown[id][0] as Node).queue_free()
			_shown.erase(id)
		if s != "" and not _shown.has(id):
			var n := model(id)
			town.flat.add_child(n)
			n.transform = place(s)
			_shown[id] = [n, s]
			if Data.LIST[id]["kind"] == "floor":
				var b := StaticBody3D.new()
				var c := CollisionShape3D.new()
				var y := CylinderShape3D.new()
				y.radius = 0.36
				y.height = 1.0
				c.shape = y
				c.position.y = 0.5
				b.add_child(c)
				n.add_child(b)


func _process(dt: float) -> void:
	_t += dt
	if _shown.is_empty() or town.flat == null or town.walker.global_position.distance_to(town.flat.global_position) > 26.0:
		return
	if _shown.has("clock"):
		_shown["clock"][0].get_node("swing").rotation.z = 0.10 * sin(_t * PI)
	if _shown.has("train"):
		_shown["train"][0].get_node("train").rotation.y = -_t * 0.7
	if _shown.has("gramophone"):
		_shown["gramophone"][0].get_node("disc").rotation.y = -_t * 3.0
	if _shown.has("aquarium"):
		for i in 3:
			var f: Node3D = _shown["aquarium"][0].get_node("fish%d" % i)
			var a := _t * (0.35 + 0.08 * i) + i * 2.1
			f.position = Vector3(cos(a) * 0.24, 0.86 + 0.06 * i + 0.02 * sin(_t * 1.3 + i), sin(a) * 0.09)
			f.rotation.y = -a - PI * 0.5 + PI
	if _shown.has("lamp"):
		(_shown["lamp"][0].get_node("light") as OmniLight3D).visible = town.life._dark > 0.35
	if _shown.has("cuckoo"):
		var m: float = fposmod(town.life.minute, 60.0)
		_shown["cuckoo"][0].get_node("bird").position.z = 0.17 if m > 4.0 and m < 10.0 and fmod(_t, 1.0) < 0.6 else 0.05          # (late, as always)


# ------------------------------------------------------------------ the page: a plan of the flat
func page(hud: CanvasLayer) -> void:
	var v: VBoxContainer = hud._sheet(Words.two("Move things in your flat", "Urządź swoje mieszkanie"), 1220)
	v.add_child(UI.text(Words.two("Click a thing, then a golden place on the plan.", "Kliknij rzecz, a potem złote miejsce na planie."), 23))
	var h := UI.row(22)
	v.add_child(h)
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	for id: String in Data.LIST:
		if not owned(id):
			continue
		if chosen == "":
			chosen = id
		g.add_child(tile(id, Words.two("put away", "schowane") if where(id) == "" else "", id == chosen, func() -> void:
			chosen = id
			_again(hud)))
	h.add_child(g)
	var p := Plan.new()
	p.decor = self
	p.hud = hud
	p.name = "Plan"
	p.custom_minimum_size = Vector2(440, 480)
	h.add_child(p)
	if chosen != "" and owned(chosen) and where(chosen) != "":
		var b := UI.button(Words.two("Put it away", "Schowaj"), func() -> void:
			put(chosen, "")
			_again(hud), UI.SKY, 22, 52)
		b.name = "Away"
		v.add_child(b)


func _again(hud: CanvasLayer) -> void:
	hud._clear()
	hud.page = "decor"
	page(hud)


func tile(id: String, under: String, lit: bool, f: Callable, off := false) -> Button:
	var b := UI.button("", f, UI.GOLD if lit else UI.SOFT, 16, 142 if under == "" else 160)
	b.name = "Thing_" + id
	b.custom_minimum_size.x = 134
	b.disabled = off
	var c := UI.column(0)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 5)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	var p := UI.picture(town.hud_pics().thing(id), 92)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(p)
	for t: Array in [[Words.pick(Data.LIST[id]["name"]), 14, UI.INK], [under, 15, UI.GREEN]]:
		if t[0] != "":
			var w := UI.text(t[0], t[1], t[2], 122)
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(w)
	return b


class Plan extends Control:
	var decor: Node3D
	var hud: CanvasLayer

	func spot(v: float, u: float) -> Vector2:                              # (as you'd see it from above, the door at the bottom)
		var f: Node3D = decor.town.flat
		var k := minf((size.x - 20.0) / (f.half * 2.0), (size.y - 20.0) / f.deep)
		return Vector2(size.x * 0.5 + v * k, size.y - 10.0 - u * k)

	func centre(id: String) -> Vector2:
		var o: Vector3 = decor.place(id).origin
		if decor.Data.SPOTS[id][0] == "wall":
			o.x = signf(o.x) * (absf(o.x) - 0.25)
		return spot(o.x, -o.z)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for id: String in decor.Data.SPOTS:
				if centre(id).distance_to(e.position) < 24.0:
					accept_event()
					if decor.chosen != "" and decor.put(decor.chosen, id):
						Sfx.near("thunk", -8.0)
						decor._again(hud)
					elif decor.at_(id) != "":
						decor.chosen = decor.at_(id)
						decor._again(hud)
					return

	func _draw() -> void:
		var f: Node3D = decor.town.flat
		var a := spot(-f.half, f.deep)
		var b := spot(f.half, 0.0)
		draw_style_box(UI.style(Color("e3c79c"), 6, 0.0, Color("7a5634"), 7), Rect2(a, b - a))
		var box := func(v: float, u: float, w: float, l: float, c: Color) -> void:
			var p := spot(v - w * 0.5, u + l * 0.5)
			draw_style_box(UI.style(c, 5, 0.0, c.darkened(0.3), 2), Rect2(p, spot(v + w * 0.5, u - l * 0.5) - p))
		box.call(f.s * (f.half - 0.24), 5.9, 0.48, 6.4, Color("b9d0b4"))
		box.call(-f.s * (f.half - 0.24), 6.6, 0.48, 6.4, Color("b9d0b4"))
		box.call(0.0, f.deep - 0.34, 5.6, 0.6, Color("f0ede4"))
		box.call(0.0, f.TABLE, 1.9, 1.05, Color("c99a62"))
		box.call(-f.s * (f.half - 0.62), f.BED, 1.05, 2.0, Color("7f9cc4"))
		box.call(f.s * (f.half - 0.30), 2.25, 0.5, 1.0, Color("a9794a"))
		box.call(f.s * (f.half - 0.33), 0.98, 0.56, 1.1, Color("a9794a"))
		var d: float = f.s * absf(float(decor.town.rooms.flat["dv"]))
		draw_rect(Rect2(spot(d - 0.7, 0.12), spot(d + 0.7, -0.06) - spot(d - 0.7, 0.12)), Color("fff3d0"))
		var kind: String = decor.Data.LIST[decor.chosen]["kind"] if decor.chosen != "" else ""
		for id: String in decor.Data.SPOTS:
			var p := centre(id)
			var what: String = decor.at_(id)
			var fits: bool = decor.Data.SPOTS[id][0] == kind
			if what != "":
				draw_circle(p, 25, Color(1, 1, 1, 0.85))
				var t: Texture2D = decor.town.hud_pics().thing(what)
				if t:
					draw_texture_rect(t, Rect2(p - Vector2(24, 24), Vector2(48, 48)), false)
				if fits:
					draw_arc(p, 26, 0, TAU, 30, UI.RED if what == decor.chosen else UI.GOLD, 5.0, true)
			elif fits:
				draw_circle(p, 19, UI.GOLD)
				draw_arc(p, 19, 0, TAU, 26, UI.INK, 2.5, true)
			else:
				draw_circle(p, 6, Color(0, 0, 0, 0.16))


# ------------------------------------------------------------------ the things themselves; each stands on 0,0,0 and looks towards +z
static func model(id: String) -> Node3D:
	var n := Node3D.new()
	var k := Kit.new()
	var white := Color(0.94, 0.94, 0.92)
	var blue := Color(0.12, 0.22, 0.52)
	var wood := Color(0.44, 0.27, 0.15)
	match id:
		"vase":
			k.turn(Vector3.ZERO, [[0.050, 0.0], [0.078, 0.05], [0.086, 0.11], [0.066, 0.19], [0.040, 0.235], [0.052, 0.27], [0.046, 0.268], [0.034, 0.235], [0.0001, 0.20]], white, Kit.GLAZE, 28)
			_dots(k, [[0.0795, 0.05], [0.0865, 0.085], [0.0865, 0.12], [0.0785, 0.155], [0.0630, 0.197]], blue)
			for i in 9:
				var a := i * 2.4
				var e := Vector3(cos(a) * (0.05 + 0.012 * (i % 4)), 0.40 + 0.022 * float(i % 5), sin(a) * (0.05 + 0.012 * (i % 4)))
				k.tube([Vector3(0, 0.24, 0), e], 0.003, Color(0.32, 0.50, 0.24), Kit.SOFT, 5)
				for j in 6:
					k.ball(e + Vector3(cos(j * 1.05) * 0.020, 0.003, sin(j * 1.05) * 0.020), Vector3(0.015, 0.008, 0.015), [Color(0.90, 0.30, 0.36), Color(0.96, 0.80, 0.34), Color(0.95, 0.93, 0.90)][i % 3], Kit.SOFT, 8)
				k.ball(e + Vector3.UP * 0.006, Vector3.ONE * 0.010, Color(0.92, 0.70, 0.18), Kit.SOFT, 8)
		"teapot":
			k.turn(Vector3.ZERO, [[0.052, 0.0], [0.090, 0.03], [0.102, 0.075], [0.086, 0.125], [0.046, 0.150], [0.044, 0.156], [0.030, 0.172], [0.0001, 0.180]], white, Kit.GLAZE, 28)
			k.ball(Vector3(0, 0.190, 0), Vector3.ONE * 0.015, blue, Kit.GLAZE, 12)
			k.tube([Vector3(0.090, 0.055, 0), Vector3(0.135, 0.085, 0), Vector3(0.150, 0.135, 0)], [0.022, 0.014, 0.010], white, Kit.GLAZE, 12)
			k.tube([Vector3(-0.082, 0.125, 0), Vector3(-0.140, 0.128, 0), Vector3(-0.148, 0.075, 0), Vector3(-0.098, 0.045, 0)], 0.010, blue, Kit.GLAZE, 10)
			_dots(k, [[0.0935, 0.035], [0.1025, 0.070], [0.0985, 0.103]], blue)
		"cockerel":
			var red := Color(0.84, 0.16, 0.14)
			k.turn(Vector3.ZERO, [[0.050, 0.0], [0.054, 0.018], [0.020, 0.030], [0.018, 0.050], [0.0001, 0.055]], Color(0.26, 0.46, 0.28), Kit.GLAZE, 18)
			k.ball(Vector3(0, 0.105, 0), Vector3(0.078, 0.058, 0.050), Color(0.95, 0.84, 0.52), Kit.GLAZE, 20)
			k.tube([Vector3(0.050, 0.120, 0), Vector3(0.078, 0.165, 0), Vector3(0.080, 0.205, 0)], [0.036, 0.027, 0.022], Color(0.92, 0.70, 0.30), Kit.GLAZE, 14)
			k.ball(Vector3(0.086, 0.216, 0), Vector3(0.026, 0.024, 0.022), Color(0.95, 0.76, 0.36), Kit.GLAZE, 14)
			for i in 3:
				k.ball(Vector3(0.068 + i * 0.017, 0.244 - 0.004 * absf(i - 1), 0), Vector3(0.011, 0.014, 0.006), red, Kit.GLAZE, 10)
			k.ball(Vector3(0.100, 0.192, 0), Vector3(0.008, 0.015, 0.007), red, Kit.GLAZE, 9)
			k.tube([Vector3(0.108, 0.216, 0), Vector3(0.130, 0.211, 0)], [0.008, 0.002], Color(0.92, 0.60, 0.12), Kit.GLAZE, 8)
			for e: float in [-1.0, 1.0]:
				k.ball(Vector3(0.096, 0.222, 0.019 * e), Vector3.ONE * 0.004, Color(0.05, 0.05, 0.05), Kit.GLAZE, 6)
				k.ball(Vector3(-0.010, 0.112, 0.046 * e), Vector3(0.046, 0.030, 0.012), Color(0.30, 0.46, 0.70), Kit.GLAZE, 12)
			for i in 5:
				k.tube([Vector3(-0.060, 0.12, 0.010 * (i - 2)), Vector3(-0.105 - 0.006 * i, 0.195 + 0.012 * i, 0.012 * (i - 2)), Vector3(-0.160, 0.150 + 0.022 * i, 0.014 * (i - 2))], [0.010, 0.012, 0.004], [red, Color(0.20, 0.40, 0.66), Color(0.24, 0.50, 0.30)][i % 3], Kit.GLAZE, 8)
		"plates":
			for i in 3:
				k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3((i - 1) * 0.36, -0.03 if i != 1 else 0.05, 0.004))
				k.turn(Vector3.ZERO, [[0.075, 0.0], [0.155, 0.018], [0.152, 0.023], [0.095, 0.012], [0.0001, 0.010]], white, Kit.GLAZE, 34)
				for r: Array in [[0.140, 26, 0.0205], [0.118, 20, 0.0165], [0.060, 10, 0.0125]]:
					for j in int(r[1]):
						var a := TAU * j / float(r[1])
						k.ball(Vector3(cos(a) * r[0], r[2], sin(a) * r[0]), Vector3(0.0072, 0.002, 0.0072), blue if (j + i) % 5 != 0 else Color(0.76, 0.24, 0.16), Kit.GLAZE, 8)
				k.ball(Vector3(0, 0.0105, 0), Vector3(0.022, 0.003, 0.022), [Color(0.76, 0.24, 0.16), blue, Color(0.24, 0.46, 0.28)][i], Kit.GLAZE, 14)
			k.at_ = Transform3D()
		"monstera":
			k.turn(Vector3.ZERO, [[0.13, 0.0], [0.17, 0.26], [0.18, 0.26], [0.18, 0.31], [0.16, 0.31], [0.15, 0.28], [0.0001, 0.275]], Color(0.68, 0.36, 0.22), Kit.BAKED, 26)
			for i in 11:
				var a := i * 2.4
				var h := 0.62 + 0.09 * float(i % 6)
				var r := 0.22 + 0.030 * float(i % 4)
				var e := Vector3(cos(a) * r, h, sin(a) * r)
				k.tube([Vector3(cos(a) * 0.03, 0.27, sin(a) * 0.03), Vector3(cos(a) * r * 0.5, h * 0.75, sin(a) * r * 0.5), e], 0.008, Color(0.26, 0.42, 0.18), Kit.SOFT, 7)
				k.at_ = Transform3D(Basis.from_euler(Vector3(0.55, -a + PI * 0.5, 0)), e)
				for j in 9:                                               # a leaf with cuts in it: fingers round a middle
					var g := -1.9 + 3.8 * j / 8.0
					k.ball(Vector3(sin(g) * 0.075, 0, cos(g) * 0.085 + 0.05), Vector3(0.030, 0.004, 0.062), Color(0.18, 0.40, 0.16).lightened(0.04 * float(i % 3)), Kit.SOFT, 9)
				k.ball(Vector3(0, 0, 0.05), Vector3(0.075, 0.005, 0.085), Color(0.20, 0.43, 0.17), Kit.SOFT, 12)
				k.at_ = Transform3D()
		"armchair":
			var c := Color(0.78, 0.52, 0.16)
			for e: float in [-1.0, 1.0]:
				k.tube([Vector3(e * 0.33, 0, 0.30), Vector3(e * 0.31, 0.56, 0.26), Vector3(e * 0.31, 0.60, 0.0), Vector3(e * 0.31, 0.56, -0.26)], 0.020, wood.lightened(0.18), Kit.WOOD, 10)
				k.tube([Vector3(e * 0.33, 0, -0.36), Vector3(e * 0.31, 0.56, -0.26)], 0.020, wood.lightened(0.18), Kit.WOOD, 10)
			k.box(Vector3(0, 0.24, 0.0), Vector3(0.60, 0.04, 0.58), wood, Kit.WOOD, 0.01)
			k.cushion(Vector3(0, 0.36, 0.02), Vector3(0.58, 0.17, 0.58), c, Kit.CLOTH)
			k.at_ = Transform3D(Basis(Vector3.RIGHT, -0.28), Vector3(0, 0.40, -0.24))
			k.box(Vector3(0, 0, -0.02), Vector3(0.58, 0.58, 0.13), c, Kit.CLOTH, 0.05)
			for i in 6:
				k.ball(Vector3(-0.17 + 0.17 * (i % 3), 0.22 + 0.18 * (i / 3), 0.047), Vector3.ONE * 0.012, c.darkened(0.35), Kit.CLOTH, 8)
			k.at_ = Transform3D()
		"lamp":
			k.turn(Vector3.ZERO, [[0.15, 0.0], [0.15, 0.015], [0.02, 0.035], [0.0001, 0.036]], Color(0.12, 0.12, 0.13), Kit.METAL, 26)
			k.tube([Vector3(0, 0.02, 0), Vector3(0, 1.42, 0)], 0.012, Color(0.72, 0.58, 0.30), Kit.METAL, 10)
			k.turn(Vector3(0, 1.24, 0), [[0.205, 0.0], [0.135, 0.27], [0.130, 0.27], [0.198, 0.002]], Color(0.95, 0.84, 0.60), Kit.CLOTH, 30)
			k.ball(Vector3(0, 1.38, 0), Vector3.ONE * 0.045, Color(1.0, 0.90, 0.66), Kit.GLOW, 14)
			var l := OmniLight3D.new()
			l.name = "light"
			l.light_color = Color(1.0, 0.80, 0.52)
			l.light_energy = 0.9
			l.omni_range = 4.0
			l.position = Vector3(0, 1.30, 0)
			n.add_child(l)
		"clock":
			k.box(Vector3(0, 0, 0), Vector3(0.46, 0.34, 0.28), wood, Kit.WOOD, 0.012)
			k.box(Vector3(0, 0.34, 0), Vector3(0.34, 0.98, 0.22), wood, Kit.WOOD, 0.010)
			k.box(Vector3(0, 0.42, 0.108), Vector3(0.22, 0.82, 0.008), Color(0.16, 0.10, 0.07), Kit.PAINT, 0.003)
			k.box(Vector3(0, 1.32, 0), Vector3(0.46, 0.46, 0.28), wood, Kit.WOOD, 0.012)
			for e: float in [-1.0, 1.0]:
				k.tube([Vector3(e * 0.20, 1.78, 0.10), Vector3(e * 0.12, 1.88, 0.10), Vector3(e * 0.035, 1.86, 0.10)], [0.030, 0.026, 0.018], wood.darkened(0.15), Kit.WOOD, 10)
			k.ball(Vector3(0, 1.90, 0.10), Vector3(0.028, 0.040, 0.028), Color(0.86, 0.68, 0.30), Kit.METAL, 12)
			k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.55, 0.142))
			k.turn(Vector3.ZERO, [[0.175, 0.0], [0.175, 0.012], [0.160, 0.014], [0.0001, 0.010]], Color(0.95, 0.92, 0.82), Kit.GLAZE, 36)
			k.at_ = Transform3D()
			for i in 12:
				var a := TAU * i / 12.0
				k.box(Vector3(sin(a) * 0.135, 1.55 + cos(a) * 0.135 - 0.010, 0.154), Vector3(0.007, 0.020, 0.003), Color(0.10, 0.08, 0.07), Kit.PAINT, 0.001)
			k.tube([Vector3(0, 1.55, 0.158), Vector3(0.060, 1.60, 0.158)], 0.005, Color(0.10, 0.08, 0.07), Kit.PAINT, 6)
			k.tube([Vector3(0, 1.55, 0.160), Vector3(-0.045, 1.66, 0.160)], 0.004, Color(0.10, 0.08, 0.07), Kit.PAINT, 6)
			var sw := Node3D.new()
			sw.name = "swing"
			sw.position = Vector3(0, 1.22, 0.122)
			n.add_child(sw)
			var q := Kit.new()
			q.tube([Vector3.ZERO, Vector3(0, -0.62, 0)], 0.004, Color(0.86, 0.68, 0.30), Kit.METAL, 6)
			q.ball(Vector3(0, -0.65, 0), Vector3(0.055, 0.055, 0.010), Color(0.90, 0.72, 0.32), Kit.METAL, 20)
			q.put(sw)
		"books":
			k.box(Vector3(0, 0, -0.13), Vector3(0.80, 1.60, 0.018), wood.lightened(0.1), Kit.WOOD, 0.003)
			for e: float in [-0.40, 0.40]:
				k.box(Vector3(e, 0, 0), Vector3(0.028, 1.62, 0.28), wood.lightened(0.16), Kit.WOOD, 0.005)
			for i in 5:
				k.box(Vector3(0, 0.05 + i * 0.385, 0), Vector3(0.80, 0.024, 0.27), wood.lightened(0.16), Kit.WOOD, 0.004)
			for i in 4:
				var x := -0.375
				var j := 0
				while x < 0.35 and not (i == 2 and x > 0.12):
					var w := 0.022 + 0.008 * float(absi(hash([i, j])) % 4)
					var h := 0.22 + 0.022 * float(absi(hash([j, i, 5])) % 5)
					k.box(Vector3(x + w * 0.5, 0.074 + i * 0.385, 0.0), Vector3(w - 0.002, h, 0.17), Color.from_hsv(fposmod(0.618 * (i * 17 + j), 1.0), 0.46, 0.30 + 0.09 * float((i + j) % 5)), Kit.PAINT, 0.004)
					x += w
					j += 1
			k.ball(Vector3(0.25, 0.074 + 2 * 0.385 + 0.055, 0.02), Vector3(0.055, 0.055, 0.055), Color(0.36, 0.50, 0.34), Kit.GLAZE, 16)
		"aquarium":
			k.box(Vector3(0, 0, 0), Vector3(0.74, 0.70, 0.36), wood.lightened(0.1), Kit.WOOD, 0.012)
			for e: float in [-0.18, 0.18]:
				k.box(Vector3(e, 0.06, 0.183), Vector3(0.33, 0.58, 0.012), wood.lightened(0.18), Kit.WOOD, 0.006)
			k.box(Vector3(0, 0.705, 0), Vector3(0.66, 0.045, 0.28), Color(0.80, 0.70, 0.48), Kit.BAKED, 0.012)
			for i in 9:
				var x := -0.28 + 0.07 * i
				k.tube([Vector3(x, 0.74, -0.08 + 0.02 * (i % 3)), Vector3(x + 0.015, 0.84, -0.08), Vector3(x - 0.010, 0.92 + 0.02 * (i % 4), -0.07)], [0.008, 0.010, 0.003], Color(0.22, 0.52, 0.26), Kit.SOFT, 7)
			for a: Array in [[-0.35, -0.16], [0.35, -0.16], [-0.35, 0.16], [0.35, 0.16]]:
				k.box(Vector3(a[0], 0.70, a[1]), Vector3(0.012, 0.44, 0.012), Color(0.15, 0.15, 0.16), Kit.METAL, 0.002)
			k.box(Vector3(0, 1.13, 0), Vector3(0.74, 0.03, 0.36), Color(0.15, 0.15, 0.16), Kit.METAL, 0.006)
			var w := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.70, 0.38, 0.32)
			var mt := StandardMaterial3D.new()
			mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mt.albedo_color = Color(0.45, 0.75, 0.85, 0.28)
			mt.roughness = 0.05
			mt.emission_enabled = true
			mt.emission = Color(0.20, 0.45, 0.55)
			mt.emission_energy_multiplier = 0.25
			bm.material = mt
			w.mesh = bm
			w.position = Vector3(0, 0.90, 0)
			n.add_child(w)
			for i in 3:
				var f := Node3D.new()
				f.name = "fish%d" % i
				f.position = Vector3(-0.2 + 0.2 * i, 0.86 + 0.06 * i, 0)
				n.add_child(f)
				var q := Kit.new()
				var c: Color = [Color(0.95, 0.46, 0.10), Color(0.96, 0.62, 0.16), Color(0.92, 0.36, 0.12)][i]
				q.ball(Vector3.ZERO, Vector3(0.040, 0.022, 0.014), c, Kit.GLAZE, 14)
				q.ball(Vector3(-0.050, 0.004, 0), Vector3(0.022, 0.024, 0.003), c.lightened(0.2), Kit.SOFT, 10)
				q.ball(Vector3(0.026, 0.006, 0.012), Vector3.ONE * 0.004, Color(0.05, 0.05, 0.05), Kit.GLAZE, 6)
				q.put(f)
		"rug":
			var cols := [Color(0.80, 0.14, 0.16), Color(0.94, 0.56, 0.12), Color(0.95, 0.82, 0.24), Color(0.20, 0.54, 0.28), Color(0.16, 0.34, 0.66), Color(0.52, 0.20, 0.50), Color(0.10, 0.10, 0.12)]
			for i in 26:
				k.box(Vector3(-0.975 + 0.078 * i, 0, 0), Vector3(0.078, 0.010, 1.25), cols[(i * 3) % 7], Kit.CLOTH, 0.001)
			for i in 40:
				for e: float in [-1.0, 1.0]:
					k.box(Vector3(e * 1.04, 0, -0.60 + i * 0.031), Vector3(0.06, 0.005, 0.010), Color(0.92, 0.88, 0.78), Kit.CLOTH, 0.001)
		"gramophone":
			k.box(Vector3(0, 0.0, 0), Vector3(0.44, 0.62, 0.40), wood, Kit.WOOD, 0.012)
			k.box(Vector3(0, 0.62, 0), Vector3(0.40, 0.13, 0.38), wood.lightened(0.16), Kit.WOOD, 0.010)
			k.tube([Vector3(0.20, 0.68, 0.02), Vector3(0.26, 0.68, 0.02), Vector3(0.26, 0.62, 0.06), Vector3(0.30, 0.62, 0.06)], 0.007, Color(0.75, 0.75, 0.76), Kit.METAL, 8)
			var gold := Color(0.88, 0.66, 0.26)
			k.tube([Vector3(-0.13, 0.76, -0.14), Vector3(-0.15, 0.88, -0.17), Vector3(-0.10, 0.99, -0.14), Vector3(-0.02, 1.04, -0.06)], [0.012, 0.016, 0.024, 0.036], gold, Kit.METAL, 14)
			k.at_ = Transform3D(Basis.from_euler(Vector3(1.05, 0.35, 0)), Vector3(-0.02, 1.04, -0.06))
			k.turn(Vector3.ZERO, [[0.036, 0.0], [0.060, 0.09], [0.115, 0.19], [0.235, 0.27], [0.230, 0.275], [0.110, 0.20], [0.052, 0.09], [0.0001, 0.02]], gold, Kit.METAL, 34)
			k.at_ = Transform3D()
			var d := Node3D.new()
			d.name = "disc"
			d.position = Vector3(0.03, 0.755, 0.02)
			n.add_child(d)
			var q := Kit.new()
			q.turn(Vector3.ZERO, [[0.150, 0.0], [0.150, 0.004], [0.052, 0.005], [0.0001, 0.005]], Color(0.05, 0.05, 0.055), Kit.GLAZE, 40)
			q.turn(Vector3(0, 0.0052, 0), [[0.050, 0.0], [0.050, 0.001], [0.0001, 0.0012]], Color(0.76, 0.14, 0.14), Kit.PAINT, 24)
			q.box(Vector3(0.028, 0.006, 0), Vector3(0.018, 0.001, 0.006), Color(0.95, 0.85, 0.5), Kit.PAINT, 0.0003)
			q.put(d)
		"globe":
			k.turn(Vector3.ZERO, [[0.075, 0.0], [0.075, 0.012], [0.020, 0.025], [0.012, 0.055], [0.0001, 0.056]], wood, Kit.WOOD, 22)
			var o := Vector3(0, 0.185, 0)
			k.ball(o, Vector3.ONE * 0.112, Color(0.22, 0.48, 0.70), Kit.GLAZE, 30)
			for q: Array in [[0.3, 0.85, 0.035], [0.0, 0.75, 0.030], [0.15, 0.15, 0.040], [0.2, -0.25, 0.028], [1.1, 0.75, 0.045], [1.5, 0.60, 0.040], [0.8, 0.90, 0.040], [2.3, -0.45, 0.028], [-1.6, 0.75, 0.042], [-1.8, 0.95, 0.035], [-1.4, 0.45, 0.024], [-1.0, -0.15, 0.034], [-1.1, -0.55, 0.020], [3.0, 0.9, 0.03]]:
				var p := Vector3(sin(q[0]) * cos(q[1]), sin(q[1]), cos(q[0]) * cos(q[1]))
				k.at_ = Transform3D(Basis(Quaternion(Vector3.UP, p)), o + p * 0.1115)
				k.ball(Vector3.ZERO, Vector3(q[2], 0.0035, float(q[2]) * 0.8), Color(0.46, 0.60, 0.30) if q[2] < 0.041 else Color(0.80, 0.68, 0.40), Kit.PAINT, 12)
				k.at_ = Transform3D()
			var pts: Array = []
			for i in 15:
				var a := -1.15 + 2.7 * i / 14.0
				pts.append(o + Vector3(-sin(a + 0.35) * 0.0, 0, 0) + Vector3(cos(a) * 0.128, sin(a) * 0.128, 0))
			k.tube(pts, 0.006, Color(0.86, 0.68, 0.30), Kit.METAL, 8)
		"cuckoo":
			var dark := Color(0.30, 0.18, 0.10)
			k.box(Vector3(0, -0.16, 0.08), Vector3(0.24, 0.26, 0.15), dark.lightened(0.08), Kit.WOOD, 0.008)
			for e: float in [-1.0, 1.0]:                                    # the roof
				k.at_ = Transform3D(Basis(Vector3.BACK, e * -0.75), Vector3(e * 0.088, 0.145, 0.09))
				k.box(Vector3(0, -0.012, 0), Vector3(0.25, 0.024, 0.22), dark, Kit.WOOD, 0.006)
				k.at_ = Transform3D()
			for i in 9:                                                    # carved leaves round it
				var a := PI * 1.08 + PI * 0.84 * i / 8.0
				k.ball(Vector3(cos(a) * 0.150, -0.06 + sin(a) * 0.150, 0.160), Vector3(0.034, 0.016, 0.010), dark, Kit.WOOD, 9)
			k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.055, 0.158))
			k.turn(Vector3.ZERO, [[0.078, 0.0], [0.078, 0.006], [0.0001, 0.006]], Color(0.94, 0.90, 0.78), Kit.PAINT, 28)
			k.at_ = Transform3D()
			for i in 12:
				k.ball(Vector3(sin(TAU * i / 12.0) * 0.063, -0.055 + cos(TAU * i / 12.0) * 0.063, 0.166), Vector3(0.004, 0.006, 0.002), dark, Kit.PAINT, 6)
			k.tube([Vector3(0, -0.055, 0.168), Vector3(0.032, -0.030, 0.168)], 0.003, dark, Kit.PAINT, 5)
			k.tube([Vector3(0, -0.055, 0.168), Vector3(-0.010, 0.0, 0.168)], 0.0025, dark, Kit.PAINT, 5)
			k.box(Vector3(0, 0.055, 0.152), Vector3(0.060, 0.060, 0.008), Color(0.12, 0.08, 0.05), Kit.PAINT, 0.002)
			for e: float in [-0.045, 0.045]:
				k.tube([Vector3(e, -0.16, 0.10), Vector3(e, -0.50 - e, 0.10)], 0.002, Color(0.75, 0.62, 0.30), Kit.METAL, 5)
				k.turn(Vector3(e, -0.59 - e, 0.10), [[0.006, 0.0], [0.017, 0.02], [0.015, 0.07], [0.004, 0.09], [0.0001, 0.091]], dark, Kit.WOOD, 12)
			var b := Node3D.new()
			b.name = "bird"
			b.position = Vector3(0, 0.080, 0.05)
			n.add_child(b)
			var q := Kit.new()
			q.ball(Vector3.ZERO, Vector3(0.014, 0.014, 0.030), Color(0.40, 0.56, 0.72), Kit.GLAZE, 12)
			q.ball(Vector3(0, 0.012, 0.028), Vector3.ONE * 0.012, Color(0.46, 0.62, 0.78), Kit.GLAZE, 12)
			q.tube([Vector3(0, 0.012, 0.038), Vector3(0, 0.010, 0.052)], [0.004, 0.001], Color(0.90, 0.60, 0.15), Kit.GLAZE, 6)
			q.put(b)
		"train":
			for r: float in [0.60, 0.68]:
				var pts: Array = []
				for i in 41:
					pts.append(Vector3(cos(TAU * i / 40.0) * r, 0.014, sin(TAU * i / 40.0) * r))
				k.tube(pts, 0.005, Color(0.62, 0.63, 0.66), Kit.METAL, 6)
			for i in 36:
				k.at_ = Transform3D(Basis(Vector3.UP, -TAU * i / 36.0), Vector3.ZERO)
				k.box(Vector3(0.64, 0.0, 0), Vector3(0.13, 0.008, 0.022), wood, Kit.WOOD, 0.002)
			k.at_ = Transform3D()
			var t := Node3D.new()
			t.name = "train"
			n.add_child(t)
			var q := Kit.new()
			for i in 4:
				q.at_ = Transform3D(Basis(Vector3.UP, 0.245 * i), Vector3.ZERO) * Transform3D(Basis(), Vector3(0.64, 0.018, 0))
				var c: Color = [Color(0.10, 0.12, 0.13), Color(0.76, 0.16, 0.14), Color(0.16, 0.40, 0.66), Color(0.90, 0.68, 0.18)][i]
				q.box(Vector3(0, 0.016, 0), Vector3(0.064, 0.018, 0.135), Color(0.12, 0.12, 0.13), Kit.METAL, 0.003)
				if i == 0:
					q.tube([Vector3(0, 0.062, 0.030), Vector3(0, 0.062, -0.068)], 0.027, Color(0.13, 0.30, 0.20), Kit.GLAZE, 14)
					q.box(Vector3(0, 0.034, 0.045), Vector3(0.062, 0.072, 0.046), Color(0.13, 0.30, 0.20), Kit.GLAZE, 0.004)
					q.box(Vector3(0, 0.106, 0.045), Vector3(0.072, 0.007, 0.058), Color(0.10, 0.10, 0.11), Kit.PAINT, 0.003)
					q.turn(Vector3(0, 0.084, -0.045), [[0.007, 0.0], [0.007, 0.022], [0.012, 0.034], [0.0001, 0.030]], Color(0.10, 0.10, 0.11), Kit.METAL, 12)
				else:
					q.box(Vector3(0, 0.034, 0), Vector3(0.060, 0.044, 0.128), c, Kit.GLAZE, 0.005)
					q.box(Vector3(0, 0.078, 0), Vector3(0.068, 0.008, 0.136), c.darkened(0.45), Kit.PAINT, 0.004)
				for e: float in [-1.0, 1.0]:
					for z: float in [-0.042, 0.0, 0.042]:
						q.ball(Vector3(0.033 * e, 0.014, z), Vector3(0.005, 0.014, 0.014), Color(0.72, 0.16, 0.14), Kit.PAINT, 12)
			q.at_ = Transform3D()
			q.put(t)
		"guitar":
			var c := Color(0.80, 0.50, 0.22)
			k.tube([Vector3(-0.16, 0, 0.16), Vector3(0, 0.34, 0.03)], 0.010, Color(0.12, 0.12, 0.13), Kit.METAL, 8)
			k.tube([Vector3(0.16, 0, 0.16), Vector3(0, 0.34, 0.03)], 0.010, Color(0.12, 0.12, 0.13), Kit.METAL, 8)
			k.tube([Vector3(0, 0, -0.22), Vector3(0, 0.55, -0.05)], 0.010, Color(0.12, 0.12, 0.13), Kit.METAL, 8)
			k.at_ = Transform3D(Basis(Vector3.RIGHT, -0.17), Vector3(0, 0.12, 0.10))
			k.ball(Vector3(0, 0.19, 0), Vector3(0.185, 0.18, 0.048), c, Kit.GLAZE, 28)
			k.ball(Vector3(0, 0.41, 0), Vector3(0.140, 0.14, 0.046), c, Kit.GLAZE, 28)
			k.ball(Vector3(0, 0.32, 0.036), Vector3(0.050, 0.050, 0.012), Color(0.08, 0.05, 0.03), Kit.PAINT, 20)
			k.box(Vector3(0, 0.15, 0.046), Vector3(0.12, 0.022, 0.012), wood, Kit.WOOD, 0.003)
			k.box(Vector3(0, 0.40, 0.038), Vector3(0.048, 0.60, 0.020), wood.darkened(0.2), Kit.WOOD, 0.004)
			k.box(Vector3(0, 1.00, 0.030), Vector3(0.072, 0.14, 0.018), c.darkened(0.2), Kit.WOOD, 0.006)
			for i in 5:
				k.tube([Vector3(-0.018 + i * 0.009, 0.165, 0.060), Vector3(-0.016 + i * 0.008, 1.02, 0.060)], 0.0011, Color(0.88, 0.86, 0.80), Kit.METAL, 4)
			for i in 6:
				k.ball(Vector3(0.046 * (1 if i % 2 == 0 else -1), 1.03 + 0.036 * (i / 2), 0.038), Vector3(0.012, 0.007, 0.007), Color(0.88, 0.86, 0.80), Kit.METAL, 8)
			k.at_ = Transform3D()
	k.put(n)
	return n


## Blue dots in rows round a pot: [how far out, how high]
static func _dots(k: Kit, rows: Array, c: Color) -> void:
	for i in rows.size():
		var n := 14 if i % 2 == 0 else 18
		for j in n:
			var a := TAU * (j + 0.5 * float(i % 2)) / n
			k.ball(Vector3(cos(a) * (rows[i][0] - 0.0048), rows[i][1], sin(a) * (rows[i][0] - 0.0048)), Vector3.ONE * 0.0072, c if (j + i) % 4 != 0 else Color(0.72, 0.24, 0.16), Kit.GLAZE, 7)
