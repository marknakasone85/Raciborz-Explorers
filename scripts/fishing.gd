extends Node3D
## Where you fish, and where the fish go (/root/Town/Fishing; asked). East: Pan Zenek's village shop by the Ulga canal at Obora, with a jetty. In town: a jetty on the Oder with Pan Gienek, and Pani Halina's fish stall on the Rynek. All made up but the water.
## True: under 14 you fish beside a grown-up who has a fishing card; that's why somebody's always there. The bucket: life.told["fish"] [[kind, cm]...]; the longest of each: told["fishes"]; fried ones: told["fried"], what the milk bar pays.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Fish := preload("res://scripts/data/fish.gd")
const UI := preload("res://scripts/ui.gd")
const STOP := ["Kanał Ulga", -246.0, -1217.0, 0.0]
## [from, to, which water]
const JETTY := {"east": [Vector2(-399.5, -1200.0), Vector2(-415.0, -1200.0), "canal"], "centre": [Vector2(104.0, -291.0), Vector2(104.0, -304.5), "oder"]}
const SHOP := Vector2(-371.0, -1198.0)
const STALL := Vector2(27.5, -13.0)
const WIDE := 2.4
const FULL := 5
var town: Node3D
var blocks: Array = []
var deck := 0.0


static func prepare(t: Node3D) -> void:
	var j: Array = JETTY[t.map]
	var near_ := func(q: Array) -> bool: return Geometry2D.get_closest_point_to_segment(Vector2(q[0], q[1]), j[0], j[1]).distance_to(Vector2(q[0], q[1])) > 6.0 and (t.map != "east" or Vector2(q[0], q[1]).distance_to(SHOP) > 7.0)
	for what: String in ["trees", "cars", "lamps"]:
		if t.head.get(what) is Array:
			t.head[what] = (t.head[what] as Array).filter(near_)


func _g(p: Vector2) -> Vector3:
	return Vector3(p.x, town.height(p.x, p.y), p.y)


func _solid(boxes: Array) -> void:
	var b := StaticBody3D.new()
	for q: Array in boxes:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		b.add_child(c)
	add_child(b)


func _text(s: String, p: Vector3, turn: float, px: float, col := Color.WHITE) -> void:
	var l := Label3D.new()
	l.text = s
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = p
	l.rotation.y = turn
	l.double_sided = false
	l.visibility_range_end = 60.0
	add_child(l)


func build() -> void:
	var k := Kit.new()
	var boxes: Array = []
	var j: Array = JETTY[town.map]
	var a: Vector2 = j[0]
	var b: Vector2 = j[1]
	var d := (b - a).normalized()
	var side := Vector2(-d.y, d.x)
	var long := a.distance_to(b)
	deck = maxf(town.river + 0.55, town.height(a.x, a.y) + 0.12)
	var wood := Color(0.56, 0.42, 0.28)
	var turn := atan2(-d.y, d.x)
	for i in int(long / 0.24):
		var p := a + d * (0.12 + i * 0.24)
		k.at_ = Transform3D(Basis(Vector3.UP, turn), Vector3(p.x, deck - 0.05, p.y))
		k.box(Vector3.ZERO, Vector3(0.225, 0.05, WIDE), wood.darkened(0.05 * float(absi(hash(i)) % 4)), Kit.WOOD, 0.006)
	k.at_ = Transform3D()
	var n := int(long / 2.6)
	for s: float in [-1.0, 1.0]:
		var rope: Array = []
		for i in n + 1:
			var p := a + d * (long * i / n) + side * s * (WIDE * 0.5 - 0.08)
			k.tube([Vector3(p.x, town.river - 3.0, p.y), Vector3(p.x, deck + 0.95, p.y)], 0.075, wood.darkened(0.25), Kit.WOOD, 9)
			rope.append(Vector3(p.x, deck + 0.85, p.y))
			if i < n:
				var m := p + d * (long * 0.5 / n)
				rope.append(Vector3(m.x, deck + 0.70, m.y))
		k.tube(rope, 0.022, Color(0.80, 0.70, 0.50), Kit.CLOTH, 7)
	k.put(self)
	var mid := (a + b) * 0.5
	var flat_ := Vector3(absf(d.x) * long + absf(d.y) * WIDE, 0.3, absf(d.y) * long + absf(d.x) * WIDE)
	boxes.append([Vector3(mid.x, deck - 0.15, mid.y), flat_])
	for s: float in [-1.0, 1.0]:
		var m := mid + side * s * WIDE * 0.5
		boxes.append([Vector3(m.x, deck + 0.6, m.y), Vector3(absf(d.x) * long + 0.1, 1.4, absf(d.y) * long + 0.1)])
	boxes.append([Vector3(b.x, deck + 0.6, b.y), Vector3(absf(d.x) * 0.1 + absf(d.y) * WIDE, 1.4, absf(d.y) * 0.1 + absf(d.x) * WIDE)])
	if town.map == "east":
		_shop(boxes)
		for i in 3:                                               # (round the shelter at the stop)
			blocks.append([STOP[1] - 1.6 + i * 1.6, STOP[2] - 0.6, 0.6])
	else:
		_stall(boxes)
	var end := b - d * 1.0                                      # a bucket, a folding chair, a sign that says where you are
	k = Kit.new()
	var e := Vector3(end.x, deck, end.y) + Vector3(side.x, 0, side.y) * 0.75
	k.turn(e, [[0.13, 0.0], [0.17, 0.28], [0.175, 0.29], [0.16, 0.28], [0.12, 0.02], [0.0001, 0.02]], Color(0.20, 0.46, 0.72), Kit.PAINT, 22)
	k.turn(e + Vector3.UP * 0.2, [[0.155, 0.0], [0.0001, 0.0]], Color(0.40, 0.58, 0.64), Kit.GLAZE, 20)
	var g := _g(a - d * 1.2 + side * 2.0)
	k.tube([g - Vector3.UP * 0.2, g + Vector3.UP * 1.9], 0.05, wood.darkened(0.2), Kit.WOOD, 8)
	var face := atan2(-d.x, -d.y)
	k.at_ = Transform3D(Basis(Vector3.UP, face), g + Vector3.UP * 1.25)
	k.box(Vector3(0, 0, 0.05), Vector3(1.15, 0.62, 0.04), Color(0.14, 0.36, 0.56), Kit.PAINT, 0.01)
	k.at_ = Transform3D()
	k.put(self)
	_text("ŁOWISKO\n%s" % ("Kanał Ulga" if j[2] == "canal" else "Odra"), g + Vector3(0, 1.56, 0) + Vector3(sin(face), 0, cos(face)) * 0.076, face, 0.0030)
	_solid(boxes)


## The village shop: a green wooden hut with a hatch, rods against the wall, buckets, a bench
func _shop(boxes: Array) -> void:
	var o := _g(SHOP)
	var k := Kit.new()
	var green := Color(0.26, 0.44, 0.32)
	var white := Color(0.92, 0.90, 0.84)
	for i in 15:                                                   # boards; open on the west side, over the counter
		var z := -1.96 + i * 0.28
		k.box(o + Vector3(1.5, -0.3, z), Vector3(0.07, 2.9, 0.27), green.darkened(0.04 * float(i % 3)), Kit.WOOD, 0.006)
		if absf(z) > 1.35:
			k.box(o + Vector3(-1.5, -0.3, z), Vector3(0.07, 2.9, 0.27), green.darkened(0.04 * float(i % 3)), Kit.WOOD, 0.006)
		else:
			k.box(o + Vector3(-1.5, -0.3, z), Vector3(0.07, 1.3, 0.27), green.darkened(0.04 * float(i % 3)), Kit.WOOD, 0.006)
			k.box(o + Vector3(-1.5, 2.15, z), Vector3(0.07, 0.45, 0.27), green.darkened(0.04 * float(i % 3)), Kit.WOOD, 0.006)
	for i in 11:
		for s: float in [-1.0, 1.0]:
			k.box(o + Vector3(-1.4 + i * 0.28, -0.3, s * 2.1), Vector3(0.27, 2.9, 0.07), green.darkened(0.04 * float(i % 3)), Kit.WOOD, 0.006)
	k.box(o + Vector3(0, 0.0, 0), Vector3(3.0, 0.05, 4.2), Color(0.50, 0.38, 0.25), Kit.WOOD, 0.01)
	k.box(o + Vector3(-1.62, 1.0, 0), Vector3(0.55, 0.06, 2.9), white, Kit.WOOD, 0.012)
	k.at_ = Transform3D(Basis(Vector3.BACK, 0.14), o + Vector3(-0.15, 2.72, 0))
	k.box(Vector3.ZERO, Vector3(4.3, 0.10, 4.9), Color(0.55, 0.22, 0.16), Kit.BAKED, 0.012)
	k.at_ = Transform3D()
	for i in 9:                                                    # an awning in stripes
		k.at_ = Transform3D(Basis(Vector3.BACK, 0.42), o + Vector3(-2.0, 2.00, -1.36 + i * 0.34))
		k.box(Vector3.ZERO, Vector3(1.1, 0.02, 0.34), Color(0.86, 0.24, 0.18) if i % 2 == 0 else white, Kit.CLOTH, 0.003)
	k.at_ = Transform3D()
	for i in 4:                                                    # shelves with tins, floats, reels
		k.box(o + Vector3(1.30, 0.9 + i * 0.38, 0), Vector3(0.28, 0.03, 3.6), Color(0.62, 0.48, 0.32), Kit.WOOD, 0.005)
		for q in 11:
			var c := Color.from_hsv(fposmod(q * 0.31 + i * 0.17, 1.0), 0.55, 0.80)
			if (q + i) % 3 == 0:
				k.ball(o + Vector3(1.26, 1.0 + i * 0.38, -1.6 + q * 0.32), Vector3.ONE * 0.06, c, Kit.GLAZE, 12)
			else:
				k.box(o + Vector3(1.26, 0.93 + i * 0.38, -1.6 + q * 0.32), Vector3(0.14, 0.16 + 0.05 * float(q % 2), 0.18), c, Kit.PAINT, 0.01)
	for i in 6:                                                    # rods against the wall outside
		var z := 1.45 + i * 0.10
		k.tube([o + Vector3(-1.75, 0, z), o + Vector3(-1.60, 1.4, z + 0.02), o + Vector3(-1.52, 2.9 + 0.1 * (i % 3), z + 0.04)], [0.018, 0.012, 0.004], [Color(0.20, 0.20, 0.24), Color(0.56, 0.20, 0.16), Color(0.24, 0.40, 0.30)][i % 3], Kit.GLAZE, 7)
		k.ball(o + Vector3(-1.78, 0.55, z), Vector3(0.05, 0.05, 0.035), Color(0.75, 0.76, 0.78), Kit.METAL, 10)
	for i in 3:
		k.turn(o + Vector3(-2.1, 0, -1.9 + i * 0.42), [[0.11, 0.0], [0.15, 0.26], [0.155, 0.27], [0.14, 0.26], [0.10, 0.02], [0.0001, 0.02]], [Color(0.86, 0.60, 0.16), Color(0.20, 0.46, 0.72), Color(0.76, 0.24, 0.20)][i], Kit.PAINT, 20)
	k.put(self)
	boxes.append([o + Vector3(0.0, 1.2, 0), Vector3(3.2, 3.2, 4.3)])
	boxes.append([o + Vector3(-1.75, 0.5, 0), Vector3(0.5, 1.1, 2.9)])
	for i in 3:
		blocks.append([SHOP.x - 0.6, SHOP.y - 1.6 + i * 1.6, 1.6])
	_text("SKLEP WIEJSKI  U ZENKA", o + Vector3(-1.56, 2.46, 0), -PI * 0.5, 0.0033, Color(1.0, 0.90, 0.60))


## Pani Halina's stall: a striped roof, fish on ice
func _stall(boxes: Array) -> void:
	var o := _g(STALL)
	var k := Kit.new()
	var white := Color(0.94, 0.95, 0.96)
	for x: float in [-1.25, 1.25]:
		for z: float in [-0.75, 0.75]:
			k.tube([o + Vector3(x, 0, z), o + Vector3(x, 2.35, z)], 0.03, Color(0.75, 0.77, 0.80), Kit.METAL, 9)
	for i in 10:
		k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.16), o + Vector3(-1.35 + i * 0.30, 2.40, 0))
		k.box(Vector3.ZERO, Vector3(0.30, 0.02, 2.2), Color(0.16, 0.44, 0.70) if i % 2 == 0 else white, Kit.CLOTH, 0.004)
		k.box(Vector3(0, -0.20, 1.09), Vector3(0.30, 0.22, 0.015), Color(0.16, 0.44, 0.70) if i % 2 == 0 else white, Kit.CLOTH, 0.004)
	k.at_ = Transform3D()
	k.box(o + Vector3(0, 0, 0.35), Vector3(2.4, 0.80, 0.8), Color(0.20, 0.46, 0.68), Kit.PAINT, 0.02)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.22), o + Vector3(0, 0.84, 0.38))
	k.box(Vector3.ZERO, Vector3(2.35, 0.10, 0.85), white, Kit.GLAZE, 0.02)
	var r := RandomNumberGenerator.new()
	r.seed = 3
	for i in 120:
		k.box(Vector3(r.randf_range(-1.12, 1.12), 0.095, r.randf_range(-0.37, 0.37)), Vector3.ONE * r.randf_range(0.03, 0.06), Color(0.86, 0.94, 1.0), Kit.GLAZE, 0.006)
	for i in 9:
		var kind: String = ["roach", "bream", "carp", "perch", "zander"][i % 5]
		var q: Dictionary = Fish.LIST[kind]
		var c := Vector3(-0.98 + i * 0.245, 0.16, 0.02 * float(i % 2))
		var h: float = 0.34 * float(q["tall"]) * 0.42
		k.limb([c + Vector3(0, 0, 0.17), c + Vector3(0, 0, 0.09), c, c + Vector3(0, 0, -0.10), c + Vector3(0, 0, -0.16)], [0.012, h * 0.85, h, h * 0.45, 0.012], Color(q["col"][0]).lerp(Color(q["col"][1]), 0.5), Kit.GLAZE, 12)
		k.box(c + Vector3(0, -0.01, -0.19), Vector3(0.07, 0.012, 0.06), Color(q["col"][2]), Kit.GLAZE, 0.003)
	k.at_ = Transform3D()
	k.box(o + Vector3(0.95, 0.80, -0.10), Vector3(0.32, 0.10, 0.26), Color(0.90, 0.90, 0.88), Kit.PAINT, 0.01)          # scales
	k.turn(o + Vector3(0.95, 0.92, -0.10), [[0.02, 0.0], [0.15, 0.03], [0.16, 0.035], [0.0001, 0.02]], Color(0.76, 0.78, 0.80), Kit.METAL, 20)
	k.put(self)
	_text("RYBY  PROSTO Z WODY", o + Vector3(0, 0.45, 0.76), 0.0, 0.0034)
	boxes.append([o + Vector3(0, 0.6, 0.35), Vector3(2.5, 1.2, 0.9)])
	for i in 3:
		blocks.append([STALL.x - 1.0 + i, STALL.y + 0.2, 0.8])


func floor_in(x: float, z: float) -> float:
	var j: Array = JETTY[town.map]
	var p := Vector2(x, z)
	var q := Geometry2D.get_closest_point_to_segment(p, j[0], j[1])
	var s := (p - q).abs()
	return deck if maxf(s.x, s.y) < WIDE * 0.5 and s.length() < WIDE * 0.5 + 0.02 and (p - (j[0] as Vector2)).dot((j[1] as Vector2) - (j[0] as Vector2)) >= -0.2 else -999.0


func doorway(y: float) -> Array:
	var j: Array = JETTY[town.map]
	var d: Vector2 = ((j[1] as Vector2) - (j[0] as Vector2)).normalized()
	var o: Vector2 = (j[0] as Vector2) - d * 1.6
	var i: Vector2 = (j[0] as Vector2) + d * 1.0
	return [Vector3(o.x, y, o.y), Vector3(i.x, y, i.y)]


func end() -> Vector3:
	var j: Array = JETTY[town.map]
	var p: Vector2 = (j[1] as Vector2).move_toward(j[0], 1.3)
	return Vector3(p.x, deck, p.y)


# ------------------------------------------------------------------ what's in the bucket
func bucket() -> Array:
	var l: Variant = town.life.told.get("fish", [])
	return (l as Array).filter(func(q: Variant) -> bool: return q is Array and q.size() == 2 and Fish.LIST.has(q[0])) if l is Array else []


func keep(kind: String, cm: int) -> bool:
	var b := bucket()
	if b.size() >= FULL:
		return false
	b.append([kind, cm])
	town.life.told["fish"] = b
	town.life.save()
	return true


func kinds() -> Dictionary:
	var d: Variant = town.life.told.get("fishes", {})
	return d if d is Dictionary else {}


## It's out of the water. True: the first of its kind
func caught(kind: String, cm: int) -> bool:
	var d := kinds()
	var new_ := not d.has(kind)
	d[kind] = maxi(int(d.get(kind, 0)), cm)
	town.life.told["fishes"] = d
	var n := d.size()
	town.life._star("zenek", 3 if n >= Fish.LIST.size() else (2 if n >= 5 else (1 if n >= 2 else 0)), false)
	town.life.save()
	return new_


## What Pani Halina will take today (asked: "if you catch too much fish the guy can't buy all of them"): four in all, and each more of the same kind is worth less. [which ones, how much]
const A_DAY := 4
func deal() -> Array:
	var today: Dictionary = town.life.today
	var left := A_DAY - int(today.get("fish_sold", 0))
	var n := {}
	var take: Array = []
	var pay := 0
	var b := bucket()
	b.sort_custom(func(x: Array, y: Array) -> bool: return Fish.worth(x[0], int(x[1])) > Fish.worth(y[0], int(y[1])))
	for q: Array in b:
		if take.size() >= left:
			break
		var had: int = int(today.get("fish_" + q[0], 0)) + int(n.get(q[0], 0))
		if had >= 3:
			continue
		n[q[0]] = int(n.get(q[0], 0)) + 1
		take.append(q)
		pay += ceili(Fish.worth(q[0], int(q[1])) * [1.0, 0.6, 0.3][had])
	return [take, pay]


func value() -> int:
	return bucket().reduce(func(a: int, q: Array) -> int: return a + Fish.worth(q[0], int(q[1])), 0)


# ------------------------------------------------------------------ what F does
func offer(p: Vector3) -> Array:
	if town.life == null:
		return []
	if p.distance_to(end()) < 2.6:
		return ["fish:go", "Fish here", "Łów ryby"]
	if town.flat and town.flat.inside(p) and not bucket().is_empty():
		var q: Vector3 = town.flat.to_local(p) - town.flat.at(0.0, 0.0, town.flat.deep - 1.0)
		if Vector2(q.x, q.z).length() < 1.4:
			return ["fish:fry", "Fry your fish", "Usmaż ryby"]
	return []


func use(what: String) -> void:
	var g: Node3D = town.gear
	match what:
		"go" when town.map == "centre" and not town.life.is_open("river"):
			town.hud.tell("Too cold and too slippery by the river now. In winter there's ice fishing with Pan Zenek on the canal.", "Nad rzeką jest teraz za zimno i za ślisko. Zimą łowi się spod lodu, z panem Zenkiem nad kanałem.")
		"go":
			if not g.owned("rod"):
				town.hud.tell("You need a fishing rod. Pan Zenek sells them in his shop by the Ulga canal.", "Potrzebna jest wędka. Sprzedaje je pan Zenek w sklepie nad Kanałem Ulga.")
			elif not g.with_me("rod"):
				town.hud.tell("Your rod's in the chest in your flat.", "Twoja wędka leży w skrzyni w mieszkaniu.")
			elif not g.with_me("box"):
				town.hud.tell("What will you put on the hook? You need the tackle box with the worms and the sweetcorn.", "Co założysz na haczyk? Potrzebne jest pudełko z robakami i kukurydzą.")
			else:
				town.hud.how("icefish" if town.map == "east" and town.life.is_open("ice") else "fish", _play)
		"fry":
			var v := value()
			var n := bucket().size()
			town.life.told["fish"] = []
			town.life.told["fried"] = int(town.life.told.get("fried", 0)) + ceili(v * 1.6)
			town.life.save()
			town.walker.hands.work("Put it on the shelf", 2.4)
			get_tree().create_timer(2.4).timeout.connect(func() -> void: town.walker.hands.work("", 0.0))
			Sfx.near("splash", -14.0)
			town.hud.card(["Golden and crisp!", "Złociste i chrupiące!"], ["You've fried %d fish in butter. It smells wonderful! Raw they were worth %d zł. In the milk bar Pani Bożenka will give you %d zł for them, because you've done the work of cooking." % [n, v, ceili(v * 1.6)],
				"Usmażone ryby: %d. Pachną cudownie! Surowe były warte %d zł. W barze mlecznym pani Bożenka zapłaci za nie %d zł, bo gotowanie to też praca." % [n, v, ceili(v * 1.6)]], "")


func _play() -> void:
	var g: Control = load("res://scripts/fish_game.gd").new()
	g.water = JETTY[town.map][2]
	g.ice = town.map == "east" and town.life.is_open("ice")
	town.hud.play(g, true)


## What the milk bar pays for what you've fried
func fried_today() -> int:                                          # she can't serve more than 25 zł of fish a day
	return mini(int(town.life.told.get("fried", 0)), 25 - int(town.life.today.get("fried_sold", 0)))


func sell_fried() -> int:
	var n := fried_today()
	town.life.told["fried"] = int(town.life.told.get("fried", 0)) - n
	town.life.today["fried_sold"] = int(town.life.today.get("fried_sold", 0)) + n
	town.life.money += n
	town.life.save()
	Sfx.near("coin")
	return n


func talk(who: String) -> void:
	var life: Node = town.life
	var book := func() -> void: town.hud.open("fishbook")
	match who:
		"zenek":
			life.today["zenek"] = 1
			town.hud.ask(["Pan Zenek", "Pan Zenek"], ["They're biting like mad today! Under fourteen you fish beside a grown-up with a fishing card. I've got one, so stay on my jetty.", "Biorą dziś jak szalone! Do czternastego roku życia łowi się przy dorosłym z kartą wędkarską. Ja mam kartę, więc trzymaj się mojego pomostu."],
				[["Look round the shop", "Zobacz, co jest w sklepie", func() -> void: town.hud.open("gearshop", "tackle")], ["My fish book: %d of %d" % [kinds().size(), Fish.LIST.size()], "Mój atlas ryb: %d z %d" % [kinds().size(), Fish.LIST.size()], book], ["How do I fish?", "Jak się łowi?", func() -> void: town.hud.how("fish", Callable(), true)]])
		"gienek":
			life.today["gienek"] = 1
			if not life.is_open("river"):
				town.hud.say("Pan Gienek", ["I only come to look at her in winter, the Oder. Nobody fishes from here now: it's too slippery. Pan Zenek cuts holes in the ice, over on the canal.", "Zimą tylko przychodzę popatrzeć na Odrę. Teraz nikt tu nie łowi, bo jest za ślisko. Pan Zenek wierci przeręble na kanale."])
				return
			town.hud.say("Pan Gienek", ["The Oder's deep here. Zander at the bottom, if you've a twister. And I once saw a catfish as long as my boat!", "Tu Odra jest głęboka. Przy dnie bierze sandacz, jeśli masz twistera. A raz widziałem suma długiego jak moja łódka!"])
		"halina":
			var v := value()
			if bucket().is_empty():
				town.hud.ask(["Pani Halina's fish stall", "Stragan rybny pani Haliny"], ["Fresh fish, fresh fish! If you catch any, bring them to me: I pay well.", "Świeże ryby, świeże ryby! Jak coś złowisz, przynieś do mnie. Dobrze płacę."], [["Where can I fish?", "Gdzie można łowić?", func() -> void:
					if life.is_open("river"):
						life.lead([["The jetty on the Oder", "Pomost nad Odrą"], end()])
					else:
						town.hud.say("Pani Halina", life.Year.SAYS["river"])], ["My fish book", "Mój atlas ryb", book]])
				return
			var d := deal()
			if (d[0] as Array).is_empty():
				town.hud.ask(["Pani Halina's fish stall", "Stragan rybny pani Haliny"], ["I've fish up to my ears today! Come back tomorrow, or bring me a kind I haven't got yet.", "Mam dziś ryb po uszy! Przyjdź jutro albo przynieś gatunek, którego jeszcze nie mam."], [["I'll fry them at home", "Usmażę je w domu", func() -> void: life.lead([["Your stove", "Twoja kuchenka"], town.flat.to_global(town.flat.at(0.0, 0.0, town.flat.deep - 1.3))])], ["My fish book", "Mój atlas ryb", book]])
				return
			var names := ", ".join((d[0] as Array).map(func(q: Array) -> String: return "%s %d cm" % [Words.pick(Fish.LIST[q[0]]["name"]), int(q[1])]))
			var some: bool = d[0].size() < bucket().size()
			town.hud.ask(["Pani Halina's fish stall", "Stragan rybny pani Haliny"], [("I can take these: " if some else "") + names, ("Wezmę te: " if some else "") + names], [["Sell: %d zł" % d[1], "Sprzedaj: %d zł" % d[1], func() -> void:
				var b := bucket()
				for q: Array in d[0]:
					b.remove_at(b.find_custom(func(z: Array) -> bool: return z[0] == q[0] and int(z[1]) == int(q[1])))
					life.today["fish_" + q[0]] = int(life.today.get("fish_" + q[0], 0)) + 1
				life.today["fish_sold"] = int(life.today.get("fish_sold", 0)) + d[0].size()
				life.told["fish"] = b
				life.money += int(d[1])
				Sfx.near("coin")
				life.save()
				town.hud.say("Pani Halina", ["What beauties! Different kinds are best, then everybody finds something.", "Ale piękne! Najlepiej różne gatunki, wtedy każdy coś dla siebie znajdzie."], int(d[1]))], ["I'll fry them at home", "Usmażę je w domu", func() -> void: life.lead([["Your stove", "Twoja kuchenka"], town.flat.to_global(town.flat.at(0.0, 0.0, town.flat.deep - 1.3))])], ["My fish book", "Mój atlas ryb", book]])


## The page with all of them (hud.gd "fishbook")
func page(hud: CanvasLayer) -> void:
	var d := kinds()
	var v: VBoxContainer = hud._sheet(Words.two("Your fish book: %d of %d" % [d.size(), Fish.LIST.size()], "Atlas ryb: %d z %d" % [d.size(), Fish.LIST.size()]), 1180)
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	for k: String in Fish.LIST:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UI.style(UI.SOFT, 16, 8.0))
		var c := UI.column(0)
		p.add_child(c)
		var pic := preload("res://scripts/fish_icon.gd").new()
		pic.kind = k
		pic.dark = not d.has(k)
		pic.custom_minimum_size = Vector2(200, 96)
		c.add_child(pic)
		for t: Array in [[Words.pick(Fish.LIST[k]["name"]) if d.has(k) else "?", 20, UI.INK], [Words.two("longest: %d cm" % int(d.get(k, 0)), "rekord: %d cm" % int(d.get(k, 0))) if d.has(k) else Words.two({"canal": "in the canal", "oder": "in the Oder"}[Fish.LIST[k]["in"][-1]], {"canal": "w kanale", "oder": "w Odrze"}[Fish.LIST[k]["in"][-1]]), 16, Color(UI.INK, 0.65)]]:
			var w := UI.text(t[0], t[1], t[2])
			w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(w)
		g.add_child(p)
	v.add_child(UI.text(Words.two("Stars for 2, 5 and all %d kinds." % Fish.LIST.size(), "Gwiazdki za 2, 5 i wszystkie %d gatunków." % Fish.LIST.size()), 20, Color(UI.INK, 0.7)))
