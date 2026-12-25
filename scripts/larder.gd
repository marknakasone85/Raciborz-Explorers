extends RefCounted
## What's on your shelves and what's still missing (hud.gd page "larder", F at the shelves and from "What now?"): click a food, and it says how to get it. Nobody could find out before that kefir comes from Pan Grzegorz
## at two stars, or painted eggs on Holy Saturday. And the last page, when all sixty are there.

const UI := preload("res://scripts/ui.gd")
const Words := preload("res://scripts/data/words.gd")
const Foods := preload("res://scripts/data/foods.gd")
const People := preload("res://scripts/data/people.gd")
const Feasts := preload("res://scripts/data/feasts.gd")
const Dinners := preload("res://scripts/data/dinners.gd")
const Year := preload("res://scripts/data/year.gd")
const SEASON := {"cep": "mushrooms", "bay": "mushrooms", "chanterelle": "mushrooms", "blueberries": "berries", "strawberries": "berries", "hazelnuts": "nuts"}
const WHEN := {"mushrooms": ["from July to October", "od lipca do października"], "berries": ["from the middle of June to the end of August", "od połowy czerwca do końca sierpnia"], "nuts": ["from the middle of August to the end of October", "od połowy sierpnia do końca października"]}


## [English, Polish, what the way is called and where it leads: [[en, pl], Vector3], or []]
static func how(town: Node3D, f: String) -> Array:
	var l: Node = town.life
	var q: Dictionary = Foods.LIST[f]
	var home: bool = town.map == "centre"
	var here: Vector3 = town.walker.global_position
	var bus: Array = [["Take the bus", "Pojedź autobusem"], town.bus.front(town.bus.nearest(town.head["stops"], here.x, here.z))]
	if q.has("price"):
		var s: Dictionary = Foods.SHOPS[q["at"]]
		var in_: String = s["in"]
		return ["%s sells it, for %d zł." % [s["name"][0], q["price"]], "Kupisz %s, za %d zł." % [in_, q["price"]], [s["name"], l.shop_at(q["at"])] if home else bus]
	for who: String in l.GIFTS:
		for n: int in l.GIFTS[who]:
			if l.GIFTS[who][n] == f:
				var p: Dictionary = People.LIST.get(who, People.OTHERS.get(who, {}))
				var of: String = p["pl"][0] if p.has("pl") else {"krysia": "pani Krysi", "dorota": "pani Doroty"}.get(who, "")
				var to: Array = [People.name_of(who), l.folk[who].global_position] if l.folk.has(who) else ([People.name_of(who), l.shop_at("bakery") if who == "krysia" else town.rooms._counter("restaurant")] if home and who in ["krysia", "dorota"] else bus)
				return ["A present from %s, %s, when you've got %s there." % [People.name_of(who)[0], p["where"][0], "two stars" if n == 2 else "three stars"], "Prezent od %s (%s), gdy zdobędziesz tam %s." % [of, p["where"][1], "dwie gwiazdki" if n == 2 else "trzy gwiazdki"], to]
	for id: String in Feasts.LIST:
		if f in Feasts.LIST[id]["food"]:
			var d: int = l.day + Year.until(l.day, id)
			var fe: Dictionary = Feasts.LIST[id]
			return ["For helping on a feast day: %s, %s." % [fe["name"][0], Year.text(d)[0]], "Za pomoc w święto: %s, %s." % [fe["name"][1], Year.text(d)[1]], []]
	for d: Dictionary in Dinners.DISHES:
		if f in d["foods"]:
			return ["Cook it for guests: %s. Plan the dinner at your table." % d["name"][0], "Ugotuj to dla gości: %s. Obiad zaplanujesz przy swoim stole." % d["name"][1], [["Your table", "Twój stół"], town.flat.table()] if home else bus]
	if SEASON.has(f):
		var w: Array = WHEN[SEASON[f]]
		return ["It grows in the wood round the arboretum, %s." % w[0], "Rośnie w lesie koło arboretum, %s." % w[1], (bus if home else [["The wood", "Las"], town.life.folk["hela"].global_position]) if l.is_open(SEASON[f]) else []]
	return ["Somebody in the town has it. Look round!", "Ktoś w mieście to ma. Rozejrzyj się!", []]


## Ten shelves, six on each; what's missing is only a shadow
static func page(hud: CanvasLayer, about := "") -> void:
	var town: Node3D = hud.town
	var l: Node = town.life
	var v: VBoxContainer = hud._sheet(Words.two("Your shelves: %d of %d" % [l.home.size(), Foods.LIST.size()], "Twoje półki: %d z %d" % [l.home.size(), Foods.LIST.size()]), 1400)
	var g := GridContainer.new()
	g.columns = 10
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	v.add_child(g)
	var shelves: Array = Foods.SHELVES
	for s: Array in shelves:
		var t := UI.text(Words.two(s[1], s[2]), 16, UI.RED, 132)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.custom_minimum_size.y = 42
		g.add_child(t)
	for i in 6:
		for s: Array in shelves:
			var on: Array = Foods.on(s[0])
			var f: String = on[i]
			var b := UI.button("", func() -> void:
				hud._clear()
				hud.page = "larder"
				page(hud, f), UI.GOLD if f == about else (UI.SOFT if f in l.home else Color(UI.SOFT, 0.55)), 14, 84)
			b.name = "Food_" + f
			b.custom_minimum_size.x = 132
			var p := UI.picture(hud.pics.of(f), 74)
			var c0 := CenterContainer.new()
			c0.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			c0.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(c0)
			p.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not f in l.home:
				p.modulate = Color(0.10, 0.14, 0.26, 0.45)
			c0.add_child(p)
			g.add_child(b)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", UI.style(Color.WHITE, 18, 16.0))
	box.custom_minimum_size.y = 112
	v.add_child(box)
	var r := UI.row(18)
	box.add_child(r)
	var c := UI.column(2)
	r.add_child(UI.stretch(c))
	if about == "":
		c.add_child(UI.text(Words.two("Click a shadow, and you'll see how to get it.", "Kliknij cień, a dowiesz się, jak to zdobyć."), 25, UI.INK, 1100))
		c.add_child(UI.text(Words.two("Pan Alojzy at the yard market off ul. Długa swaps for your jars and pierogi, too: something else every day.", "Pan Alojzy z targu w podwórku przy ulicy Długiej też się wymienia, za słoiki i pierogi: codziennie na coś innego."), 19, Color(UI.INK, 0.7), 1100))
		return
	var q: Dictionary = Foods.LIST[about]
	c.add_child(UI.text("%s  (%s)" % [Words.pick(q["name"]), Words.other(q["name"])], 26, UI.GREEN))
	if about in l.home or about in l.bag:
		c.add_child(UI.text(Words.pick(q["say"]) if about in l.home else Words.two("It's in your basket. Put it on the shelf!", "Masz to w koszyku. Ustaw na półce!"), 22, UI.INK, 1080))
		Sfx.both(q["name"])
		return
	var h := how(town, about)
	c.add_child(UI.text(Words.two(h[0], h[1]), 23, UI.INK, 1000))
	Sfx.read(Words.pick(q["name"]) + ". " + Words.two(h[0], h[1]))
	if not (h[2] as Array).is_empty():
		var b := UI.button(Words.two("Show me the way", "Pokaż mi drogę"), func() -> void:
			hud.close()
			l.lead(h[2]), UI.GOLD, 22, 62)
		b.name = "Way"
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)


## All sixty, and Grandma's been: what you've done, and thank you
static func the_end(hud: CanvasLayer) -> void:
	var v: VBoxContainer = hud._sheet(Words.two("Your home is full!", "Twój dom jest pełny!"), 900, false)
	for q: Array in preload("res://scripts/parade.gd").tally(hud.town):
		v.add_child(UI.text(Words.pick(q), 26, UI.INK))
	v.add_child(UI.text(Words.two("You've done it: sixty good things, and a table full of friends. The town stays open for you. There's always somebody to visit!", "Udało się: sześćdziesiąt pyszności i stół pełen przyjaciół. Miasto dalej jest otwarte. Zawsze jest kogo odwiedzić!"), 25, UI.SKY, 820))
	var b := UI.button(Words.two("On we go!", "Gramy dalej!"), hud.close, UI.GREEN, 30, 72)
	b.name = "Close"
	v.add_child(b)
	Sfx.near("clap")
