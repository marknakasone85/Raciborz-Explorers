extends Node3D
## Your clothes (/root/Town/Wardrobe; asked): the wardrobe by your door with its mirror, what's in it (data/clothes.gd, made by costume.gd), and what the weather makes of it: from December to February, out in the open without something warm on, you get cold: the
## edges of the picture freeze over and you're slower, until you've been indoors or at a warm hut for a moment. Nothing worse ever happens. In a costume people have something nice to say.
## life.told["clothes"] = {"own": [...], "on": id, "look": which of Clothes.LOOKS}

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Clothes := preload("res://scripts/data/clothes.gd")
const Costume := preload("res://scripts/costume.gd")
const SLOW := 170.0                        # seconds in the frost until you're as cold as you get
var town: Node3D
var chill := 0.0                           # 0 warm, 1 frozen
var _frost: ColorRect
var _t := 0.0
var _told_cold := -1


func _all() -> Dictionary:
	var d: Variant = town.life.told.get("clothes")
	if not d is Dictionary:
		town.life.told["clothes"] = {"own": [], "on": "warm" if Clothes.LIST.has("warm") and town.life.Year.at(town.life.day)[2] == "winter" else "home", "look": 0}
	return town.life.told["clothes"]


func owned(id: String) -> bool:
	return Clothes.LIST.has(id) and (int(Clothes.LIST[id]["price"]) == 0 or _all().get("own", []) is Array and id in _all().get("own", []))


func on() -> String:
	var s := str(_all().get("on", "home"))
	return s if owned(s) else "home"


func look() -> int:
	return posmod(int(_all().get("look", 0)), Clothes.LOOKS.size())


func put_on(id: String) -> void:
	if not owned(id):
		return
	_all()["on"] = id
	town.life.save()
	if town.walker.hands:
		town.walker.hands._wear = []
	if Clothes.LIST[id]["warm"]:
		chill = minf(chill, 0.3)


func set_look(n: int) -> void:
	_all()["look"] = posmod(n, Clothes.LOOKS.size())
	town.life.save()


func buy(id: String) -> bool:
	var life: Node = town.life
	if owned(id) or life.money < int(Clothes.LIST[id]["price"]):
		return false
	life.money -= int(Clothes.LIST[id]["price"])
	if not _all().get("own") is Array:
		_all()["own"] = []
	_all()["own"].append(id)
	life.save()
	Sfx.near("coin")
	return true


## You, as others see you (the mirror, the parade): a child, so a little smaller
func me() -> Node3D:
	return Costume.figure(look(), on())


# ------------------------------------------------------------------ the wardrobe in the flat
func _spot() -> Vector3:
	return town.flat.at(town.flat.s * (town.flat.half - 0.33), 0.018, 0.98)


func build() -> void:
	if town.flat == null:
		return
	var n := Node3D.new()
	town.flat.add_child(n)
	n.position = _spot()
	n.rotation.y = -town.flat.s * PI * 0.5                             # (its front, +z, looks into the room)
	var k := Kit.new()
	var pine := Color(0.62, 0.42, 0.24)
	k.box(Vector3(0, 0.0, 0), Vector3(1.10, 0.10, 0.52), pine.darkened(0.25), Kit.WOOD, 0.008)
	k.box(Vector3(0, 0.10, 0), Vector3(1.06, 1.92, 0.50), pine, Kit.WOOD, 0.010)
	k.box(Vector3(0, 2.02, 0.01), Vector3(1.18, 0.07, 0.58), pine.darkened(0.12), Kit.WOOD, 0.020)
	k.box(Vector3(-0.265, 0.16, 0.252), Vector3(0.50, 1.80, 0.022), pine.lightened(0.05), Kit.WOOD, 0.008)
	for y: float in [0.24, 1.02]:                                       # painted panels on the left door: flowers, as in Opole Silesia
		k.box(Vector3(-0.265, y, 0.266), Vector3(0.38, 0.66, 0.008), Color(0.24, 0.42, 0.46), Kit.PAINT, 0.004)
		for i in 7:
			var a := TAU * i / 6.0
			var r := 0.0 if i == 6 else 0.085
			var p := Vector3(-0.265 + cos(a) * r, y + 0.36 + sin(a) * r * 1.2, 0.276)
			for j in 6:
				k.ball(p + Vector3(cos(j * 1.05) * 0.022, sin(j * 1.05) * 0.022, 0), Vector3(0.017, 0.017, 0.004), [Color(0.86, 0.20, 0.18), Color(0.95, 0.78, 0.30), Color(0.94, 0.92, 0.88)][i % 3], Kit.PAINT, 10)
			k.ball(p + Vector3(0, 0, 0.003), Vector3(0.012, 0.012, 0.004), Color(0.95, 0.72, 0.18), Kit.PAINT, 8)
		for e: float in [-1.0, 1.0]:
			k.tube([Vector3(-0.265, y + 0.08, 0.273), Vector3(-0.265 + e * 0.07, y + 0.15, 0.273), Vector3(-0.265 + e * 0.11, y + 0.24, 0.273)], 0.006, Color(0.36, 0.58, 0.30), Kit.PAINT, 6)
	k.box(Vector3(0.265, 0.16, 0.252), Vector3(0.50, 1.80, 0.022), pine.darkened(0.06), Kit.WOOD, 0.008)          # the right one: the mirror's frame
	k.ball(Vector3(-0.035, 1.02, 0.285), Vector3.ONE * 0.022, Color(0.85, 0.68, 0.32), Kit.METAL, 14)
	k.put(n)
	var q := MeshInstance3D.new()
	var m := QuadMesh.new()
	m.size = Vector2(0.42, 1.64)
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(0.80, 0.86, 0.90)
	mt.metallic = 0.92
	mt.roughness = 0.08
	m.material = mt
	q.mesh = m
	q.position = Vector3(0.265, 1.06, 0.268)
	n.add_child(q)
	town.flat._solid(town.flat.s * (town.flat.half - 0.33), 0.98, 0.56, 1.12, 2.1)


func offer(p: Vector3) -> Array:
	if town.flat == null or not town.flat.inside(p):
		return []
	var q: Vector3 = town.flat.to_local(p) - _spot()
	return ["wear:open", "Change your clothes", "Przebierz się"] if Vector2(q.x, q.z).length() < 1.30 else []


# ------------------------------------------------------------------ in front of the mirror
func page(hud: CanvasLayer) -> void:
	var v: VBoxContainer = hud._sheet(Words.two("What will you wear?", "W co się ubierzesz?"), 1180)
	var h := UI.row(24)
	v.add_child(h)
	var left := UI.column(8)
	h.add_child(left)
	var pic := UI.picture(town.hud_pics().you(look(), on(), true), 400)
	pic.custom_minimum_size = Vector2(260, 440)
	left.add_child(pic)
	var r := UI.row(8)
	left.add_child(r)
	for d: int in [-1, 1]:
		var b := UI.button("‹" if d < 0 else "›", func() -> void:
			set_look(look() + d)
			_again(hud), UI.GOLD, 30, 50)
		b.name = "Look%d" % d
		b.custom_minimum_size.x = 70
		r.add_child(b)
		if d < 0:
			r.add_child(UI.stretch(UI.text(Words.two("You", "Ty") + " %d/%d" % [look() + 1, Clothes.LOOKS.size()], 21)))
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	h.add_child(g)
	for id: String in Clothes.ORDER:
		if owned(id):
			g.add_child(tile(id, Words.two("You're wearing it", "Masz na sobie") if id == on() else "", id == on(), func() -> void:
				put_on(id)
				hud.tell(Clothes.LIST[id]["say"][0], Clothes.LIST[id]["say"][1])
				_again(hud)))
	if g.get_child_count() < Clothes.ORDER.size():
		v.add_child(UI.text(Words.two("More clothes, folk costumes too: at Pani Stefania's stall in the yard market off ul. Długa.", "Więcej ubrań, także stroje ludowe, ma pani Stefania na targu w podwórku przy ulicy Długiej."), 20, Color(UI.INK, 0.7), 1100))


func _again(hud: CanvasLayer) -> void:
	hud._clear()
	hud.page = "wear"
	page(hud)


func tile(id: String, under: String, lit: bool, f: Callable, off := false) -> Button:
	var q: Dictionary = Clothes.LIST[id]
	var b := UI.button("", f, UI.GOLD if lit else UI.SOFT, 18, 244)
	b.name = "Wear_" + id
	b.custom_minimum_size.x = 158
	b.disabled = off
	var c := UI.column(0)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	var p := UI.picture(town.hud_pics().you(look(), id), 150)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(p)
	for t: Array in [[Words.pick(q["name"]), 16, UI.INK], [under, 16, UI.GREEN]]:
		if t[0] != "":
			var w := UI.text(t[0], t[1], t[2], 144)
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(w)
	return b


## Pani Stefania's stall
func shop(hud: CanvasLayer) -> void:
	var life: Node = town.life
	var v: VBoxContainer = hud._sheet(Words.two("Pani Stefania, dressmaker", "Pani Stefania, krawcowa"), 1180)
	v.add_child(UI.text(Words.two("You've got %d zł. Everything's made to fit you." % life.money, "Masz %d zł. Wszystko szyte na twoją miarę." % life.money), 24))
	var g := GridContainer.new()
	g.columns = 7
	g.add_theme_constant_override("h_separation", 8)
	v.add_child(g)
	for id: String in Clothes.ORDER:
		var pr := int(Clothes.LIST[id]["price"])
		if pr == 0:
			continue
		var got := owned(id)
		var t := tile(id, Words.two("Yours", "Już masz") if got else "%d zł" % pr, false, func() -> void:
			if life.money < pr:
				hud.tell("You need %d zł more. Somebody's sure to have a job for you!" % (pr - life.money), "Brakuje ci %d zł. Ktoś na pewno ma dla ciebie pracę!" % (pr - life.money))
				return
			if buy(id):
				hud.tell("It's hanging in your wardrobe at home, by the door. " + Clothes.LIST[id]["say"][0], "Wisi już w twojej szafie, przy drzwiach. " + Clothes.LIST[id]["say"][1])
				hud._clear()
				hud.page = "clothshop"
				shop(hud), got)
		t.custom_minimum_size.x = 150
		g.add_child(t)


# ------------------------------------------------------------------ the cold, and what people say
## In the morning: a look out of the window
func new_day() -> void:
	chill = 0.0
	var winter: bool = town.life.Year.at(town.life.day)[2] == "winter"
	var warm: bool = Clothes.LIST[on()]["warm"]
	if winter and not warm:
		town.hud.tell("Snow outside! Put on something warm: the wardrobe's by the door.", "Na dworze śnieg! Załóż coś ciepłego: szafa stoi przy drzwiach.")
	elif not winter and on() == "warm":
		town.hud.tell("Too warm for a winter coat today. The wardrobe's by the door!", "Dziś za ciepło na zimowy płaszcz. Szafa stoi przy drzwiach!")


func freezing() -> bool:                                               # is it the weather for it, and are you out in it?
	return town.life.Year.at(town.life.day)[2] == "winter" and not Clothes.LIST[on()]["warm"] and not sheltered()


func sheltered() -> bool:
	var p: Vector3 = town.walker.global_position
	if town.rooms and town.rooms.inside(p + Vector3.UP * 0.5) != "" or town.hud.page != "":
		return true
	for q: Array in [[town.sowa, 0.5], [town.museum, 0.5], [town.geo, 0.5]] + town.houses.map(func(n: Node3D) -> Array: return [n, 0.5]):
		if q[0] != null and q[0].floor_in(p.x, p.z) > -900.0:
			return true
	return town.map == "centre" and town.life.is_open("tree") and Vector2(p.x + 13.0, p.z - 14.0).length() < 5.0          # (the hut with hot tea)


func legs() -> float:                                                  # how much of your running is left
	return 1.0 - 0.35 * smoothstep(0.55, 1.0, chill)


func _process(dt: float) -> void:
	if town.life == null or town.hud == null:
		return
	if freezing():
		chill = minf(1.0, chill + dt / SLOW)
		if chill > 0.5 and _told_cold != town.life.day:
			_told_cold = town.life.day
			town.hud.tell("Brrr! Go indoors for a moment, have some hot tea at the hut on the Rynek, or put on something warm at home.", "Brrr! Wejdź na chwilę do środka, napij się herbaty w budce na Rynku albo ubierz się w domu cieplej.")
	else:
		chill = maxf(0.0, chill - dt / (9.0 if sheltered() else 40.0))
	_show_frost()
	_t -= dt
	if _t <= 0.0:
		_t = 1.0
		_praise()


func _show_frost() -> void:
	if chill < 0.3:
		if _frost:
			_frost.visible = false
		return
	if _frost == null:
		_frost = ColorRect.new()
		_frost.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_frost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := Shader.new()
		s.code = "shader_type canvas_item;\nuniform float k = 0.0;\nfloat h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }\nfloat n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }\nvoid fragment() {\n	vec2 p = UV * 2.0 - 1.0;\n	float d = pow(pow(abs(p.x), 4.0) + pow(abs(p.y), 4.0), 0.25);\n	float g = n(UV * vec2(26.0, 15.0)) * 0.5 + n(UV * vec2(70.0, 40.0)) * 0.3 + n(UV * vec2(170.0, 95.0)) * 0.2;\n	float a = smoothstep(1.02 - 0.34 * k, 1.12, d + (g - 0.5) * 0.36);\n	COLOR = vec4(vec3(0.86, 0.93, 1.0) * (0.85 + 0.25 * g), a * 0.85 * k);\n}\n"
		var m := ShaderMaterial.new()
		m.shader = s
		_frost.material = m
		town.hud.add_child(_frost)
		town.hud.move_child(_frost, 0)
	_frost.visible = true
	(_frost.material as ShaderMaterial).set_shader_parameter("k", smoothstep(0.3, 1.0, chill))


func _praise() -> void:
	var id := on()
	if not Clothes.PRAISE.has(id) or town.hud.page != "" or town.walker.ride != "":
		return
	var life: Node = town.life
	var who: String = life.near_person()
	if who == "" or life.today.has("fine_" + who):
		return
	life.today["fine_" + who] = 1
	var n := int(life.today.get("fine", 0))
	life.today["fine"] = n + 1
	var s: Array = Clothes.PRAISE[id][absi(hash(who)) % Clothes.PRAISE[id].size()]
	var name_: String = life.People.LIST[who]["name"]
	var got := 2 if n < 3 else 0
	life.money += got
	town.hud.tell("%s: \"%s\"%s" % [name_, s[0], "  + 2 zł" if got > 0 else ""], "%s: „%s”%s" % [name_, s[1], "  + 2 zł" if got > 0 else ""])
