extends Node3D
## What you own to earn money with (/root/Town/Gear): buying it, the chest by your door where it waits, what's on your back. Kept in life.told["gear"]: {id: "back" or "home"}.
##   owned(id), with_me(id), taken(), room(), buy(id), move(id); offer(p) at the chest; page_shop(hud, where), page_chest(hud), tiles for the bag page.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Data := preload("res://scripts/data/gear.gd")
const UI := preload("res://scripts/ui.gd")
var town: Node3D


func _all() -> Dictionary:
	var life: Node = town.life
	if not life.told.get("gear") is Dictionary:
		life.told["gear"] = {}
		if life.told.has("camera"):                                # (from before cameras were sold: you keep yours)
			life.told["gear"]["camera"] = "back"
	return life.told["gear"]


func owned(id: String) -> bool:
	return _all().has(id) and Data.LIST.has(id)


## On your back (or inside something that is)
func with_me(id: String) -> bool:
	var q: Dictionary = Data.LIST[id]
	return owned(id) and (with_me(q["in"]) if q.has("in") else (id == "rucksack" or str(_all()[id]) == "back"))


func room() -> int:
	return Data.BIG if owned("rucksack") else Data.ROOM


func taken() -> int:
	return _all().keys().reduce(func(a: int, k: Variant) -> int: return a + (int(Data.LIST[k]["space"]) if Data.LIST.has(k) and with_me(k) else 0), 0)


func buy(id: String) -> bool:
	var life: Node = town.life
	var q: Dictionary = Data.LIST[id]
	if owned(id) or life.money < int(q["price"]):
		return false
	life.money -= int(q["price"])
	_all()[id] = "back"
	if not q.has("in") and id != "rucksack" and taken() > room():      # no room: somebody sends it to your flat
		_all()[id] = "home"
		town.hud.tell("Your back's full: it'll wait in the chest in your flat.", "Plecak jest pełny: ta rzecz poczeka w skrzyni w twoim mieszkaniu.")
	if id == "camera":
		life.told["camera"] = true
	Sfx.near("coin")
	life.save()
	return true


func move(id: String) -> bool:
	if not owned(id) or Data.LIST[id].has("in") or id == "rucksack":
		return false
	if str(_all()[id]) == "home":
		if taken() + int(Data.LIST[id]["space"]) > room():
			return false
		_all()[id] = "back"
	else:
		_all()[id] = "home"
	town.life.save()
	return true


# ------------------------------------------------------------------ the chest in your flat, by the door
func build() -> void:
	if town.flat == null:
		return
	var f: Node3D = town.flat
	var n := Node3D.new()
	f.add_child(n)
	n.position = _spot()
	n.rotation.y = -f.s * PI * 0.5
	var k := Kit.new()
	var wood := Color(0.20, 0.42, 0.36)
	k.box(Vector3.ZERO, Vector3(1.0, 0.42, 0.50), wood, Kit.WOOD, 0.015)
	k.box(Vector3(0, 0.42, 0), Vector3(1.05, 0.10, 0.54), wood.lightened(0.08), Kit.WOOD, 0.03)
	for x: float in [-0.40, 0.40]:
		k.box(Vector3(x, 0, 0), Vector3(0.06, 0.525, 0.545), Color(0.20, 0.17, 0.14), Kit.METAL, 0.005)
	for x: float in [-0.20, 0.0, 0.20]:                           # painted flowers, as on a country chest
		for i in 5:
			k.ball(Vector3(x + cos(i * TAU / 5.0) * 0.035, 0.22 + sin(i * TAU / 5.0) * 0.035, 0.252), Vector3(0.022, 0.022, 0.004), [Color(0.86, 0.26, 0.20), Color(0.95, 0.80, 0.30), Color(0.86, 0.26, 0.20)][int(x * 5.0) + 1], Kit.PAINT, 10)
		k.ball(Vector3(x, 0.22, 0.254), Vector3(0.018, 0.018, 0.005), Color(0.98, 0.95, 0.85), Kit.PAINT, 10)
	k.box(Vector3(0, 0.40, 0.27), Vector3(0.09, 0.08, 0.02), Color(0.86, 0.68, 0.28), Kit.METAL, 0.004)
	k.put(n)
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = Vector3(1.0, 0.5, 0.5)
	c.shape = x
	c.position.y = 0.26
	b.add_child(c)
	n.add_child(b)


func _spot() -> Vector3:
	return town.flat.at(town.flat.s * (town.flat.half - 0.30), 0.02, 2.25)


func offer(p: Vector3) -> Array:
	if town.flat == null or not town.flat.inside(p) or _all().is_empty() and (town.decor == null or town.decor._all().is_empty()):
		return []
	var q: Vector3 = town.flat.to_local(p) - _spot()
	return ["gear:chest", "Open your chest", "Otwórz swoją skrzynię"] if Vector2(q.x, q.z).length() < 1.25 else []


func use(_arg: String) -> void:
	town.hud.open("chest")


# ------------------------------------------------------------------ the pages
static func _icon(id: String) -> Control:
	var c := preload("res://scripts/gear_icon.gd").new()
	c.id = id
	c.custom_minimum_size = Vector2(110, 100)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _tile(id: String, under: String, col: Color, f := Callable(), off := false) -> Button:
	var q: Dictionary = Data.LIST[id]
	var b := UI.button("", f, UI.SOFT, 20, 206)
	b.name = "Gear_" + id
	b.custom_minimum_size.x = 236
	b.disabled = off or not f.is_valid()
	var c := UI.column(0)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	c.add_child(_icon(id))
	for t: Array in [[Words.pick(q["name"]), 19, UI.INK], [Words.other(q["name"]), 13, Color(UI.INK, 0.55)], [under, 20, col]]:
		var w := UI.text(t[0], t[1], t[2], 214)
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(w)
	return b


func _back_line() -> String:
	return Words.two("On your back: %d of %d places" % [taken(), room()], "Na plecach: %d z %d miejsc" % [taken(), room()])


## What's sold at: "photo" or "tackle"
func shop(hud: CanvasLayer, where: String) -> void:
	var life: Node = town.life
	var v: VBoxContainer = hud._sheet(Words.two("The camera", "Aparat") if where == "photo" else Words.two("Pan Zenek's shop", "Sklep pana Zenka"), 1060)
	v.add_child(UI.text(Words.two("You've got %d zł. Click what you'd like to buy." % life.money, "Masz %d zł. Kliknij, co chcesz kupić." % life.money), 24))
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	for id: String in Data.LIST:
		var q: Dictionary = Data.LIST[id]
		if q["at"] != where:
			continue
		var got := owned(id)
		var first: bool = q.has("in") and not owned(q["in"])
		g.add_child(_tile(id, Words.two("You've got it", "Już masz") if got else (Words.two("The box first", "Najpierw pudełko") if first else "%d zł" % q["price"]), UI.GREEN if got else (UI.RED if life.money < int(q["price"]) or first else UI.INK), func() -> void:
			if life.money < int(q["price"]):
				hud.tell("You need %d zł more. Somebody's sure to have a job for you!" % (int(q["price"]) - life.money), "Brakuje ci %d zł. Ktoś na pewno ma dla ciebie pracę!" % (int(q["price"]) - life.money))
				return
			if buy(id):
				hud.tell(q["say"][0], q["say"][1])
				hud._clear()
				hud.page = "gearshop"
				shop(hud, where), got or first))
	v.add_child(UI.text(_back_line(), 21, Color(UI.INK, 0.7)))


func chest(hud: CanvasLayer) -> void:
	var v: VBoxContainer = hud._sheet(Words.two("What will you take today?", "Co dziś ze sobą weźmiesz?"), 1120)
	v.add_child(UI.text(Words.two("Click a thing to put it on your back, or back in the chest.", "Kliknij rzecz, żeby ją spakować albo odłożyć do skrzyni."), 23))
	for where: String in ["back", "home"]:
		v.add_child(UI.text(_back_line() if where == "back" else Words.two("In the chest", "W skrzyni"), 26, UI.SKY if where == "back" else UI.RED))
		var h := UI.row(12)
		h.custom_minimum_size.y = 90
		v.add_child(h)
		var any := false
		for id: String in Data.LIST:
			if not owned(id) or id == "rucksack" or Data.LIST[id].has("in") or str(_all()[id]) != where:
				continue
			any = true
			var n := int(Data.LIST[id]["space"])
			h.add_child(_tile(id, Words.two("%d %s" % [n, "place" if n == 1 else "places"], "%d %s" % [n, "miejsce" if n == 1 else "miejsca"]), UI.INK, func() -> void:
				if not move(id):
					hud.tell("There's no room for that. Leave something here first!", "To się już nie zmieści. Najpierw coś odłóż!")
				Sfx.near("tick")
				hud._clear()
				hud.page = "chest"
				chest(hud)))
		if not any:
			h.add_child(UI.text(Words.two("Nothing.", "Pusto."), 22, Color(UI.INK, 0.6)))
	_to_flat(hud, v)


## In the chest page: to the things for the flat
func _to_flat(hud: CanvasLayer, v: Control) -> void:
	if town.decor.Data.LIST.keys().any(func(id: String) -> bool: return town.decor.owned(id)):
		var b := UI.button(Words.two("Move things in the flat", "Urządź mieszkanie"), func() -> void:
			hud.close()
			hud.open("decor"), UI.GOLD, 24, 60)
		b.name = "Decor"
		v.add_child(b)


## For the bag page: what's on your back
func row(v: Control) -> void:
	if _all().is_empty():
		return
	v.add_child(UI.text(_back_line(), 22, UI.SKY))
	var h := UI.row(10)
	v.add_child(h)
	for id: String in Data.LIST:
		if with_me(id) and id != "rucksack":
			h.add_child(_tile(id, "", UI.INK))
