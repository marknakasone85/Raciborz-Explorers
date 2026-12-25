extends Node3D
## Your own plot among the real allotments by the Strzecha (/root/Town/Garden; asked). Pan Antoni has the seeds; sow from March, water once a day (the can holds four beds, the barrel fills it), pick what's ripe, and Pani Bronia buys it at her cart in the yard market off ul.
## Długa: less for every bed of the same kind on one day. Nothing dies if you forget it: it only waits. In November the beds are dug over, and empty until spring.
## life.told["garden"] = {"beds": [[what, days watered, the day it was last watered]...8], "can": 0 to 4}, life.told["crops"] = {what: how many crates}

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const UI := preload("res://scripts/ui.gd")
const Data := preload("res://scripts/data/garden.gd")
const AT := Vector2(-694.0, -468.0)
const CART := Vector2(-88.0, 62.0)                # in the yard market
const N := 8
var town: Node3D
var _plants: Array = []                          # what's standing on each bed now: [node, "what stage"]
var _wet: Array = []


func _y(p: Vector2) -> Vector3:
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func bed_at(i: int) -> Vector2:
	return AT + Vector2(-2.7 + 1.8 * (i % 4), -1.5 + 2.6 * (i / 4))


func _all() -> Dictionary:
	var d: Variant = town.life.told.get("garden")
	if not d is Dictionary or not d.get("beds") is Array or (d["beds"] as Array).size() != N:
		town.life.told["garden"] = {"beds": range(N).map(func(_i: int) -> Array: return ["", 0, 0]), "can": 0}
	for i in N:
		var b: Variant = town.life.told["garden"]["beds"][i]
		if not b is Array or b.size() != 3 or not (b[0] is String) or b[0] != "" and not Data.LIST.has(b[0]):
			town.life.told["garden"]["beds"][i] = ["", 0, 0]
	return town.life.told["garden"]


func bed(i: int) -> Array:
	return _all()["beds"][i]


func crops() -> Dictionary:
	if not town.life.told.get("crops") is Dictionary:
		town.life.told["crops"] = {}
	return town.life.told["crops"]


func month() -> int:
	return int(town.life.Year.at(town.life.day)[0])


func ripe(i: int) -> bool:
	var b := bed(i)
	return b[0] != "" and int(b[1]) >= int(Data.LIST[b[0]]["days"])


func growing() -> bool:
	return month() >= 3 and month() <= 10


func can_sow(id: String) -> bool:
	return month() >= int(Data.LIST[id]["from"]) and month() <= int(Data.LIST[id]["to"])


func build() -> void:
	if town.map != "centre":
		return
	var k := Kit.new()
	var wood := Color(0.62, 0.46, 0.29)
	for i in N:                                                          # raised beds of boards
		var o := _y(bed_at(i))
		k.box(o - Vector3.UP * 0.05, Vector3(1.24, 0.25, 1.54), Color(0.27, 0.18, 0.12), Kit.BAKED, 0.03)
		for q: Array in [[Vector3(0, -0.05, 0.80), Vector3(1.38, 0.30, 0.05)], [Vector3(0, -0.05, -0.80), Vector3(1.38, 0.30, 0.05)], [Vector3(0.665, -0.05, 0), Vector3(0.05, 0.30, 1.6)], [Vector3(-0.665, -0.05, 0), Vector3(0.05, 0.30, 1.6)]]:
			k.box(o + q[0], q[1], wood.darkened(0.05 * float(i % 3)), Kit.WOOD, 0.008)
		_plants.append([null, ""])
	for q: Array in [[Vector2(-4.4, -3.2), Vector2(4.4, -3.2)], [Vector2(-4.4, 3.4), Vector2(-4.4, -3.2)], [Vector2(4.4, -3.2), Vector2(4.4, 3.4)]]:          # a low fence of sticks on three sides
		var n := int((q[0] as Vector2).distance_to(q[1]) / 0.55)
		for i in n + 1:
			var p := _y(AT + (q[0] as Vector2).lerp(q[1], float(i) / n))
			k.tube([p, p + Vector3(0.02 * float(i % 2), 0.55, 0)], 0.018, wood.darkened(0.1), Kit.WOOD, 6)
			if i < n:
				var r := _y(AT + (q[0] as Vector2).lerp(q[1], float(i + 1) / n))
				k.tube([p + Vector3.UP * 0.42, r + Vector3.UP * 0.42], 0.012, wood, Kit.WOOD, 5)
	var b := _y(barrel())                                                # a blue barrel, a can
	k.turn(b, [[0.26, 0.0], [0.30, 0.10], [0.31, 0.45], [0.30, 0.80], [0.27, 0.90], [0.25, 0.90], [0.25, 0.80], [0.0001, 0.78]], Color(0.16, 0.36, 0.62), Kit.GLAZE, 26)
	k.turn(b + Vector3(0.55, 0, 0.1), [[0.12, 0.0], [0.12, 0.24], [0.09, 0.26], [0.0001, 0.25]], Color(0.30, 0.56, 0.34), Kit.METAL, 18)
	k.tube([b + Vector3(0.65, 0.06, 0.1), b + Vector3(0.90, 0.30, 0.1)], [0.025, 0.018], Color(0.30, 0.56, 0.34), Kit.METAL, 8)
	k.turn(b + Vector3(0.90, 0.29, 0.1), [[0.02, 0.0], [0.05, 0.04], [0.0001, 0.045]], Color(0.30, 0.56, 0.34), Kit.METAL, 12)
	k.tube([b + Vector3(0.44, 0.20, 0.1), b + Vector3(0.38, 0.34, 0.1), b + Vector3(0.56, 0.36, 0.1)], 0.012, Color(0.30, 0.56, 0.34), Kit.METAL, 7)
	k.box(_y(AT + Vector2(-3.9, 3.7)), Vector3(0.06, 1.1, 0.06), wood, Kit.WOOD, 0.006)                    # its number
	k.box(_y(AT + Vector2(-3.9, 3.7)) + Vector3(0, 1.0, 0.04), Vector3(0.62, 0.34, 0.03), Color(0.95, 0.93, 0.86), Kit.PAINT, 0.008)
	_cart(k)
	k.put(self)
	var l := Label3D.new()
	l.text = "TWOJA DZIAŁKA"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 48
	l.pixel_size = 0.0014
	l.modulate = Color(0.20, 0.34, 0.18)
	l.outline_size = 0
	l.position = _y(AT + Vector2(-3.9, 3.7)) + Vector3(0, 1.17, 0.062)
	add_child(l)
	var body := StaticBody3D.new()
	for q: Array in [[b + Vector3(0.1, 0.45, 0), Vector3(0.8, 0.9, 0.6)], [_y(CART) + Vector3(0, 0.45, 0), Vector3(2.2, 0.9, 1.0)]]:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		body.add_child(c)
	add_child(body)
	show_beds.call_deferred()


func barrel() -> Vector2:
	return AT + Vector2(3.7, 3.0)


## Pani Bronia's handcart with crates
func _cart(k: Kit) -> void:
	var o := _y(CART)
	var wood := Color(0.52, 0.36, 0.22)
	k.box(o + Vector3(0, 0.62, 0), Vector3(2.0, 0.08, 0.95), wood, Kit.WOOD, 0.010)
	for e: float in [-0.55, 0.55]:
		for s: float in [-0.52, 0.52]:
			k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), o + Vector3(e, 0.33, s))
			k.turn(Vector3(0, -0.03, 0), [[0.27, 0.0], [0.33, 0.0], [0.33, 0.06], [0.27, 0.06], [0.27, 0.0]], Color(0.30, 0.20, 0.13), Kit.WOOD, 26)
			k.at_ = Transform3D()
			for i in 8:
				var a := TAU * i / 8.0
				k.tube([o + Vector3(e, 0.33, s), o + Vector3(e + cos(a) * 0.28, 0.33 + sin(a) * 0.28, s)], 0.016, wood, Kit.WOOD, 6)
	var i := 0
	for id: String in Data.LIST:
		var p := o + Vector3(-0.66 + 0.66 * (i % 3), 0.70 + 0.0 * i, 0.24 - 0.46 * (i / 3))
		k.box(p, Vector3(0.60, 0.05, 0.42), wood.lightened(0.2), Kit.WOOD, 0.004)
		for q: Array in [[Vector3(0, 0, 0.21), Vector3(0.60, 0.20, 0.02)], [Vector3(0, 0, -0.21), Vector3(0.60, 0.20, 0.02)], [Vector3(0.30, 0, 0), Vector3(0.02, 0.20, 0.42)], [Vector3(-0.30, 0, 0), Vector3(0.02, 0.20, 0.42)]]:
			k.box(p + q[0], q[1], wood.lightened(0.26), Kit.WOOD, 0.004)
		for j in (12 if id != "pumpkin" else 3):
			var r := 0.055 if id != "pumpkin" else 0.13
			k.ball(p + Vector3(-0.21 + 0.14 * (j % 4) if id != "pumpkin" else -0.18 + 0.18 * j, 0.14 + 0.05 * float(j / 8), -0.12 + 0.12 * (j / 4 % 3) if id != "pumpkin" else 0.0), Vector3(r, r * 0.9, r), (Data.LIST[id]["col"] as Color).darkened(0.05 * float(j % 3)), Kit.SOFT, 10)
		i += 1


# ------------------------------------------------------------------ what grows
func show_beds() -> void:
	if town.map != "centre":
		return
	if not growing() and not town.life.guest():                          # dug over for the winter
		for i in N:
			if bed(i)[0] != "":
				if ripe(i):                                              # (nothing's lost if you forget it)
					crops()[bed(i)[0]] = int(crops().get(bed(i)[0], 0)) + 1
					get_tree().create_timer(6.0).timeout.connect(town.hud.tell.bind("Pan Antoni picked what was ripe on your plot. It's waiting for Pani Bronia at the yard market.", "Pan Antoni zebrał z twojej działki to, co było dojrzałe. Pani Bronia z targu w podwórku chętnie to kupi."))
				_all()["beds"][i] = ["", 0, 0]
	for i in N:
		var b := bed(i)
		var key := "" if b[0] == "" else "%s%d%s" % [b[0], mini(4, int(4.0 * float(b[1]) / float(Data.LIST[b[0]]["days"]))), int(b[2]) == town.life.stamp()]
		if _plants[i][1] == key:
			continue
		if _plants[i][0] and is_instance_valid(_plants[i][0]):
			_plants[i][0].queue_free()
		_plants[i] = [null, key]
		if key == "":
			continue
		var n := Node3D.new()
		add_child(n)
		n.global_position = _y(bed_at(i)) + Vector3.UP * 0.20
		var k := Kit.new()
		if int(b[2]) == town.life.stamp():                                     # wet earth is darker
			k.box(Vector3(0, -0.012, 0), Vector3(1.22, 0.016, 1.52), Color(0.15, 0.10, 0.07), Kit.GLAZE, 0.004)
		plant(k, b[0], clampf(float(b[1]) / float(Data.LIST[b[0]]["days"]), 0.0, 1.0))
		k.put(n)
		_plants[i][0] = n


static func plant(k: Kit, id: String, g: float) -> void:                  # g: 0 just sown, 1 ripe
	var green := Color(0.28, 0.52, 0.20)
	var c: Color = Data.LIST[id]["col"]
	var many: int = {"pumpkin": 2, "sunflower": 6}.get(id, 12)
	for i in many:
		var p := Vector3(-0.42 + 0.28 * (i % 4), 0, -0.52 + 0.52 * (i / 4)) if many == 12 else (Vector3(-0.38 + 0.38 * (i % 3), 0, -0.40 + 0.8 * (i / 3)) if many == 6 else Vector3(0, 0, -0.38 + 0.76 * i))
		var s := 0.25 + 0.75 * g
		if g < 0.05:                                                        # only a little heap
			k.ball(p, Vector3(0.05, 0.02, 0.05), Color(0.36, 0.25, 0.16), Kit.BAKED, 8)
			continue
		match id:
			"sunflower":
				var h := 1.55 * s
				k.tube([p, p + Vector3(0.01, h, 0)], 0.016 * s + 0.006, green, Kit.SOFT, 7)
				for j in 4:
					k.ball(p + Vector3(0.10 * cos(j * 2.4), h * (0.25 + 0.17 * j), 0.10 * sin(j * 2.4)), Vector3(0.10, 0.015, 0.07) * s, green, Kit.SOFT, 9)
				if g > 0.7:
					for j in 13:
						var a := TAU * j / 13.0
						k.ball(p + Vector3(cos(a) * 0.12, h + sin(a) * 0.12, 0.045), Vector3(0.045, 0.045, 0.012), c, Kit.SOFT, 8)
					k.ball(p + Vector3(0, h, 0.05), Vector3(0.085, 0.085, 0.030), Color(0.28, 0.17, 0.08), Kit.CLOTH, 14)
			"pumpkin":
				for j in 9:
					var a := j * 2.4
					k.ball(p + Vector3(cos(a) * 0.36, 0.14 + 0.03 * (j % 3), sin(a) * 0.26) * Vector3(s, s, s), Vector3(0.14, 0.02, 0.13) * s, green.darkened(0.08), Kit.SOFT, 10)
				if g > 0.55:
					for j in 8:
						var a := TAU * j / 8.0
						k.ball(p + Vector3(cos(a) * 0.08, 0.15, sin(a) * 0.08) * g, Vector3(0.13, 0.15, 0.13) * g, c.darkened(0.06 * float(j % 2)), Kit.SOFT, 14)
					k.tube([p + Vector3(0, 0.28, 0) * g, p + Vector3(0.03, 0.37, 0) * g], 0.018, Color(0.42, 0.46, 0.20), Kit.WOOD, 7)
			_:
				for j in 5:
					var a := j * 1.26 + i
					k.tube([p, p + Vector3(cos(a) * 0.09, (0.24 if id != "strawberry" else 0.13), sin(a) * 0.09) * s], [0.005, 0.016 if id != "carrot" else 0.010], green.lightened(0.04 * float(j % 3)), Kit.SOFT, 6)
					if id in ["strawberry", "potato"]:
						k.ball(p + Vector3(cos(a) * 0.09, 0.14 if id == "strawberry" else 0.22, sin(a) * 0.09) * s, Vector3(0.055, 0.012, 0.050) * s, green, Kit.SOFT, 8)
				if g >= 1.0:
					for j in (3 if id == "strawberry" else 1):
						k.ball(p + (Vector3(cos(j * 2.1) * 0.10, 0.025, sin(j * 2.1) * 0.10) if id == "strawberry" else Vector3(0, 0.015, 0)), Vector3.ONE * (0.026 if id == "strawberry" else 0.042), c, Kit.GLAZE, 10)


# ------------------------------------------------------------------ what F does
func offer(p: Vector3) -> Array:
	if town.map != "centre" or Vector2(p.x, p.z).distance_to(AT) > 8.0:
		return []
	var q := Vector2(p.x, p.z)
	if q.distance_to(barrel()) < 1.6 and growing():
		return ["garden:fill", "Fill the watering can", "Napełnij konewkę"]
	var best := -1
	var far := 1.7
	for i in N:
		var d := q.distance_to(bed_at(i))
		if d < far:
			far = d
			best = i
	if best < 0:
		return []
	var b := bed(best)
	if not growing():
		return []
	if b[0] == "":
		return ["garden:sow%d" % best, "Sow something here", "Posiej coś tutaj"]
	var n: Array = Data.LIST[b[0]]["name"]
	if ripe(best):
		return ["garden:pick%d" % best, "Pick them: %s" % (n[0] as String).to_lower(), "Zbierz: %s" % (n[1] as String).to_lower()]
	if int(b[2]) == town.life.stamp():
		return []
	return ["garden:water%d" % best, "Water them: %s" % (n[0] as String).to_lower(), "Podlej: %s" % (n[1] as String).to_lower()]


func use(what: String) -> void:
	var life: Node = town.life
	if what == "fill":
		_all()["can"] = 4
		life.save()
		_work("Put it on the shelf", 1.0)
		Sfx.near("splash", -10.0)
		town.hud.tell("Full: enough for four beds.", "Pełna: wystarczy na cztery grządki.")
		return
	var i := int(what.right(1))
	var b := bed(i)
	if what.begins_with("sow"):
		_which = i
		town.hud.how("garden", town.hud.open.bind("seeds"))
	elif what.begins_with("water"):
		if int(_all()["can"]) <= 0:
			town.hud.tell("The can's empty. The blue barrel's at the corner.", "Konewka jest pusta. Niebieska beczka stoi w rogu.")
			life.lead([["The barrel", "Beczka"], _y(barrel())])
			return
		_all()["can"] = int(_all()["can"]) - 1
		b[1] = int(b[1]) + 1
		b[2] = life.stamp()
		life.save()
		_work("Give it", 0.9)
		Sfx.near("splash", -14.0)
		show_beds()
		var left := int(Data.LIST[b[0]]["days"]) - int(b[1])
		town.hud.tell("Ripe already: you can pick them!" if left <= 0 else ("They'll want water on one more day." if left == 1 else "They'll want water on %d more days." % left), "Już dojrzałe, można zbierać!" if left <= 0 else ("Jeszcze jedno podlewanie, innego dnia." if left == 1 else "Trzeba je podlać jeszcze %d razy, za każdym razem innego dnia." % left))
	elif what.begins_with("pick"):
		crops()[b[0]] = int(crops().get(b[0], 0)) + 1
		var n: Dictionary = Data.LIST[b[0]]
		_all()["beds"][i] = ["", 0, 0]
		life._star("antoni", mini(3, _harvests(1)), false)
		life.save()
		_work("Look for it", 1.2)
		Sfx.near("step_grass")
		show_beds()
		town.hud.tell("A crate of %s! Pani Bronia buys it at the yard market off ul. Długa." % (n["name"][0] as String).to_lower(), "Skrzynka %s! Kupi ją pani Bronia na targu w podwórku przy ulicy Długiej." % n["of"])


func _harvests(more := 0) -> int:                                       # stars: three crates, eight, fifteen
	var n := int(town.life.told.get("harvests", 0)) + more
	town.life.told["harvests"] = n
	return [3, 8, 15].filter(func(m: int) -> bool: return n >= m).size()


func _work(what: String, secs: float) -> void:
	town.walker.hands.work(what, secs)
	get_tree().create_timer(secs).timeout.connect(func() -> void: town.walker.hands.work("", 0.0))


var _which := 0
func sow(id: String) -> bool:
	var life: Node = town.life
	var price := int(Data.LIST[id]["seed"])
	if not can_sow(id) or life.money < price or bed(_which)[0] != "":
		return false
	life.money -= price
	_all()["beds"][_which] = [id, 0, 0]
	life.save()
	Sfx.near("step_grass")
	show_beds()
	return true


func seeds(hud: CanvasLayer) -> void:
	var life: Node = town.life
	var v: VBoxContainer = hud._sheet(Words.two("What will you sow?", "Co posiejesz?"), 1080)
	v.add_child(UI.text(Words.two("You've got %d zł. Water it once a day; when it's ripe, sell it at the yard market." % life.money, "Masz %d zł. Podlewaj raz dziennie, a gdy dojrzeje, sprzedaj na targu w podwórku." % life.money), 23))
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 10)
	v.add_child(g)
	for id: String in Data.LIST:
		var q: Dictionary = Data.LIST[id]
		var ok := can_sow(id)
		var M: Array = life.Year.MONTHS[int(q["from"])]
		var b := UI.button("", func() -> void:
			if sow(id):
				hud.close()
				hud.tell(q["say"][0], q["say"][1])
			else:
				hud.tell("You need %d zł for the seeds." % q["seed"], "Na nasiona potrzeba %d zł." % q["seed"]), UI.SOFT, 16, 214)
		b.name = "Seed_" + id
		b.custom_minimum_size.x = 160
		b.disabled = not ok
		var c := UI.column(0)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(c)
		c.add_child(UI.picture(town.hud_pics().crop(id), 104))
		for t: Array in [[Words.pick(q["name"]), 18, UI.INK], [Words.two("%d zł, %d days" % [q["seed"], q["days"]], "%d zł, %d dni" % [q["seed"], q["days"]]), 15, Color(UI.INK, 0.7)], [Words.two("pays %d zł" % q["pays"], "zarobisz %d zł" % q["pays"]) if ok else Words.two("not in this month", "nie w tym miesiącu"), 15, UI.GREEN if ok else UI.RED]]:
			var w := UI.text(t[0], t[1], t[2], 146)
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(w)
		g.add_child(b)


# ------------------------------------------------------------------ Pan Antoni, and Pani Bronia
func talk(who: String) -> void:
	var life: Node = town.life
	if who == "antoni":
		if not growing():
			life.today["antoni"] = 1
			town.hud.say("Pan Antoni", ["Everything's asleep under the snow. Come in March, and your plot will be waiting for you.", "Wszystko śpi. Przyjdź w marcu, działka będzie na ciebie czekać."])
		else:
			town.hud.how("garden", func() -> void: town.hud.say("Pan Antoni", ["This plot beside mine is yours! Go to an empty bed and press F: I've got seeds for everything. And don't forget the water.", "Działka obok mojej jest twoja! Podejdź do pustej grządki i naciśnij F: mam nasiona na wszystko. I nie zapomnij o wodzie."]))
			life.lead([["Your plot", "Twoja działka"], _y(AT + Vector2(0, 3.0))])
		return
	var l: Array = Data.LIST.keys().filter(func(id: String) -> bool: return int(crops().get(id, 0)) > 0)
	if l.is_empty():
		town.hud.say("Pani Bronia", ["Vegetables, fresh vegetables! If you grow anything on the allotments by the Strzecha, bring it to me: I pay well.", "Warzywa, świeże warzywa! Jeśli coś ci urośnie na działkach koło Strzechy, przynieś do mnie. Dobrze płacę."])
		return
	var ways: Array = []
	for id: String in l.slice(0, 4):
		var n: Array = Data.LIST[id]["name"]
		ways.append(["%s: %d zł" % [n[0], price(id)], "%s: %d zł" % [n[1], price(id)], sell.bind(id)])
	town.hud.ask(["Pani Bronia", "Pani Bronia"], ["From your own plot? Let me see... Lovely! One crate of which?", "Z własnej działki? Pokaż... Cudne! Skrzynkę czego?"], ways)


func price(id: String) -> int:
	var n := int(town.life.today.get("crop_" + id, 0))
	return maxi(2, roundi(float(Data.LIST[id]["pays"]) * [1.0, 0.8, 0.6, 0.4][mini(n, 3)]))


func sell(id: String) -> void:
	var life: Node = town.life
	if int(crops().get(id, 0)) <= 0:
		return
	var got := price(id)
	crops()[id] = int(crops()[id]) - 1
	life.today["crop_" + id] = int(life.today.get("crop_" + id, 0)) + 1
	life.money += got
	life.save()
	Sfx.near("coin")
	town.hud.tell("+ %d zł. People love what's grown round the corner!" % got, "+ %d zł. Ludzie lubią to, co urosło tuż obok!" % got)
