extends "res://scripts/builder.gd"
## The arboretum in the Obora wood, to play in (/root/Town/Forest, on the eastern map; asked): the petting zoo with Pani Ania, mushrooms and berries with Pani Hela, the maze against the clock with Pan Stefan.
## The pens, the machine and the place of everything are made up; what lives there and the 2 zł feed machine are as in the real one.
##   offer(p) -> what F does here; use(arg); talk(who)

const Kit := preload("res://scripts/kit.gd")
const Animal := preload("res://scripts/animal.gd")
const Animals := preload("res://scripts/data/animals.gd")
const Mushrooms := preload("res://scripts/data/mushrooms.gd")
const Mushroom := preload("res://scripts/mushroom.gd")
const Foods := preload("res://scripts/data/foods.gd")
const Food := preload("res://scripts/food.gd")
## A pen: [middle, half its size, which side its gate's on (0 east, 1 south, 2 west, 3 north; -1 none), who lives in it: [kind, how many]...]
const PENS := [
	[Vector2(424, -1642), Vector2(9.0, 7.0), 2, [["goat", 6], ["sheep", 4]]],
	[Vector2(444, -1646), Vector2(8.0, 10.0), -1, [["deer", 5]]],
	[Vector2(423, -1657), Vector2(9.0, 5.0), -1, [["pony", 2], ["donkey", 2]]],
]
const HUTCH := Vector2(409.5, -1650.5)
const MACHINE := Vector2(411.5, -1638.0)
const HELA := Vector2(452.0, -1672.0)
const STEFAN := Vector2(470.5, -1909.5)
const PATCHES := [["blueberries", Vector2(468, -1660), "Pick bilberries", "Nazbieraj jagód"], ["strawberries", Vector2(436, -1626), "Pick wild strawberries", "Nazbieraj poziomek"], ["hazelnuts", Vector2(400, -1613), "Pick hazelnuts", "Nazbieraj orzechów"]]
var beasts: Array[Node3D] = []
var runaways: Array[Node3D] = []       # the rabbits that have got out
var carried: Node3D
var task := ""                         # feed, rabbits; maze1, maze2, maze3
var count := 0
var clock := 0.0
var _within := 0.0                      # how long you've been between the hedges (right through means through, not round the outside)
var _told_round := false
var flags: Array = []                  # [where, the node, had]
var caps: Array = []                   # [kind, where, node]
var basket: Array = []                 # kinds of mushroom you've picked, to be shown to Pani Hela
var level := 1
var _day := -1
var _patch_nodes := {}


func build() -> void:
	_begin()
	for p: Array in PENS:
		_pen(p)
	_finish()
	_machine()
	_hutch()
	for p: Array in PENS:
		for q: Array in p[3]:
			for i in int(q[1]):
				_animal(q[0], i * 5 + (0 if q[0] != "deer" else i), p[0] + Vector2(cos(i * 2.4), sin(i * 2.4)) * (p[1] as Vector2) * 0.6, p[1] - Vector2.ONE * 0.8, p[0])
	for i in 4:
		_animal("rabbit", i, HUTCH + Vector2(-0.9 + i * 0.6, 0.9 + 0.3 * float(i % 2)), Vector2(1.3, 0.9), HUTCH + Vector2(0, 1.2))
	for i in 2:
		_animal("peacock", 3 + i * 7, Vector2(409 + i * 5, -1632.0), Vector2(8, 4), Vector2(412, -1631))


func _animal(kind: String, n: int, at_: Vector2, half: Vector2, mid: Vector2) -> Node3D:
	var a := Animal.new()
	a.setup(kind, n)
	a.town = town
	add_child(a)
	a.global_position = Vector3(at_.x, town.floor_at(at_.x, at_.y), at_.y)
	a.rotation.y = n * 1.9
	a.home = Vector3(mid.x, 0, mid.y)
	a.box = half
	a.roam = maxf(half.x, half.y)
	beasts.append(a)
	return a


## Posts and three rails, with a gap for a gate; you can't walk through the rails
func _pen(p: Array) -> void:
	var o: Vector2 = p[0]
	var h: Vector2 = p[1]
	var c := [o + Vector2(h.x, -h.y), o + h, o + Vector2(-h.x, h.y), o - h]          # going round: the east side first
	var body := StaticBody3D.new()
	for i in 4:
		var a: Vector2 = c[i]
		var b: Vector2 = c[(i + 1) % 4]
		var parts: Array = [[a, b]]
		if i == int(p[2]):
			var m := (a + b) * 0.5
			var d := (b - a).normalized() * 1.4
			parts = [[a, m - d], [m + d, b]]
		for q: Array in parts:
			var n := int(ceilf((q[0] as Vector2).distance_to(q[1]) / 2.4))
			for k in n + 1:
				var e: Vector2 = (q[0] as Vector2).lerp(q[1], float(k) / n)
				var g := ground(e.x, e.y)
				beam(g - Vector3.UP * 0.3, g + Vector3.UP * 1.18, 0.065, LOG)
				if k < n:
					var e2: Vector2 = (q[0] as Vector2).lerp(q[1], float(k + 1) / n)
					var g2 := ground(e2.x, e2.y)
					for y: float in [0.40, 0.75, 1.08]:
						beam(g + Vector3.UP * y, g2 + Vector3.UP * y, 0.042, LOG.lightened(0.08))
					var cs := CollisionShape3D.new()
					var bx := BoxShape3D.new()
					bx.size = Vector3(e.distance_to(e2), 2.2, 0.16)
					cs.shape = bx
					cs.transform = Transform3D(Basis(Vector3.UP, -(e2 - e).angle()), (g + g2) * 0.5 + Vector3.UP * 1.0)
					body.add_child(cs)
				for m2 in 4:                                       # (close together: no way between two of them)
					var b2 := e.lerp((q[0] as Vector2).lerp(q[1], minf(1.0, float(k + 1) / n)), m2 / 4.0)
					blocks.append([b2.x, b2.y, 0.15])
	add_child(body)


## The feed machine: 2 zł, and a handful drops into the tray
func _machine() -> void:
	var g := ground(MACHINE.x, MACHINE.y)
	var n := Node3D.new()
	add_child(n)
	n.global_position = g
	n.rotation.y = PI * 0.5
	var k := Kit.new()
	k.box(Vector3(0, 0, 0), Vector3(0.10, 0.85, 0.10), Color(0.35, 0.36, 0.38), Kit.METAL, 0.01)
	k.box(Vector3(0, 0, 0), Vector3(0.40, 0.03, 0.40), Color(0.35, 0.36, 0.38), Kit.METAL, 0.01)
	k.box(Vector3(0, 0.82, 0), Vector3(0.36, 0.34, 0.30), Color(0.80, 0.14, 0.12), Kit.GLAZE, 0.03)
	k.turn(Vector3(0, 1.16, 0), [[0.150, 0.0], [0.185, 0.06], [0.190, 0.16], [0.150, 0.27], [0.090, 0.31]], Color(0.86, 0.74, 0.46), Kit.GLAZE, 26)
	k.turn(Vector3(0, 1.46, 0), [[0.10, 0.0], [0.11, 0.02], [0.06, 0.05], [0.0001, 0.055]], Color(0.80, 0.14, 0.12), Kit.GLAZE, 24)
	k.box(Vector3(0, 0.90, 0.165), Vector3(0.16, 0.10, 0.02), Color(0.80, 0.80, 0.82), Kit.METAL, 0.006)
	k.tube([Vector3(0.0, 1.06, 0.15), Vector3(0.0, 1.06, 0.20)], 0.035, Color(0.80, 0.80, 0.82), Kit.METAL, 16)
	k.box(Vector3(0, 0.80, 0.21), Vector3(0.20, 0.03, 0.12), Color(0.80, 0.80, 0.82), Kit.METAL, 0.006)
	k.put(n)
	var l := Label3D.new()
	l.text = "KARMA 2 zł"
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = 0.0008
	l.modulate = Color(1, 1, 1)
	l.outline_size = 0
	l.position = Vector3(0, 1.125, 0.156)
	n.add_child(l)
	var s := Label3D.new()                                       # and the rule, on a board beside it
	s.text = "Karmimy tylko karmą z automatu!"
	s.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	s.font_size = 64
	s.pixel_size = 0.0016
	s.modulate = Color(0.12, 0.08, 0.04)
	s.outline_size = 0
	s.position = Vector3(0.95, 1.40, 0.03)
	n.add_child(s)
	k = Kit.new()
	k.box(Vector3(0.95, 1.22, 0), Vector3(1.75, 0.36, 0.04), PLANK, Kit.WOOD, 0.012)
	for x: float in [0.25, 1.65]:
		k.box(Vector3(x, 0, -0.02), Vector3(0.07, 1.62, 0.07), LOG, Kit.WOOD, 0.01)
	k.put(n)
	_solid(MACHINE, 0.4)


func _solid(at_: Vector2, r: float) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var y := CylinderShape3D.new()
	y.radius = r
	y.height = 1.6
	c.shape = y
	b.add_child(c)
	add_child(b)
	b.global_position = ground(at_.x, at_.y) + Vector3.UP * 0.8
	blocks.append([at_.x, at_.y, r])


func _hutch() -> void:
	var g := ground(HUTCH.x, HUTCH.y)
	var n := Node3D.new()
	add_child(n)
	n.global_position = g
	var k := Kit.new()
	for x: float in [-1.4, 1.4]:
		for z: float in [-0.35, 0.35]:
			k.box(Vector3(x, 0, z), Vector3(0.07, 0.35, 0.07), LOG, Kit.WOOD, 0.01)
	k.box(Vector3(0, 0.35, 0), Vector3(3.0, 0.06, 0.85), PLANK, Kit.WOOD, 0.01)
	k.box(Vector3(0, 0.40, -0.39), Vector3(3.0, 0.75, 0.05), PLANK.lightened(0.1), Kit.WOOD, 0.01)
	for x: float in [-1.47, -0.5, 0.5, 1.47]:
		k.box(Vector3(x, 0.40, 0), Vector3(0.05, 0.75, 0.80), PLANK.lightened(0.1), Kit.WOOD, 0.01)
	for i in 3:
		k.box(Vector3(-0.98 + i * 0.98, 0.415, 0), Vector3(0.90, 0.05, 0.72), Color(0.90, 0.78, 0.42), Kit.CLOTH, 0.02)
		for j in 9:
			k.tube([Vector3(-1.40 + i * 0.98 + j * 0.105, 0.42, 0.39), Vector3(-1.40 + i * 0.98 + j * 0.105, 1.14, 0.39)], 0.004, Color(0.5, 0.5, 0.52), Kit.METAL, 4)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.14), Vector3(0, 1.16, 0))
	k.box(Vector3(0, 0, 0), Vector3(3.3, 0.05, 1.15), Color(0.30, 0.42, 0.26), Kit.WOOD, 0.012)
	k.at_ = Transform3D()
	k.put(n)
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x2 := BoxShape3D.new()
	x2.size = Vector3(3.0, 1.4, 0.9)
	c.shape = x2
	c.position.y = 0.7
	b.add_child(c)
	n.add_child(b)
	for i in 3:
		blocks.append([HUTCH.x - 1.2 + i * 1.2, HUTCH.y, 0.6])


# ------------------------------------------------------------------ every day anew: mushrooms and berries
func new_day() -> void:
	var life: Node = town.life
	_day = life.day
	level = clampi(int(life.stars.get("hela", 0)) + 1, 1, 3)
	for q: Array in caps:
		if is_instance_valid(q[2]):
			q[2].queue_free()
	caps.clear()
	var r := RandomNumberGenerator.new()
	r.seed = 9001 + life.day * 77 + level
	var kinds: Array = Mushrooms.LIST.keys().filter(func(k: String) -> bool: return int(Mushrooms.LIST[k]["level"]) <= level)
	var tries := 0
	while caps.size() < 22 and tries < 900 and life.is_open("mushrooms"):
		tries += 1
		var a := r.randf() * TAU
		var d := r.randf_range(9.0, 58.0)
		var p := HELA + Vector2(cos(a), sin(a)) * d
		if float(town.pixel(1, p.x, p.y).b) < 0.55 or p.distance_to(Vector2(465, -1699)) < 27.0 or p.x < 440.0:
			continue
		if town.arboretum.blocks.any(func(q: Array) -> bool: return Vector2(q[0], q[1]).distance_to(p) < 0.95) or caps.any(func(q: Array) -> bool: return Vector2(q[1].x, q[1].z).distance_to(p) < 3.0):
			continue
		var k: String = kinds[caps.size() % kinds.size()] if caps.size() < kinds.size() * 2 else kinds[r.randi() % kinds.size()]
		var m := MeshInstance3D.new()
		m.mesh = Mushroom.mesh(k)
		m.visibility_range_end = 45.0
		add_child(m)
		m.global_position = ground(p.x, p.y) - Vector3.UP * 0.012
		m.rotation.y = r.randf() * TAU
		m.scale = Vector3.ONE * r.randf_range(1.25, 1.75)
		caps.append([k, m.global_position, m])
	for q: Array in PATCHES:
		if not _patch_nodes.has(q[0]):
			_patch_nodes[q[0]] = _patch(q[0], q[1])
		_patch_nodes[q[0]].get_node("fruit").visible = ripe(q[0]) and not has_food(q[0])


func ripe(f: String) -> bool:                                       # (berries in summer, nuts in autumn)
	return town.life.is_open("nuts" if f == "hazelnuts" else "berries")


func has_food(f: String) -> bool:
	return town.life.has(f)


## Bilberry bushes, wild strawberries in the grass, a hazel
func _patch(f: String, at_: Vector2) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.global_position = ground(at_.x, at_.y)
	var k := Kit.new()
	var b := Kit.new()
	var green := Color(0.26, 0.42, 0.16)
	if f == "hazelnuts":
		for i in 9:
			var a := i * 2.4
			var top := Vector3(cos(a) * 0.9, 1.9 + 0.12 * (i % 4), sin(a) * 0.9)
			k.limb([Vector3(cos(a) * 0.12, 0, sin(a) * 0.12), Vector3(cos(a) * 0.42, 1.0, sin(a) * 0.42), top], [0.035, 0.026, 0.010], Color(0.45, 0.33, 0.22), Kit.WOOD, 7)
			for j in 26:
				var g := j * 2.4 + i
				var o := Vector3(cos(a) * 0.34, 0.85, sin(a) * 0.34).lerp(top, j / 25.0) + Vector3(cos(g) * 0.26, 0.09 * sin(g * 1.7), sin(g) * 0.26)
				k.at_ = Transform3D(Basis.from_euler(Vector3(0.5 * sin(g * 1.3), g, 0.55 + 0.3 * cos(g))), o)
				k.ball(Vector3.ZERO, Vector3(0.075, 0.006, 0.060), Color(0.33, 0.50, 0.18).lightened(0.06 * (j % 4)), Kit.SOFT, 9)
				k.at_ = Transform3D()
				if j % 6 == 0:
					for e: float in [-0.014, 0.014]:
						b.ball(o + Vector3(e, -0.035, 0), Vector3(0.015, 0.018, 0.015), Color(0.72, 0.48, 0.24), Kit.WOOD, 9)
						b.ball(o + Vector3(e, -0.022, 0), Vector3(0.018, 0.012, 0.018), Color(0.52, 0.64, 0.28), Kit.SOFT, 8)
	else:
		for i in 26:
			var a := i * 2.39996
			var r := 0.24 * sqrt(float(i))
			var o := Vector3(cos(a) * r, 0, sin(a) * r)
			o.y = town.height(at_.x + o.x, at_.y + o.z) - n.global_position.y
			var tall := 0.26 if f == "blueberries" else 0.13
			for j in 6:
				var c := j * 1.05 + i
				var e := o + Vector3(cos(c) * 0.10, tall * (0.7 + 0.3 * float(j % 2)), sin(c) * 0.10)
				k.tube([o, e], 0.003, Color(0.36, 0.34, 0.18), Kit.WOOD, 4)
				k.ball(e, Vector3(0.040, 0.010, 0.032) if f == "blueberries" else Vector3(0.048, 0.010, 0.044), green.lightened(0.06 * (j % 3)), Kit.SOFT, 8)
				if (i + j) % 2 == 0:
					if f == "blueberries":
						b.ball(e + Vector3(0.012, -0.022, 0.012), Vector3.ONE * 0.0135, Color(0.17, 0.19, 0.42), Kit.SOFT, 9)
					else:
						b.ball(e + Vector3(0.020, 0.008, 0.012), Vector3(0.012, 0.016, 0.012), Color(0.86, 0.10, 0.08), Kit.SOFT, 9)
	k.put(n)
	var mi := b.put(n)
	mi.name = "fruit"
	if f == "hazelnuts":
		_solid(at_, 0.35)
	return n


# ------------------------------------------------------------------ what F does
func offer(p: Vector3) -> Array:
	var q := Vector2(p.x, p.z)
	if carried and q.distance_to(HUTCH + Vector2(0, 1.0)) < 2.6:
		return ["forest:home", "Put the rabbit back in its house", "Odłóż królika do domku"]
	for a in runaways:
		if carried == null and a.global_position.distance_to(p) < 1.9:
			return ["forest:rabbit", "Pick up the rabbit gently", "Podnieś delikatnie królika"]
	if q.distance_to(MACHINE) < 1.9:
		return ["forest:machine", "A handful of feed (2 zł)", "Garść karmy (2 zł)"]
	if int(town.life.pocket.get("feed", 0)) > 0:
		var a := _hungry(p)
		if a:
			return ["forest:feed", "Feed it: %s" % (Animals.LIST[a.kind]["name"][0] as String).to_lower(), "Nakarm: %s" % (Animals.LIST[a.kind]["name"][1] as String).to_lower()]
	for c: Array in caps:
		if is_instance_valid(c[2]) and Vector2(c[1].x, c[1].z).distance_to(q) < 1.6:
			return ["forest:cap", "Pick it, and show it to Pani Hela", "Zbierz i pokaż pani Heli"]
	for f: Array in PATCHES:
		if q.distance_to(f[1]) < 2.6 and ripe(f[0]) and not has_food(f[0]):
			return ["forest:patch", f[2], f[3]]
	for f: Array in PATCHES:                                          # (what you still need isn't ripe: when, then?)
		if q.distance_to(f[1]) < 2.6 and not ripe(f[0]) and not has_food(f[0]):
			return ["forest:bush", "Look at the bush", "Obejrzyj krzew"]
	return []


func _hungry(p: Vector3) -> Node3D:
	var best: Node3D = null
	var far := 2.3
	for a in beasts:
		if a.kind in ["goat", "sheep", "pony", "donkey", "deer"] and a.fed < 1 and a.global_position.distance_to(p) < far:
			far = a.global_position.distance_to(p)
			best = a
	return best


func use(what: String) -> void:
	var life: Node = town.life
	var p: Vector3 = town.walker.global_position
	match what:
		"machine":
			if int(life.pocket.get("feed", 0)) >= 10:
				town.hud.tell("Your pockets are full of feed already!", "Masz już pełne kieszenie karmy!")
			elif life.money < 2:
				town.hud.tell("You need 2 zł for the machine.", "Automat potrzebuje 2 zł.")
			else:
				life.money -= 2
				life.pocket["feed"] = int(life.pocket.get("feed", 0)) + 5
				Sfx.near("coin")
				life.save()
				town.hud.tell("Five portions of feed! Hold out your hand, and wait.", "Pięć porcji karmy! Wyciągnij rękę i poczekaj.")
		"feed":
			var a := _hungry(p)
			if a == null:
				return
			a.eat(3.0)
			a.fed += 1
			var d := p - a.global_position
			a.rotation.y = atan2(-d.x, -d.z)
			life.pocket["feed"] = int(life.pocket["feed"]) - 1
			town.walker.hands.work("Give it", 1.6)
			get_tree().create_timer(1.6).timeout.connect(func() -> void: town.walker.hands.work("", 0.0))
			Sfx.near("eat")
			life.save()
			if task == "feed":
				count += 1
				if count >= 5:
					_done("ania", 1, 6, "Five happy animals! You've got a gentle hand.", "Pięć zadowolonych zwierzaków! Masz delikatną rękę.")
			if int(life.pocket["feed"]) == 0 and task == "feed":
				town.hud.tell("The feed's gone. There's more in the machine.", "Karma się skończyła. W automacie jest więcej.")
		"rabbit":
			for a in runaways:
				if a.global_position.distance_to(p) < 2.3:
					carried = a
					runaways.erase(a)
					a.calm = true
					a.set_process(false)
					a.reparent(town.walker.cam)
					a.position = Vector3(0.16, -0.42, -0.52)
					a.rotation = Vector3(0.1, 0.6, 0)
					Sfx.near("step_grass")
					town.hud.tell("Got it! Its house is by the fence.", "Mam go! Jego domek stoi przy ogrodzeniu.")
					life.lead([["The rabbits' house", "Domek królików"], ground(HUTCH.x, HUTCH.y + 1.2)])
					return
		"home":
			carried.reparent(self)
			carried.global_position = ground(HUTCH.x + randf_range(-1, 1), HUTCH.y + 1.1)
			carried.rotation = Vector3.ZERO
			carried.home = Vector3(HUTCH.x, 0, HUTCH.y + 1.2)
			carried.box = Vector2(1.3, 0.9)
			carried.calm = false
			carried.doing = "stand"
			carried.set_process(true)
			carried = null
			count += 1
			life.lead([])
			Sfx.near("coin")
			if count >= 3:
				_done("ania", 2, 8, "All three are home again. Thank you!", "Wszystkie trzy są już w domku. Dziękuję!")
			else:
				town.hud.tell("%d of 3 are home." % count, "W domku: %d z 3." % count)
		"cap":
			for c: Array in caps:
				if is_instance_valid(c[2]) and Vector2(c[1].x, c[1].z).distance_to(Vector2(p.x, p.z)) < 1.6:
					basket.append(c[0])
					c[2].queue_free()
					caps.erase(c)
					Sfx.near("step_grass")
					town.hud.refresh()
					town.hud.tell("In the basket: %d. Pani Hela looks at every one." % basket.size(), "W koszyku: %d. Pani Hela obejrzy każdy." % basket.size())
					return
		"bush":
			for f: Array in PATCHES:
				if Vector2(p.x, p.z).distance_to(f[1]) < 2.9 and not ripe(f[0]):
					if f[0] == "hazelnuts":
						town.hud.tell("Nothing to pick just now. The hazelnuts are ripe from 15 August to 31 October.", "Teraz nic tu nie ma. Orzechy laskowe są dojrzałe od 15 sierpnia do 31 października.")
					else:
						town.hud.tell("Nothing to pick just now. Bilberries and wild strawberries are ripe from 15 June to 31 August.", "Teraz nic tu nie ma. Jagody i poziomki są dojrzałe od 15 czerwca do 31 sierpnia.")
					return
		"patch":
			for f: Array in PATCHES:
				if Vector2(p.x, p.z).distance_to(f[1]) < 2.9 and ripe(f[0]) and not has_food(f[0]):
					if life.bag.size() >= life.room():
						town.hud.tell("Your basket's full. Take it home first.", "Koszyk jest pełny. Najpierw zanieś zakupy do domu.")
						return
					town.walker.hands.work("Look for it", 1.8)
					get_tree().create_timer(1.8).timeout.connect(func() -> void: town.walker.hands.work("", 0.0))
					life.bag.append(f[0])
					_patch_nodes[f[0]].get_node("fruit").visible = false
					life.save()
					town.hud.tell("Into the basket: %s!" % (Foods.LIST[f[0]]["name"][0] as String).to_lower(), "Do koszyka: %s!" % (Foods.LIST[f[0]]["name"][1] as String).to_lower())
					return


## A task's finished: the star, the money, what they say
func _done(who: String, star: int, pay: int, en: String, pl: String) -> void:
	task = ""
	count = 0
	var life: Node = town.life
	life.lead([])
	var got: int = life.won(who, maxi(int(life.stars.get(who, 0)), star), pay)
	Sfx.near("clap")
	town.hud.say(life.People.LIST[who]["name"], [en, pl], got)


# ------------------------------------------------------------------ the three of them
func talk(who: String) -> void:
	match who:
		"ania": _ania()
		"hela": _hela()
		"stefan": _stefan()


func _ania() -> void:
	var life: Node = town.life
	var s := int(life.stars.get("ania", 0))
	if task == "feed":
		town.hud.say("Pani Ania", ["%d of 5 so far. The machine's over there." % count, "Na razie %d z 5. Automat stoi tam." % count])
		return
	if task == "rabbits":
		town.hud.say("Pani Ania", ["%d of 3 are home. Go slowly, and they'll wait for you." % count, "W domku: %d z 3. Podchodź powoli, to na ciebie poczekają." % count])
		return
	town.hud.ask(["The petting zoo", "Mini zoo"], ["Good to see you! What shall we do today? We only ever give the animals feed from the machine: our own food makes them ill.", "Dobrze, że jesteś! Co dziś robimy? Zwierzęta karmimy tylko karmą z automatu: od naszego jedzenia chorują."], [
		[_mark(s, 1) + "Feed five animals", _mark(s, 1) + "Nakarmić pięć zwierząt", town.hud.how.bind("zoo1", feed_five)],
		[_mark(s, 2) + "Find the three rabbits that got out", _mark(s, 2) + "Znaleźć trzy króliki, które uciekły", town.hud.how.bind("zoo2", rabbits_out)],
		[_mark(s, 3) + "Who eats what?", _mark(s, 3) + "Kto co je?", town.hud.how.bind("zoo3", func() -> void: town.hud.play(load("res://scripts/quiz_game.gd").new()))]])


func _mark(s: int, i: int) -> String:
	return "★  " if s >= i else "☆  "


func feed_five() -> void:
	task = "feed"
	count = 0
	for a in beasts:
		a.fed = 0
	if int(town.life.pocket.get("feed", 0)) < 5:                   # (the first handful's a present)
		town.life.pocket["feed"] = 5
		town.life.save()
	town.hud.tell("Here's a handful of feed. The goats and sheep can't wait: go in by the gate!", "Masz garść karmy. Kozy i owce już czekają: wejdź przez bramkę!")
	town.life.lead([["The goats and sheep", "Kozy i owce"], ground(PENS[0][0].x - 6.0, PENS[0][0].y)])


func rabbits_out() -> void:
	task = "rabbits"
	count = 0
	for a in runaways:
		beasts.erase(a)
		a.queue_free()
	runaways.clear()
	var r := RandomNumberGenerator.new()
	r.randomize()
	var spots := [Vector2(398, -1626), Vector2(431, -1629), Vector2(414, -1622), Vector2(403, -1658), Vector2(434, -1664), Vector2(396, -1641), Vector2(446, -1630)]
	spots.shuffle()
	for i in 3:
		var a := _animal("rabbit", 1 + i, spots[i], Vector2(3.0, 3.0), spots[i])
		runaways.append(a)
	town.hud.tell("They're somewhere on the grass round here. Walk, don't run!", "Są gdzieś na trawie w pobliżu. Idź powoli, nie biegnij!")


func _hela() -> void:
	if not town.life.is_open("mushrooms") and basket.size() < 5:
		var why: Array = preload("res://scripts/data/year.gd").SAYS["mushrooms"]
		town.hud.say("Pani Hela", why)
		return
	if not town.life.told.has("how_mushrooms") and not town.life.told.has("how_all"):
		town.hud.how("mushrooms", _hela)
		return
	if basket.size() >= 5:
		town.hud.play(load("res://scripts/mushroom_game.gd").new())
		return
	var s := int(town.life.stars.get("hela", 0))
	if basket.is_empty():
		town.hud.card(["Mushrooms with Pani Hela", "Na grzyby z panią Helą"], [["Pick five mushrooms or more in the wood behind me, any you like, and bring them here. We'll look at every one together. Remember: nobody eats a mushroom an expert hasn't seen!",
			"Zbierz w lesie za mną co najmniej pięć grzybów, jakie chcesz, i przynieś je tutaj. Obejrzymy razem każdy. Pamiętaj: nikt nie je grzyba, którego nie obejrzał ktoś, kto się zna!"], ["You know the easy ones. Now some that look alike have come up! Bring me five or more.", "Łatwe już znasz. Teraz wyrosły też takie, które są do siebie podobne! Przynieś co najmniej pięć."], ["Now all of them are here, the most dangerous too. No hints this time! Bring me five or more.", "Teraz rosną tu wszystkie, także ten najgroźniejszy. Tym razem bez podpowiedzi! Przynieś co najmniej pięć."]][mini(s, 2)], "")
		_nearest_cap()
	else:
		town.hud.say("Pani Hela", ["%d so far. Bring me at least five." % basket.size(), "Na razie %d. Przynieś co najmniej pięć." % basket.size()])


func _nearest_cap() -> void:
	var p: Vector3 = town.walker.global_position
	var best := Vector3.INF
	for c: Array in caps:
		if best == Vector3.INF or c[1].distance_to(p) < best.distance_to(p):
			best = c[1]
	if best != Vector3.INF:
		town.life.lead([["Mushrooms", "Grzyby"], best])


## Pani Hela's looked at them (mushroom_game.gd): right: how many you knew
func judged(right: int, all: int, good: Array) -> int:
	var life: Node = town.life
	var star := int(life.stars.get("hela", 0))
	if right >= int(ceilf(all * 0.8)):
		star = maxi(star, level)
	for k: String in good:
		var f: String = Mushrooms.LIST[k].get("food", "")
		if f != "" and not life.has(f) and life.bag.size() < life.room() + 3:
			life.bag.append(f)
	basket.clear()
	var got: int = life.won("hela", star, 2 + right)
	level = clampi(star + 1, 1, 3)
	new_day()
	return got


# ------------------------------------------------------------------ the maze
func _stefan() -> void:
	if task.begins_with("maze"):
		_maze_over()
		town.hud.say("Pan Stefan", ["Stopped! Shall we try again? Just talk to me.", "Zatrzymane! Próbujemy jeszcze raz? Zagadaj do mnie."])
		return
	var s := int(town.life.stars.get("stefan", 0))
	town.hud.ask(["The hedge maze", "Labirynt"], ["I cut every one of these hedges myself. Which game today?", "Każdy z tych żywopłotów sam przycinam. W co dziś gramy?"], [
		[_mark(s, 1) + "Find the stone in the middle", _mark(s, 1) + "Znajdź kamień na środku", town.hud.how.bind("maze1", maze.bind(1))],
		[_mark(s, 2) + "Find the three flags", _mark(s, 2) + "Znajdź trzy chorągiewki", town.hud.how.bind("maze2", maze.bind(2))],
		[_mark(s, 3) + "Right through in 90 seconds", _mark(s, 3) + "Na drugą stronę w 90 sekund", town.hud.how.bind("maze3", maze.bind(3))]])


func maze(n: int) -> void:
	_maze_over()
	task = "maze%d" % n
	clock = 0.0
	_within = 0.0
	_told_round = false
	count = 0
	var A := preload("res://scripts/arboretum.gd")
	var spots: Array = [[A.MIDDLE + Vector2(1.6, 0)], A.far_ends(3), [A.cell(A.N - 1, A.N / 2) + Vector2(3.4, 0)]][n - 1]
	for i in spots.size():
		var o := ground(spots[i].x, spots[i].y)
		var f := Node3D.new()
		add_child(f)
		f.global_position = o
		var k := Kit.new()
		k.tube([Vector3.ZERO, Vector3(0, 1.75, 0)], 0.018, Color(0.95, 0.95, 0.92), Kit.PAINT, 9)
		k.ball(Vector3(0, 1.77, 0), Vector3.ONE * 0.035, Color(0.95, 0.76, 0.25), Kit.METAL, 12)
		k.box(Vector3(0.27, 1.55, 0), Vector3(0.50, 0.17, 0.012), Color(0.96, 0.96, 0.95), Kit.CLOTH, 0.004)
		k.box(Vector3(0.27, 1.38, 0), Vector3(0.50, 0.17, 0.012), Color(0.84, 0.10, 0.18), Kit.CLOTH, 0.004)
		k.put(f)
		flags.append([o, f])
	town.life.lead([])
	town.hud.tell(["In you go! The stone's in the very middle.", "In you go! Three flags are hidden in dead ends.", "In on this side, out on the other. Ready, steady, go!"][n - 1], ["Wchodź! Kamień stoi w samym środku.", "Wchodź! Trzy chorągiewki stoją w ślepych uliczkach.", "Wejdź z tej strony, wyjdź z drugiej. Do biegu, gotowi, start!"][n - 1])
	var way: Vector2 = A.cell(0, A.N / 2) - Vector2(2.6, 0)
	town.life.lead([["The way in", "Wejście"], ground(way.x, way.y)])


func _maze_over() -> void:
	for f: Array in flags:
		if is_instance_valid(f[1]):
			f[1].queue_free()
	flags.clear()
	if task.begins_with("maze"):
		task = ""


## For the screen: what's being done, and how far it is
func status() -> String:
	var W := preload("res://scripts/data/words.gd")
	match task:
		"feed": return W.two("Fed: %d of 5     Feed: %d" % [count, int(town.life.pocket.get("feed", 0))], "Nakarmione: %d z 5     Karma: %d" % [count, int(town.life.pocket.get("feed", 0))])
		"rabbits": return W.two("Rabbits at home: %d of 3" % count, "Króliki w domku: %d z 3" % count)
		"maze1": return "%d:%02d" % [int(clock) / 60, int(clock) % 60]
		"maze2": return W.two("Flags: %d of 3     %d:%02d" % [count, int(clock) / 60, int(clock) % 60], "Chorągiewki: %d z 3     %d:%02d" % [count, int(clock) / 60, int(clock) % 60])
		"maze3": return "%d s" % maxi(0, ceili(90.0 - clock))
	if not basket.is_empty():
		return W.two("Mushrooms: %d" % basket.size(), "Grzyby: %d" % basket.size())
	return ""


func _process(dt: float) -> void:
	if town.life == null:
		return
	if _day != town.life.day:
		new_day()
	var p: Vector3 = town.walker.global_position
	var quick: bool = town.walker.pace() > 4.2
	for a in runaways:                                             # they hop off from anybody who runs
		if quick and a.global_position.distance_to(p) < 6.0:
			a.flee(p)
	if int(town.life.pocket.get("feed", 0)) > 0:                    # and the tame ones come to whoever has something
		for a in beasts:
			if a.kind in ["goat", "sheep"] and a.fed < 1 and a.doing in ["stand", "graze", "walk"] and a.global_position.distance_to(p) < 7.0 and absf(p.x - a.home.x) < a.box.x + 1.2 and absf(p.z - a.home.z) < a.box.y + 1.2:
				a.come(a._inside(p + (a.global_position - p).normalized() * 1.1))
	if task.begins_with("maze") and not town.hud.paused():
		clock += dt
		var A := preload("res://scripts/arboretum.gd")
		var half := A.N * A.CELL * 0.5 - 1.0
		if absf(p.x - A.MIDDLE.x) < half and absf(p.z - A.MIDDLE.y) < half:
			_within += dt
		for f: Array in flags.duplicate():
			if Vector2(f[0].x - p.x, f[0].z - p.z).length() < 1.7:
				if task == "maze3" and _within < 5.0:
					if not _told_round:
						_told_round = true
						town.hud.tell("That's round the outside! In through the hedges, please: the seconds are still running.", "To droga dookoła! Trzeba przejść między żywopłotami. Czas wciąż biegnie.")
					continue
				f[1].queue_free()
				flags.erase(f)
				count += 1
				Sfx.near("coin")
				if task == "maze2" and count < 3:
					town.hud.tell("%d of 3!" % count, "%d z 3!" % count)
		if flags.is_empty():
			var n := int(task.right(1))
			var secs := int(clock)
			if n < 3 or clock <= 90.0:
				_done("stefan", n, [6, 8, 10][n - 1], "Well done! %d seconds." % secs, "Brawo! Twój czas: %d s." % secs)
			else:
				task = ""
				town.hud.say("Pan Stefan", ["You're through! %d seconds. For the star it has to be 90." % secs, "Jesteś po drugiej stronie! Twój czas: %d s. Na gwiazdkę trzeba zmieścić się w 90." % secs])
