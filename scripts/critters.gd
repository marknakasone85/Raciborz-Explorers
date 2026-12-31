extends Node3D
## The town's own animals (/root/Town/Critters; asked): pigeons on the Rynek, ducks on the pond in Park Roth, squirrels, a heron by the Oder, a stork in the meadows; hedgehogs after dark, for whom you build little houses with
## Pani Lila; and every day two strays who need somebody to bring them to Pani Magda from the animal shelter. Also what you've seen, for the spotter's book.
##   offer(p), use(arg), talk(who); spotted(kind)

const Kit := preload("res://scripts/kit.gd")
const Animal := preload("res://scripts/animal.gd")
const Animals := preload("res://scripts/data/animals.gd")
const Words := preload("res://scripts/data/words.gd")
const PIGEONS := Vector2(16.0, 24.0)
const POND := Vector2(-212.0, 775.0)
const GRAIN := [Vector2(12.5, 29.5), Vector2(-181.5, 771.0)]          # boxes of grain
## Quiet corners for a hedgehog's house, in Park Roth
const CORNERS := [Vector2(-158.0, 760.0), Vector2(-150.0, 748.0), Vector2(-176.0, 788.0)]
const STICKS := 5
const LEAVES := 3
## Where strays turn up: [x, z, near what]
const STRAYS := [[-141.0, 26.0, ["in ul. Długa", "na ulicy Długiej"]], [-207.0, -123.0, ["by the museum", "koło muzeum"]], [44.0, 318.0, ["by the prison tower", "koło Baszty Więziennej"]], [20.0, 96.0, ["by the parish church", "koło fary"]], [399.0, 250.0, ["by the station", "koło dworca"]],
	[160.0, -238.0, ["by the Zamkowy bridge", "koło mostu Zamkowego"]], [-160.0, 738.0, ["in Park Roth", "w Parku Roth"]], [30.0, -48.0, ["behind St James's", "za kościołem św. Jakuba"]]]
## The old hospital in ul. Bema (asked: it stands empty, and stray cats live there): they trust you after two meals, one bowl at a time; then they come along to Pani Magda
const CATS := [Vector2(-47.0, 627.0), Vector2(-49.5, 637.0), Vector2(-58.0, 647.0), Vector2(-66.0, 659.0), Vector2(-46.0, 643.0)]
var colony: Array = []                 # [cat, number]
var town: Node3D
var beasts: Array[Node3D] = []
var strays: Array = []                 # [animal, number today, where]
var friend: Node3D                     # the stray who's with you
var hogs: Array[Node3D] = []
var bits: Array = []                   # [stick or leaf, where, node]
var _day := -1
var _look := {}                        # kind -> how long you've been looking at one
var _t := 0.0
var _houses: Array[Node3D] = []


func _put(kind: String, n: int, p: Vector2, roam: float) -> Node3D:
	var a := Animal.new()
	a.setup(kind, n)
	a.town = town
	add_child(a)
	a.global_position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
	a.home = a.global_position
	a.roam = roam
	a.rotation.y = n * 2.1
	beasts.append(a)
	return a


func build() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 12
	if town.map == "centre":
		for i in 13:
			_put("pigeon", i, PIGEONS + Vector2(cos(i * 2.4), sin(i * 2.4)) * (1.0 + 0.45 * i), 6.0)
		for i in 9:
			var d := _put("mallard", i, POND + Vector2(cos(i * 2.4), sin(i * 2.4)) * (2.0 + i), 12.0)
			d.water = 4.58
		for i in 3:
			_put("squirrel", i, Vector2(-150 + i * 12, 760 + i * 16), 9.0)
		var h := _shore(Vector2(150, -290))
		if h != Vector2.INF:
			_put("heron", 0, h, 2.5)
		for q: Vector2 in GRAIN:
			_grain_box(q)
		for i in 26:                                               # sticks and leaves under the trees
			var p := Vector2(r.randf_range(-184, -118), r.randf_range(736, 812))
			if _free(p):
				_bit("stick" if i % 5 < 3 else "leaf", p, r.randf() * TAU)
	elif town.map == "south":                                       # Tworków: swans and ducks on both ponds, squirrels in the lindens, hares in the fields
		for i in 9:
			var w := _put("swan" if i % 4 == 0 else "mallard", i, Vector2(-420.0 - (i % 5) * 14.0, -34.0 + (i % 3) * 8.0) if i < 5 else Vector2(24.0 + (i % 4) * 7.0, -92.0 + (i % 2) * 8.0), 20.0)
			w.water = 3.0
		for i in 4:
			_put("squirrel", i, Vector2(-90.0 - i * 45.0, -44.0 - i * 5.0), 9.0)
		for i in 3:
			_put("hare", i, Vector2(160.0 + i * 24.0, 210.0 + i * 13.0), 14.0)
			_put("roe", i, Vector2(-190.0 + i * 7.0, 350.0 + i * 6.0), 12.0)
	elif town.map == "north":                                       # Łężczok: swans and ducks on the two big ponds, a heron at the edge, squirrels in the alley, roe deer in the clearings
		for i in 10:
			var w := _put("swan" if i % 5 < 2 else "mallard", i, Vector2(-250.0 - (i % 5) * 16.0, -20.0 + (i % 3) * 7.0) if i < 5 else Vector2(-290.0 - (i % 5) * 15.0, 150.0 + (i % 3) * 8.0), 24.0)
			w.water = 2.6
		for q: Vector2 in [Vector2(-206.0, -44.0), Vector2(-186.0, 160.0)]:
			var h := _bank(q, 2.6)
			if h != Vector2.INF:
				_put("heron", int(q.y), h, 2.5)
		for i in 4:
			_put("squirrel", i, Vector2(-60.0 - i * 60.0, 60.0 - i * 3.0), 9.0)
		for i in 3:
			_put("roe", i, Vector2(396.0 + i * 7.0, -196.0 + i * 6.0), 12.0)
			_put("hare", i, Vector2(110.0 + i * 24.0, 350.0 + i * 13.0), 14.0)
	else:
		for i in 5:
			_put("squirrel", i, Vector2(452 + i * 9, -1650 - i * 11), 10.0)
		var m := _meadow(Vector2(-155, -1141))
		if m != Vector2.INF:
			_put("stork", 0, m, 8.0)
			_put("stork", 1, m + Vector2(4, 3), 8.0)
		for i in 7:                                                 # behind the great dam: swans and ducks on the lakes, a beaver on the shore, meadows full of hares, lapwings and roe deer
			var w := _put("swan" if i < 4 else "mallard", i, Vector2(-560 + (i % 4) * 9 - 14, 1836 + i * 7), 26.0)
			w.water = 4.32
		for i in 2:
			var b := _bank(Vector2(-560 + i * 40, 1800), 4.32)
			if b != Vector2.INF:
				_put("beaver", i, b, 4.0)
		for i in 6:
			_put("lapwing", i, Vector2(-590 + i * 13, 1628 + 9 * sin(i * 2.0)), 9.0)
		for i in 3:
			_put("roe", i, Vector2(-700 + i * 9, 1650 + i * 7), 16.0)
			_put("hare", i, Vector2(-480 - i * 34, 1612 + i * 8), 14.0)
		if town.bison:
			town.bison.herd_in(self)


## Somewhere in the park you can get to: not by a wall, nor in the pond, nor behind the concert shell, nor on the playground
func _free(p: Vector2) -> bool:
	if town.playground and Rect2(town.playground.AT - town.playground.HALF, town.playground.HALF * 2.0).grow(2.5).has_point(p):
		return false
	for q: Vector2 in [Vector2.ZERO, Vector2(1.3, 0), Vector2(-1.3, 0), Vector2(0, 1.3), Vector2(0, -1.3)]:
		if town.pixel(3, p.x + q.x, p.y + q.y).r > 0.02:
			return false
	var shell: Array = town._shell_place()
	return town.height(p.x, p.y) > 5.2 and p.distance_to(Vector2(shell[0], shell[1])) > 8.0


## A place on the bank, just above the water
func _shore(from: Vector2) -> Vector2:
	for r in range(0, 90, 3):
		for i in 24:
			var p := from + Vector2.from_angle(TAU * i / 24.0) * r
			var h: float = town.height(p.x, p.y)
			if h > town.river + 0.10 and h < town.river + 0.9 and town.pixel(3, p.x, p.y).r < 0.02:
				return p
	return Vector2.INF


func _bank(from: Vector2, level: float) -> Vector2:
	for r in range(0, 120, 4):
		for i in 24:
			var p := from + Vector2.from_angle(TAU * i / 24.0) * r
			var h: float = town.height(p.x, p.y)
			if h > level + 0.10 and h < level + 0.8:
				return p
	return Vector2.INF


func _meadow(from: Vector2) -> Vector2:
	for r in range(60, 420, 12):
		for i in 24:
			var p := from + Vector2.from_angle(TAU * i / 24.0) * r
			var a: Color = town.pixel(0, p.x, p.y)
			var b: Color = town.pixel(1, p.x, p.y)
			if b.b < 0.05 and a.r + a.g + a.b < 0.05 and b.r < 0.05 and town.pixel(3, p.x, p.y).r < 0.02 and town.height(p.x, p.y) > town.river + 1.5:
				return p
	return Vector2.INF


func _grain_box(p: Vector2) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
	var k := Kit.new()
	k.box(Vector3.ZERO, Vector3(0.09, 0.85, 0.09), Color(0.36, 0.25, 0.16), Kit.WOOD, 0.01)
	k.box(Vector3(0, 0.80, 0), Vector3(0.46, 0.34, 0.34), Color(0.28, 0.44, 0.30), Kit.PAINT, 0.02)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.25), Vector3(0, 1.15, 0))
	k.box(Vector3.ZERO, Vector3(0.54, 0.03, 0.44), Color(0.36, 0.25, 0.16), Kit.WOOD, 0.01)
	k.at_ = Transform3D()
	k.put(n)
	for f: float in [0.0, PI]:
		var l := Label3D.new()
		l.text = "ZIARNO\ndla ptaków\n1 zł"
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 64
		l.pixel_size = 0.0011
		l.modulate = Color(0.98, 0.95, 0.85)
		l.outline_size = 0
		l.position = Vector3(0, 0.975, 0.176).rotated(Vector3.UP, f)
		l.rotation.y = f
		n.add_child(l)
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var y := CylinderShape3D.new()
	y.radius = 0.26
	y.height = 1.3
	c.shape = y
	c.position.y = 0.65
	b.add_child(c)
	n.add_child(b)


func _bit(what: String, p: Vector2, turn: float) -> void:
	var k := Kit.new()
	if what == "stick":
		for i in 3:
			var a := turn + i * 0.5
			var d := Vector3(cos(a), 0, sin(a)) * 0.34
			k.limb([-d + Vector3(0, 0.025 + i * 0.022, 0), Vector3(0.02, 0.045 + i * 0.022, 0.03), d + Vector3(0, 0.03 + i * 0.022, 0)], [0.012, 0.017, 0.008], Color(0.44, 0.31, 0.20), Kit.WOOD, 7)
	else:
		for i in 22:
			var a := i * 2.4
			var r := 0.055 * sqrt(float(i))
			k.at_ = Transform3D(Basis.from_euler(Vector3(sin(i) * 0.5, a, cos(i) * 0.5)), Vector3(cos(a) * r, 0.02 + 0.10 * (1.0 - r / 0.27) + 0.01 * (i % 3), sin(a) * r))
			k.ball(Vector3.ZERO, Vector3(0.055, 0.004, 0.036), [Color(0.74, 0.42, 0.14), Color(0.62, 0.30, 0.12), Color(0.80, 0.60, 0.20)][i % 3], Kit.SOFT, 8)
		k.at_ = Transform3D()
	var mi := MeshInstance3D.new()
	mi.mesh = k.mesh()
	mi.visibility_range_end = 45.0
	add_child(mi)
	mi.global_position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
	bits.append([what, mi.global_position, mi])


func _house(p: Vector2) -> void:
	var k := Kit.new()
	for i in 16:                                                   # leaning sticks round a hollow, leaves over them, a dark way in
		var a := TAU * i / 16.0
		if i in [11, 12, 13]:
			continue
		k.tube([Vector3(cos(a) * 0.42, 0, sin(a) * 0.36), Vector3(cos(a) * 0.06, 0.40 + 0.03 * (i % 3), sin(a) * 0.05)], [0.022, 0.014], Color(0.44, 0.31, 0.20).lightened(0.05 * (i % 3)), Kit.WOOD, 7)
	for i in 90:
		var a := i * 2.4
		var f := sqrt((i + 0.5) / 90.0)
		if absf(angle_difference(a, -PI * 0.5)) < 0.42 and f > 0.55:
			continue
		k.at_ = Transform3D(Basis.from_euler(Vector3(sin(i * 1.3) * 0.7, a, 0.9 * f)), Vector3(cos(a) * 0.40 * f, 0.43 - 0.36 * f * f, sin(a) * 0.35 * f))
		k.ball(Vector3.ZERO, Vector3(0.066, 0.005, 0.044), [Color(0.74, 0.42, 0.14), Color(0.62, 0.30, 0.12), Color(0.80, 0.60, 0.20), Color(0.50, 0.36, 0.16)][i % 4], Kit.SOFT, 8)
	k.at_ = Transform3D()
	k.ball(Vector3(0, 0.07, -0.20), Vector3(0.12, 0.11, 0.12), Color(0.06, 0.05, 0.04), Kit.CLOTH, 14)
	k.turn(Vector3(0.62, 0, -0.35), [[0.10, 0.0], [0.13, 0.015], [0.135, 0.035], [0.125, 0.035], [0.11, 0.018], [0.0001, 0.018]], Color(0.66, 0.36, 0.22), Kit.BAKED, 22)
	k.turn(Vector3(0.62, 0.028, -0.35), [[0.0001, 0.0], [0.122, 0.0]], Color(0.42, 0.58, 0.66), Kit.GLAZE, 22)
	var mi := MeshInstance3D.new()
	mi.mesh = k.mesh()
	add_child(mi)
	mi.global_position = Vector3(p.x, town.floor_at(p.x, p.y), p.y)
	_houses.append(mi)


# ------------------------------------------------------------------ every day, and when it gets dark
func new_day() -> void:
	var life: Node = town.life
	_day = life.day
	for s: Array in strays:
		if is_instance_valid(s[0]):
			beasts.erase(s[0])
			s[0].queue_free()
	strays.clear()
	friend = null
	_colony()
	for a in beasts:                                                # (storks are in Africa until April)
		if a.kind in ["stork", "lapwing"]:
			a.visible = life.is_open("storks" if a.kind == "stork" else "lapwings")
	if town.map != "centre":
		return
	var r := RandomNumberGenerator.new()
	r.seed = 500 + life.day * 31
	var first := r.randi() % STRAYS.size()
	for i in 2:
		if life.today.has("stray%d" % i):
			continue
		var q: Array = STRAYS[(first + i * 3 + 1) % STRAYS.size()]
		var a := _put("dog" if (life.day + i) % 2 == 0 else "cat", life.day + i * 3, Vector2(q[0], q[1]), 3.0)
		strays.append([a, i, q])
	while _houses.size() < int(life.told.get("hogs", 0)):
		_house(CORNERS[_houses.size()])


func meals() -> Dictionary:
	if not town.life.told.get("cats") is Dictionary:
		town.life.told["cats"] = {}
	return town.life.told["cats"]


func saved_cats() -> int:
	return meals().values().filter(func(n: Variant) -> bool: return int(n) >= 9).size()


func _colony() -> void:
	for c: Array in colony:
		if is_instance_valid(c[0]):
			beasts.erase(c[0])
			c[0].queue_free()
	colony.clear()
	if town.map != "centre":
		return
	for i in CATS.size():
		if int(meals().get(str(i), 0)) < 9:
			var a := _put("cat", i, CATS[i], 3.5)
			a.set_meta("cat", i)
			colony.append([a, i])


func _night() -> void:
	var dark: bool = (town.life.sun_minute() >= 1195.0 or town.life.minute < 400.0) and town.life.is_open("hedgehogs")
	if dark and hogs.is_empty() and town.map == "centre":
		for i in 3:
			hogs.append(_put("hedgehog", i, CORNERS[i] + Vector2(1.4, 1.2), 5.0))
	elif not dark and not hogs.is_empty():
		for h in hogs:
			beasts.erase(h)
			h.queue_free()
		hogs.clear()


# ------------------------------------------------------------------ what F does
func offer(p: Vector3) -> Array:
	var q := Vector2(p.x, p.z)
	var pocket: Dictionary = town.life.pocket
	for s: Array in strays:
		if s[0] != friend and s[0].global_position.distance_to(p) < 2.7:
			var dog: bool = s[0].kind == "dog"
			if int(pocket.get("kibble", 0)) > 0 and friend == null:
				return ["critters:stray", "Give the %s something to eat" % ("dog" if dog else "cat"), "Daj %s coś do jedzenia" % ("psu" if dog else "kotu")]
			if friend == null:
				return ["critters:hungry", "Look at the %s" % ("dog" if dog else "cat"), "Przyjrzyj się %s" % ("psu" if dog else "kotu")]
	for c: Array in colony:
		if c[0] != friend and friend == null and c[0].global_position.distance_to(p) < 2.7:
			if int(pocket.get("catfood", 0)) > 0:
				return ["critters:feedcat", "Give the cat something to eat", "Daj kotu coś do jedzenia"]
			return ["critters:hungrycat", "Look at the cat", "Przyjrzyj się kotu"]
	for b: Vector2 in GRAIN if town.map == "centre" else []:
		if q.distance_to(b) < 1.8:
			return ["critters:grain", "Grain for the birds (1 zł)", "Ziarno dla ptaków (1 zł)"]
	if int(pocket.get("grain", 0)) > 0 and _flock(p) != "":
		return ["critters:throw", "Throw some grain", "Rzuć ziarno"]
	var built := int(town.life.told.get("hogs", 0))
	if town.map == "centre" and built < CORNERS.size() and q.distance_to(CORNERS[built]) < 2.6 and _enough():
		return ["critters:house", "Build a house for the hedgehog", "Zbuduj domek dla jeża"]
	for b: Array in bits:
		if is_instance_valid(b[2]) and Vector2(b[1].x, b[1].z).distance_to(q) < 1.5 and town.life.told.has("lila") and built < CORNERS.size():
			return ["critters:bit", "Pick up the sticks" if b[0] == "stick" else "Gather the leaves", "Podnieś patyki" if b[0] == "stick" else "Zbierz liście"]
	return []


func _enough() -> bool:
	return int(town.life.pocket.get("stick", 0)) >= STICKS and int(town.life.pocket.get("leaf", 0)) >= LEAVES


func _flock(p: Vector3) -> String:
	for a in beasts:
		if a.kind in ["pigeon", "mallard"] and a.global_position.distance_to(p) < (9.0 if a.kind == "pigeon" else 26.0):
			return a.kind
	return ""


func use(what: String) -> void:
	var life: Node = town.life
	var w: CharacterBody3D = town.walker
	var p := w.global_position
	match what:
		"grain":
			if int(life.pocket.get("grain", 0)) >= 10:
				town.hud.tell("You've got plenty of grain already.", "Masz już dużo ziarna.")
			elif life.money < 1:
				town.hud.tell("It costs 1 zł.", "To kosztuje 1 zł.")
			else:
				life.money -= 1
				life.pocket["grain"] = int(life.pocket.get("grain", 0)) + 5
				Sfx.near("coin")
				life.save()
				town.hud.tell("Five handfuls of grain. Birds like it, and it's good for them. Bread isn't!", "Pięć garści ziarna. Ptaki je lubią i jest dla nich zdrowe. Chleb nie!")
		"throw":
			life.pocket["grain"] = int(life.pocket["grain"]) - 1
			life.save()
			w.hands.work("Give it", 1.0)
			get_tree().create_timer(1.0).timeout.connect(func() -> void: w.hands.work("", 0.0))
			var kind := _flock(p)
			var to := p - w.global_basis.z * 2.6
			if kind == "mallard":
				to = p.move_toward(Vector3(POND.x, p.y, POND.y), maxf(2.0, Vector2(p.x - POND.x, p.z - POND.y).length() - 13.0))
			_seed(to)
			Sfx.near("step_grass", -4.0)
			for a in beasts:
				if a.kind == kind and a.global_position.distance_to(p) < 34.0:
					a.come(a._inside(to + Vector3(randf_range(-1.3, 1.3), 0, randf_range(-1.3, 1.3))))
					a.fed += 1
					get_tree().create_timer(randf_range(1.6, 3.2)).timeout.connect(func() -> void:
						if is_instance_valid(a):
							a.eat(5.0))
		"stray":
			for s: Array in strays:
				if s[0] != friend and s[0].global_position.distance_to(p) < 3.0:
					friend = s[0]
					life.pocket["kibble"] = int(life.pocket["kibble"]) - 1
					life.save()
					friend.eat(2.2)
					w.hands.work("Give it", 1.4)
					get_tree().create_timer(1.4).timeout.connect(func() -> void: w.hands.work("", 0.0))
					get_tree().create_timer(2.3).timeout.connect(func() -> void:
						if is_instance_valid(friend):
							friend.follow(w))
					Sfx.at("dog" if friend.kind == "dog" else "purr", friend.global_position)
					town.hud.tell("It trusts you! It'll come with you now. Take it to Pani Magda.", "Zaufał ci! Teraz pójdzie za tobą. Zaprowadź go do pani Magdy.")
					life.lead([["Pani Magda", "Pani Magda"], life.folk["magda"].global_position])
					return
		"feedcat":
			for c: Array in colony:
				if c[0].global_position.distance_to(p) < 3.0:
					life.pocket["catfood"] = int(life.pocket["catfood"]) - 1
					var n := int(meals().get(str(c[1]), 0)) + 1
					meals()[str(c[1])] = n
					life.save()
					var cat: Node3D = c[0]
					cat.eat(3.0)
					w.hands.work("Give it", 1.4)
					get_tree().create_timer(1.4).timeout.connect(func() -> void: w.hands.work("", 0.0))
					Sfx.at("meow" if Sfx.has("meow") else "purr", cat.global_position)
					if n < 2:
						town.hud.tell("It eats, but it's still afraid. One more meal, and it'll trust you.", "Je, ale jeszcze się boi. Jeszcze jeden posiłek i ci zaufa.")
					else:
						friend = cat
						get_tree().create_timer(3.1).timeout.connect(func() -> void:
							if is_instance_valid(cat) and friend == cat:
								cat.follow(w))
						town.hud.tell("It rubs against your leg! Take it to Pani Magda from the shelter.", "Ociera się o twoją nogę! Zaprowadź go do pani Magdy ze schroniska.")
						life.lead([["Pani Magda", "Pani Magda"], life.folk["magda"].global_position])
					return
		"hungrycat":
			town.hud.tell("Thin, and shy. They sell cat food in the food shop on the Rynek.", "Chudy i nieśmiały. Karmę dla kotów kupisz w delikatesach przy Rynku.")
			life.lead([["The food shop", "Delikatesy"], life.shop_at("deli")])
		"hungry":
			town.hud.tell("Hungry, and all alone. Pani Magda from the shelter has food for it. She's near the bus stop by the Rynek.", "Głodny i całkiem sam. Pani Magda ze schroniska ma dla niego karmę. Stoi niedaleko przystanku przy Rynku.")
			life.lead([["Pani Magda", "Pani Magda"], life.folk["magda"].global_position])
		"bit":
			for b: Array in bits:
				if is_instance_valid(b[2]) and Vector2(b[1].x, b[1].z).distance_to(Vector2(p.x, p.z)) < 1.8:
					life.pocket[b[0]] = int(life.pocket.get(b[0], 0)) + 1
					b[2].queue_free()
					bits.erase(b)
					Sfx.near("step_grass")
					life.save()
					var built := int(life.told.get("hogs", 0))
					if _enough() and built < CORNERS.size():
						town.hud.tell("That's enough! Now to a quiet corner.", "Wystarczy! Teraz do cichego kąta.")
						life.lead([["A quiet corner", "Cichy kąt"], Vector3(CORNERS[built].x, town.floor_at(CORNERS[built].x, CORNERS[built].y), CORNERS[built].y)])
					return
		"house":
			var built := int(life.told.get("hogs", 0))
			life.pocket["stick"] = 0
			life.pocket["leaf"] = 0
			w.hands.work("Put it on the shelf", 2.0)
			get_tree().create_timer(2.0).timeout.connect(func() -> void: w.hands.work("", 0.0))
			life.told["hogs"] = built + 1
			_house(CORNERS[built])
			for i in 9:                                              # and there's more lying about
				var q := Vector2(randf_range(-184, -118), randf_range(736, 812))
				if _free(q):
					_bit("stick" if i % 5 < 3 else "leaf", q, randf() * TAU)
			life.lead([])
			var got: int = life.won("lila", built + 1, [6, 8, 10][built])
			Sfx.near("clap")
			town.hud.say("Pani Lila", [["A dry little house, and a dish of water. Come back after dark: somebody will have moved in!", "Suchy domek i miseczka z wodą. Wróć po zmroku: ktoś tu zamieszka!"], ["Another one! The hedgehogs are telling each other about you.", "Kolejny! Jeże już sobie o tobie opowiadają."], ["Three houses for three hedgehogs. They'll sleep through the winter in there.", "Trzy domki dla trzech jeży. Prześpią w nich całą zimę."]][built], got)


func _seed(at_: Vector3) -> void:
	var c := CPUParticles3D.new()
	c.amount = 26
	c.lifetime = 1.1
	c.one_shot = true
	c.explosiveness = 1.0
	c.direction = Vector3.UP
	c.spread = 70.0
	c.initial_velocity_min = 0.8
	c.initial_velocity_max = 2.2
	var m := SphereMesh.new()
	m.radius = 0.012
	m.height = 0.024
	m.radial_segments = 6
	m.rings = 3
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(0.90, 0.74, 0.36)
	m.material = mt
	c.mesh = m
	add_child(c)
	c.global_position = Vector3(at_.x, maxf(town.floor_at(at_.x, at_.z), 4.58 if town.map == "centre" and at_.z > 700.0 else -99.0) + 0.5, at_.z)
	c.emitting = true
	get_tree().create_timer(2.0).timeout.connect(c.queue_free)


# ------------------------------------------------------------------ the two who look after them
func talk(who: String) -> void:
	var life: Node = town.life
	var id := "hedgehogs" if who == "lila" else ("cats" if who == "wanda" else "strays")
	if (who != "lila" or life.is_open("hedgehogs")) and not life.told.has("how_" + id) and not life.told.has("how_all") and friend == null:
		town.hud.how(id, talk.bind(who))
		return
	if who == "wanda":
		var c := saved_cats()
		if c >= CATS.size():
			town.hud.say("Pani Wanda", ["All five have a home now. I miss them a little! But that's how it should be.", "Cała piątka ma już dom. Trochę za nimi tęsknię! Ale tak jest dobrze."])
			return
		town.hud.say("Pani Wanda", ["The old hospital has stood empty for years, but cats live here. %d are still waiting. Buy cat food in the food shop on the Rynek, go up to them slowly, and never go into the building: it's falling down." % (CATS.size() - c), "Stary szpital od lat stoi pusty, ale mieszkają tu koty. Czeka ich jeszcze: %d. Kup karmę w delikatesach przy Rynku, podchodź powoli i nigdy nie wchodź do budynku, bo się sypie." % (CATS.size() - c)])
		if int(life.pocket.get("catfood", 0)) == 0:
			life.lead([["The food shop", "Delikatesy"], life.shop_at("deli")])
		return
	if who == "lila" and not town.life.is_open("hedgehogs"):
		town.hud.say("Pani Lila", preload("res://scripts/data/year.gd").SAYS["hedgehogs"])
		return
	if who == "lila":
		var built := int(life.told.get("hogs", 0))
		life.told["lila"] = true
		life.save()
		if built >= CORNERS.size():
			town.hud.say("Pani Lila", ["All three houses are lived in. Come and look after dark, and be quiet as a mouse.", "Wszystkie trzy domki mają lokatorów. Przyjdź po zmroku, cichutko jak myszka."])
		elif _enough():
			town.hud.say("Pani Lila", ["You've got everything! Build it in the quiet corner I showed you.", "Masz już wszystko! Zbuduj go w cichym kącie, który ci wskazałam."])
			life.lead([["A quiet corner", "Cichy kąt"], Vector3(CORNERS[built].x, town.floor_at(CORNERS[built].x, CORNERS[built].y), CORNERS[built].y)])
		else:
			town.hud.card(["A house for a hedgehog", "Domek dla jeża"], ["At night there are hedgehogs in this park, and they need somewhere dry to sleep. Gather %d bundles of sticks and %d heaps of leaves from under the trees. And remember: hedgehogs drink water, never milk!" % [STICKS, LEAVES],
				"Nocą w tym parku chodzą jeże. Potrzebują suchego miejsca do spania. Zbierz pod drzewami patyki (%d wiązek) i liście (%d kupki). I pamiętaj: jeże piją wodę, nigdy mleko!" % [STICKS, LEAVES]], "")
		return
	# Pani Magda
	if friend and friend.global_position.distance_to(life.folk["magda"].global_position) < 9.0:
		_rescued()
		return
	if not life.today.has("kibble"):
		life.today["kibble"] = 1
		life.pocket["kibble"] = maxi(int(life.pocket.get("kibble", 0)), 3)
		life.save()
	if strays.is_empty():
		town.hud.say("Pani Magda", ["No strays left today, thanks to you! In the shelter they're waiting for a home. Tomorrow I'll be here again.", "Dziś nikt już się nie błąka, dzięki tobie! W schronisku czekają teraz na dom. Jutro znów tu będę."])
		return
	var s: Array = strays[0]
	var dog: bool = s[0].kind == "dog"
	town.hud.say("Pani Magda", ["Here's some food. Somebody's seen a stray %s %s. Go up to it slowly, and bring it here: in the shelter it gets a warm bed and a doctor." % ["dog" if dog else "cat", s[2][2][0]],
		"Masz tu trochę karmy. Ktoś widział bezpańskiego %s %s. Podejdź powoli i przyprowadź go tutaj: w schronisku dostanie ciepłe posłanie i obejrzy go weterynarz." % ["psa" if dog else "kota", s[2][2][1]]])
	life.lead([["A stray %s" % ("dog" if dog else "cat"), "Bezpański %s" % ("pies" if dog else "kot")], s[0].global_position])


func _rescued() -> void:
	var life: Node = town.life
	for s: Array in strays.duplicate():
		if s[0] == friend:
			life.today["stray%d" % s[1]] = 1
			strays.erase(s)
	beasts.erase(friend)
	var dog: bool = friend.kind == "dog"
	if friend.has_meta("cat"):                                       # one from the old hospital
		var i: int = friend.get_meta("cat")
		colony = colony.filter(func(c: Array) -> bool: return c[1] != i)
		meals()[str(i)] = 9
		friend.queue_free()
		friend = null
		life.lead([])
		var c := saved_cats()
		var paid: int = life.won("wanda", 3 if c >= CATS.size() else (2 if c >= 3 else 1), 10)
		Sfx.near("clap")
		town.hud.say("Pani Magda", ["From the old hospital? You've been patient! A doctor will look at it, and then it gets a warm home. Cats from there: %d of %d." % [c, CATS.size()], "Ze starego szpitala? Brawo za cierpliwość! Obejrzy go lekarz, a potem znajdzie ciepły dom. Koty stamtąd: %d z %d." % [c, CATS.size()]], paid)
		return
	friend.queue_free()
	friend = null
	var n := int(life.told.get("rescued", 0)) + 1
	life.told["rescued"] = n
	life.lead([])
	var got: int = life.won("magda", 3 if n >= 6 else (2 if n >= 3 else 1), 8)
	Sfx.near("clap")
	town.hud.say("Pani Magda", ["What a good %s! It's safe now, and I'm sure it'll find a home. That's %d you've helped." % ["dog" if dog else "cat", n], "Jaki dobry %s! Jest już bezpieczny i na pewno znajdzie dom. Uratowane zwierzęta: %d." % ["piesek" if dog else "kotek", n]], got)
	if n >= 3 and not life.told.has("dog"):
		life.told["dog"] = true
		life.save()
		life._presents.append(["magda", "dog"])
		life._hand_over()


func status() -> String:
	var life: Node = town.life
	if friend:
		return Words.two("Somebody's following you!", "Ktoś idzie za tobą!")
	if life.told.has("lila") and int(life.told.get("hogs", 0)) < CORNERS.size() and (int(life.pocket.get("stick", 0)) > 0 or int(life.pocket.get("leaf", 0)) > 0):
		return Words.two("Sticks: %d of %d     Leaves: %d of %d" % [life.pocket.get("stick", 0), STICKS, life.pocket.get("leaf", 0), LEAVES], "Patyki: %d z %d     Liście: %d z %d" % [life.pocket.get("stick", 0), STICKS, life.pocket.get("leaf", 0), LEAVES])
	return ""


# ------------------------------------------------------------------ all the time
func _process(dt: float) -> void:
	if town.life == null or town.walker == null:
		return
	if _day != town.life.day:
		new_day()
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.2
	_night()
	var w: CharacterBody3D = town.walker
	var p := w.global_position
	var quick: bool = w.pace() > 4.0
	for a in beasts:
		if a == friend:
			continue
		var d := a.global_position.distance_to(p)
		if quick and d < {"pigeon": 4.5, "heron": 16.0, "stork": 14.0, "squirrel": 8.0, "cat": 6.0, "dog": 5.0, "hedgehog": 2.0, "hare": 14.0, "roe": 22.0, "beaver": 12.0, "lapwing": 9.0}.get(a.kind, 0.0):
			a.flee(p)
	for c: Array in colony:
		if c[0] != friend and not quick and c[0].global_position.distance_to(p) < 7.0:
			c[0].calm = true
			if c[0].doing == "walk":
				c[0].doing = "stand"
		elif c[0] != friend:
			c[0].calm = false
	for s: Array in strays:                                        # a stray waits for somebody who comes slowly
		if s[0] != friend:
			var near_: bool = not quick and s[0].global_position.distance_to(p) < 7.0
			s[0].calm = near_
			if near_ and s[0].doing == "walk":
				s[0].doing = "stand"
	if friend and w.ride == "" and town.life.folk.has("magda") and friend.global_position.distance_to(town.life.folk["magda"].global_position) < 5.0 and p.distance_to(town.life.folk["magda"].global_position) < 5.0:
		_rescued()
	_spot(p)


## The spotter's book: whatever you look at for a second, near enough and quietly enough, is in it
func _spot(p: Vector3) -> void:
	var w: CharacterBody3D = town.walker
	if w.flying or town.hud.paused():
		return
	var seen := {}
	var all: Array = beasts.duplicate()
	if town.forest:
		all.append_array(town.forest.beasts)
	for a: Node3D in all:
		if town.life.seen.has(a.kind) or not is_instance_valid(a) or not a.visible:
			continue
		var q: Dictionary = Animals.LIST[a.kind]
		if a.global_position.distance_to(p) < float(q["near"]) and (w.cam.is_position_in_frustum(a.global_position + Vector3.UP * 0.15) or w.cam.is_position_in_frustum(a.global_position + Vector3.UP * float(town.Snaps.TALL.get(a.kind, 0.4)) * 0.9)) and not (q.get("shy", false) and w.pace() > 4.0):
			seen[a.kind] = true
	for k: String in seen:
		_look[k] = float(_look.get(k, 0.0)) + 0.2
		if _look[k] >= 1.0:
			spotted(k)
	for k: String in _look.keys():
		if not seen.has(k):
			_look.erase(k)


func spotted(k: String) -> void:
	var life: Node = town.life
	if life.seen.has(k):
		return
	life.seen[k] = life.day
	life.money += 2
	_look.erase(k)
	var n: int = life.seen.size()
	Sfx.near("coin")
	var q: Dictionary = Animals.LIST[k]
	town.hud.tell("In your animal book: %s!  +2 zł" % (q["name"][0] as String).to_lower(), "Do atlasu zwierząt: %s!  +2 zł" % (q["name"][1] as String).to_lower())
	life._star("book", 3 if n >= Animals.LIST.size() else (2 if n >= 10 else (1 if n >= 5 else 0)), false)
	life.save()
