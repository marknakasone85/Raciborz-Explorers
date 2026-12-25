extends Node3D
## The history signs (/root/Town/Stars; asked): a post with a star at the places of data/stars.gd. F: somebody tells you what happened there, and it's stamped into your Racibórz book (J). life.told["stamps"] = [place, ...]. What the signs say is what quiz night asks.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Data := preload("res://scripts/data/stars.gd")
const Stamps := preload("res://scripts/data/stamps.gd")
const Places := preload("res://scripts/data/places.gd")
const MARKS := [5, 12, 22]
var town: Node3D
var at_ := {}                                    # place -> where its sign stands


func build() -> void:
	var gold: Array = []
	for q: Array in Places.LIST:
		var id: String = q[1][0]
		if q[0] != town.map or not Data.LIST.has(id):
			continue
		var way := deg_to_rad(float(q[4]))
		var p := _free(Vector2(q[2], q[3]), Vector2(cos(way), sin(way)))
		var o := Vector3(p.x, town.floor_at(p.x, p.y), p.y)
		at_[id] = o
		var n := Node3D.new()
		add_child(n)
		n.global_position = o
		n.rotation.y = -way
		var k := Kit.new()
		k.tube([Vector3.ZERO, Vector3(0, 1.18, 0)], 0.032, Color(0.16, 0.25, 0.36), Kit.METAL, 10)
		k.turn(Vector3.ZERO, [[0.10, 0.0], [0.09, 0.03], [0.04, 0.06], [0.0001, 0.06]], Color(0.16, 0.25, 0.36), Kit.METAL, 16)
		k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.55), Vector3(0, 1.20, 0))
		k.box(Vector3(0, -0.02, 0.0), Vector3(0.52, 0.36, 0.03), Color(0.95, 0.93, 0.86), Kit.PAINT, 0.012)
		k.box(Vector3(0, -0.045, -0.008), Vector3(0.58, 0.41, 0.02), Color(0.16, 0.25, 0.36), Kit.METAL, 0.012)
		k.at_ = Transform3D(Basis(), Vector3(0, 1.74, 0))
		for i in 5:                                                     # the star over it
			var a := TAU * i / 5.0
			k.tube([Vector3.ZERO, Vector3(sin(a) * 0.15, cos(a) * 0.15, 0)], [0.045, 0.006], Color(0.96, 0.76, 0.20), Kit.GLAZE, 8)
		k.at_ = Transform3D()
		k.put(n)
		gold.append(n)


## Beside the place, where there's room: not in anybody's way
func _free(p: Vector2, side: Vector2) -> Vector2:
	for q: Vector2 in [side * 2.0, side * -2.0, side * 3.4, side * -3.4, side.orthogonal() * 2.2, side.orthogonal() * -2.2]:
		var c := p + q
		if town.life.People.LIST.values().any(func(w: Dictionary) -> bool: return str(w.get("map", "centre")) == town.map and (w["at"] as Vector2).distance_to(c) < 3.6):
			continue
		if town.pixel(3, c.x, c.y).r < 0.02 and absf(town.height(c.x, c.y) - town.height(p.x, p.y)) < 0.8:
			return c
	return p + side * 2.0


func stamps() -> Array:
	var l: Variant = town.life.told.get("stamps", [])
	return (l as Array).filter(func(s: Variant) -> bool: return s is String and Data.LIST.has(s)) if l is Array else []


## The nearest sign you haven't read yet, or null
func nearest_new(p: Vector3) -> Variant:
	var l: Array = at_.keys().filter(func(id: String) -> bool: return not id in stamps())
	l.sort_custom(func(a: String, b: String) -> bool: return (at_[a] as Vector3).distance_squared_to(p) < (at_[b] as Vector3).distance_squared_to(p))
	return at_[l[0]] if not l.is_empty() else null


func offer(p: Vector3) -> Array:
	for id: String in at_:
		if (at_[id] as Vector3).distance_to(p) < 1.9:
			return ["star:" + id, "What happened here?", "Co się tu wydarzyło?"]
	return []


func use(id: String) -> void:
	var life: Node = town.life
	var name_ := place_name(id)
	var mine := stamps()
	var fresh := not id in mine
	if fresh:
		mine.append(id)
		life.told["stamps"] = mine
		var n := mine.size()
		var s := MARKS.filter(func(m: int) -> bool: return n >= m).size()
		life.money += 2
		life._star("history", s, false)
		life.save()
	town.hud.card(name_, Data.LIST[id][0], "", func() -> void:
		if fresh:
			town.hud.tell("A stamp in your book (J): %d of %d. + 2 zł" % [have(), all_stamps().size()], "Znaczek do klasera (J): %d z %d. + 2 zł" % [have(), all_stamps().size()]))
	if fresh:
		Sfx.near("coin")


func place_name(id: String) -> Array:
	for q: Array in Places.LIST:
		if q[1][0] == id:
			return q[1]
	return [id, id]


# ------------------------------------------------------------------ the stamp book (asked)
## Every stamp there is: [id, its name [en, pl], what it says, have you got it?, how to get it]
func all_stamps() -> Array:
	var mine := stamps()
	var out: Array = []
	for id: String in Data.LIST:
		out.append(["place:" + id, place_name(id), Data.LIST[id][0], id in mine, ["Find its sign with the golden star: %s" % place_name(id)[0], "Znajdź tablicę ze złotą gwiazdą: %s" % place_name(id)[1]]])
	for set_: Dictionary in [Stamps.PEOPLE, Stamps.POLAND]:
		for id: String in set_:
			var q: Dictionary = set_[id]
			out.append([id, q["name"], q["say"], earned(q["when"]), q["hint"]])
	return out


func earned(when: String) -> bool:
	var life: Node = town.life
	match when.get_slice(":", 0):
		"star": return int(life.stars.get(when.get_slice(":", 1), 0)) >= 1
		"wear": return town.wardrobe.owned(when.get_slice(":", 1))
		"car": return life.told.has("maluch")
		"read": return life.told.has("read_book")
	return false


func have() -> int:
	return all_stamps().filter(func(q: Array) -> bool: return q[3]).size()


func full() -> bool:
	return all_stamps().all(func(q: Array) -> bool: return q[3])


## Now and then: has something you've done brought a stamp? And the big reward
var _t := 3.0
func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or town.hud == null or town.hud.page != "" or town.life == null:
		return
	_t = 2.0
	var told: Variant = town.life.told.get("stamps_told", [])
	var known: Array = told if told is Array else []
	for q: Array in all_stamps():
		if q[3] and not (q[0] as String).begins_with("place:") and not q[0] in known:
			known.append(q[0])
			town.life.told["stamps_told"] = known
			town.life.save()
			Sfx.near("coin")
			town.hud.tell("A new stamp for your book (J): %s!" % q[1][0], "Nowy znaczek do klasera (J): %s!" % q[1][1])
			return
	if full() and not town.life.told.has("balloon"):
		town.life.told["balloon"] = true
		town.life.money += 100
		town.life.save()
		Sfx.near("clap")
		town.hud.ask(["The whole book's full!", "Cały klaser pełny!"], ["Every single stamp! The mayor shakes your hand, gives you 100 zł and says: \"Whoever knows the town so well should see it from above.\" On the Rynek stands a white and red balloon. For you!", "Masz wszystkie znaczki! Burmistrz podaje ci rękę, wręcza 100 zł i mówi: „Kto tak dobrze zna miasto, powinien zobaczyć je z góry”. Na Rynku stoi biało-czerwony balon. Dla ciebie!"],
			[["Up we go!", "Lecimy!", fly], ["Later", "Później", func() -> void: pass]] if town.map == "centre" else [["I'll be there! (Your stamp book, J)", "Będę! (Klaser, J)", func() -> void: pass]])


func fly() -> void:
	var g: Control = preload("res://scripts/balloon.gd").new()
	town.life.alight()
	town.hud.play(g, true)


func page(hud: CanvasLayer, about := "") -> void:
	var all := all_stamps()
	var n := have()
	var v: VBoxContainer = hud._sheet(Words.two("Your stamp book: %d of %d" % [n, all.size()], "Twój klaser: %d z %d" % [n, all.size()]), 1240)
	var g := GridContainer.new()
	g.columns = 8
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	var S := preload("res://scripts/stamp.gd")
	for i in all.size():
		var q: Array = all[i]
		var b := UI.button("", func() -> void:
			hud._clear()
			hud.page = "history"
			page(hud, q[0]), UI.GOLD if q[0] == about else UI.SOFT, 14, 112)
		b.name = "Stamp_" + (q[0] as String).validate_node_name()
		b.custom_minimum_size.x = 138
		var st: Control = S.new(q[0], q[3], town, Words.pick(q[1]), [2, 5, 10, 3][i % 4])
		st.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 2)
		b.add_child(st)
		g.add_child(b)
	var sc: ScrollContainer = hud._scroll(g)
	sc.custom_minimum_size.y = minf(sc.custom_minimum_size.y - 130.0, 480.0)
	v.add_child(sc)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UI.style(Color.WHITE, 18, 12.0))
	box.custom_minimum_size.y = 150
	v.add_child(box)
	var row := UI.row(18)
	box.add_child(row)
	var found: Array = all.filter(func(q: Array) -> bool: return q[0] == about)
	if found.is_empty():
		row.add_child(UI.text(Words.two("Signs with a golden star all over the town give you a stamp each, and so do your friends. When the book's full, there's a very big surprise!", "Każda tablica ze złotą gwiazdą to jeden znaczek, a kilka dostaniesz też od przyjaciół. Gdy klaser będzie pełny, czeka cię wielka niespodzianka!"), 23, UI.INK, 1130))
	else:
		var q: Array = found[0]
		var st: Control = S.new(q[0], q[3], town, Words.pick(q[1]), [2, 5, 10, 3][all.find(q) % 4])
		st.custom_minimum_size = Vector2(170, 138)
		row.add_child(st)
		var years := str(Stamps.PEOPLE[about]["years"]) if Stamps.PEOPLE.has(about) else ""
		var c := UI.column(2)
		row.add_child(c)
		c.add_child(UI.text(Words.pick(q[1]) + ("  (%s)" % years if years != "" else ""), 24, UI.GREEN if q[3] else UI.SKY))
		c.add_child(UI.text(Words.pick(q[2]) if q[3] else Words.pick(q[4]), 19, UI.INK, 950))
		if q[3]:
			Sfx.read(Words.pick(q[2]))
	if town.life.told.has("balloon") and town.map == "centre":
		var b := UI.button(Words.two("Fly over the town in the balloon", "Leć balonem nad miastem"), func() -> void:
			hud.close()
			fly(), UI.RED, 24, 56)
		b.name = "Balloon"
		v.add_child(b)
