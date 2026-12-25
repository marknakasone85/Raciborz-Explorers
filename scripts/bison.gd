extends Node3D
## The bison farm in Brzezie (/root/Town/Bison, the eastern map; asked). True: it's there, in the woods on the hill; it opened again on 14 February 2025 with six bison, two of them calves, and their names all begin with Po; it's free; and visitors must
## not feed them. So the keeper, Pan Grzegorz, does, and you help him from outside the fence. Exactly where, the shed, the racks and the fence are guesses: a clearing that's really there, with a path from the road.
## Three jobs: hay into three racks (here), buckets with no marks on them (jugs_game.gd, levels 2 and 3).

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const PEN := Rect2(1808.0, 75.0, 76.0, 27.0)
const HUB := Rect2(1885.0, 73.0, 28.0, 32.0)
const STOP := ["Zagroda Żubrów Brzezie", 1939.0, 19.0, 2.85]
const RANCH := Rect2(1880.0, 32.0, 54.0, 38.0)          # (ranch.gd)
const RACKS := [Vector2(1884.0, 79.5), Vector2(1884.0, 87.0), Vector2(1884.0, 94.5)]
const SHED := Vector2(1897.5, 101.0)
const NAMES := ["Podskok", "Pontycja", "Potulanka", "Pośmiewna", "Poturbowana", "Pomruk"]
var town: Node3D
var blocks: Array = []
var herd: Array[Node3D] = []
var task := 0
var hands_full := false
var full := [false, false, false]
var _hay: Array[Node3D] = []


static func prepare(t: Node3D) -> void:
	var near_ := func(q: Array) -> bool: return not (PEN.grow(2.5).has_point(Vector2(q[0], q[1])) or HUB.grow(1.0).has_point(Vector2(q[0], q[1])) or Vector2(q[0] - STOP[1], q[1] - STOP[2]).length() < 5.0)
	for what: String in ["trees", "cars", "lamps"]:
		if t.head.get(what) is Array:
			t.head[what] = (t.head[what] as Array).filter(near_)


func _y(x: float, z: float) -> float:
	return town.height(x, z)


func _at(p: Vector2) -> Vector3:
	return Vector3(p.x, _y(p.x, p.y), p.y)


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
	var oak := Color(0.42, 0.31, 0.21)
	var steel := Color(0.58, 0.60, 0.62)
	# the fence: posts of robinia, eight ropes of steel
	var corners := [PEN.position, Vector2(PEN.end.x, PEN.position.y), PEN.end, Vector2(PEN.position.x, PEN.end.y)]
	for s in 4:
		var a: Vector2 = corners[s]
		var b: Vector2 = corners[(s + 1) % 4]
		var n := int(a.distance_to(b) / 3.0)
		var last: Vector3 = _at(a)
		for i in n + 1:
			var p := _at(a.lerp(b, float(i) / n))
			k.tube([p - Vector3.UP * 0.3, p + Vector3.UP * (2.15 + 0.06 * float(i % 3))], [0.10, 0.085], oak.darkened(0.05 * float(i % 4)), Kit.WOOD, 8)
			if i > 0:
				for j in 7:
					k.tube([last + Vector3.UP * (0.28 + j * 0.27), p + Vector3.UP * (0.28 + j * 0.27)], 0.009, steel, Kit.METAL, 4)
			last = p
		var m := a.lerp(b, 0.5)
		boxes.append([Vector3(m.x, 86.0, m.y), Vector3(absf(a.x - b.x) + 0.2, 12.0, absf(a.y - b.y) + 0.2)])
	for i in 28:
		blocks.append([PEN.position.x + i * 2.8, PEN.position.y, 1.0])
		blocks.append([PEN.position.x + i * 2.8, PEN.end.y, 1.0])
	for i in 10:
		blocks.append([PEN.position.x, PEN.position.y + i * 3.0, 1.0])
		blocks.append([PEN.end.x, PEN.position.y + i * 3.0, 1.0])
	# the racks, on the bison's side, with a hatch on ours
	for i in 3:
		var o := _at(RACKS[i] + Vector2(-0.9, 0))
		for z: float in [-0.9, 0.9]:
			for x: float in [-0.45, 0.45]:
				k.tube([o + Vector3(x, -0.1, z), o + Vector3(x, 1.9, z)], 0.055, oak, Kit.WOOD, 8)
		for x: float in [-1.0, 1.0]:
			for j in 7:
				k.tube([o + Vector3(x * 0.10, 0.65, -0.8 + j * 0.27), o + Vector3(x * 0.46, 1.45, -0.8 + j * 0.27)], 0.022, oak.lightened(0.10), Kit.WOOD, 6)
		for x: float in [-1.0, 1.0]:
			k.at_ = Transform3D(Basis(Vector3.BACK, -x * 0.45), o + Vector3(x * 0.42, 1.98, 0))
			k.box(Vector3.ZERO, Vector3(1.0, 0.05, 2.3), Color(0.34, 0.25, 0.18), Kit.WOOD, 0.01)
			k.at_ = Transform3D()
		var q := _at(RACKS[i])
		k.box(q + Vector3(0.10, 0.95, 0), Vector3(0.05, 0.75, 1.1), Color(0.72, 0.52, 0.22), Kit.WOOD, 0.01)
		_text(str(i + 1), q + Vector3(0.14, 1.34, 0), PI * 0.5, 0.0052, Color(0.25, 0.14, 0.06))
		var h := Node3D.new()
		h.position = o
		add_child(h)
		var g := Kit.new()
		_heap(g, Vector3(0, 0.80, 0), Vector3(0.34, 0.42, 0.85), 90, i)
		g.put(h)
		h.visible = false
		_hay.append(h)
	# water: a long trough
	var w := _at(Vector2(1868.0, 99.5))
	k.box(w, Vector3(3.6, 0.55, 0.9), Color(0.56, 0.55, 0.52), Kit.PAINT, 0.03)
	k.box(w + Vector3.UP * 0.50, Vector3(3.3, 0.06, 0.66), Color(0.30, 0.50, 0.60), Kit.GLAZE, 0.01)
	boxes.append([w + Vector3.UP * 0.3, Vector3(3.6, 0.6, 0.9)])
	# the shed: open to the north, full of hay
	var f := _at(SHED)
	for x: float in [-2.9, 2.9]:
		k.box(f + Vector3(x, -0.3, 0), Vector3(0.10, 3.0, 3.6), oak, Kit.WOOD, 0.01)
		boxes.append([f + Vector3(x, 1.2, 0), Vector3(0.2, 3.0, 3.6)])
	for i in 14:
		k.box(f + Vector3(-2.7 + i * 0.415, -0.3, 1.75), Vector3(0.40, 3.0, 0.08), oak.darkened(0.06 * float(i % 3)), Kit.WOOD, 0.008)
	boxes.append([f + Vector3(0, 1.2, 1.75), Vector3(5.8, 3.0, 0.2)])
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.16), f + Vector3(0, 2.85, 0))
	k.box(Vector3.ZERO, Vector3(6.6, 0.10, 4.6), Color(0.45, 0.20, 0.14), Kit.BAKED, 0.01)
	k.at_ = Transform3D()
	for i in 11:                                                 # bales
		var c := f + Vector3(-2.1 + (i % 4) * 1.05, 0.0 + 0.62 * float(i / 4), 0.95)
		k.box(c, Vector3(1.0, 0.60, 0.95), Color(0.80, 0.68, 0.36).darkened(0.05 * float(i % 3)), Kit.CLOTH, 0.04)
		for e: float in [-0.25, 0.25]:
			k.box(c + Vector3(e, -0.005, 0), Vector3(0.025, 0.615, 0.965), Color(0.52, 0.36, 0.18), Kit.CLOTH, 0.004)
	_heap(k, f + Vector3(0.6, 0, -0.7), Vector3(1.4, 0.55, 0.7), 170, 9)
	boxes.append([f + Vector3(0, 0.9, 0.95), Vector3(4.6, 1.9, 1.0)])
	for i in 4:
		blocks.append([SHED.x - 3.0 + i * 2.0, SHED.y + 0.8, 1.3])
	# a pump, buckets
	var u := _at(Vector2(1892.0, 97.5))
	k.tube([u, u + Vector3.UP * 1.0], 0.07, Color(0.16, 0.36, 0.28), Kit.METAL, 12)
	k.limb([u + Vector3(0, 0.8, 0), u + Vector3(-0.22, 0.82, 0), u + Vector3(-0.28, 0.70, 0)], 0.035, Color(0.16, 0.36, 0.28), Kit.METAL, 9)
	k.limb([u + Vector3(0, 0.98, 0), u + Vector3(0.25, 1.12, 0), u + Vector3(0.52, 0.86, 0)], [0.022, 0.020, 0.026], Color(0.16, 0.36, 0.28), Kit.METAL, 8)
	for i in 3:
		k.turn(u + Vector3(-0.40 - i * 0.02, 0, -0.1 + i * 0.42), [[0.11, 0.0], [0.15, 0.26], [0.155, 0.27], [0.14, 0.26], [0.10, 0.02], [0.0001, 0.02]], Color(0.70, 0.73, 0.76), Kit.METAL, 20)
	boxes.append([u + Vector3.UP * 0.5, Vector3(0.3, 1.2, 0.3)])
	blocks.append([u.x - 0.2, u.z + 0.2, 0.6])
	# the board, benches, a rail to lean on
	var b := _at(Vector2(1889.0, 76.0))
	for z: float in [-1.5, 1.5]:
		k.tube([b + Vector3(0, -0.2, z), b + Vector3(0, 2.7, z)], 0.07, oak, Kit.WOOD, 9)
	k.box(b + Vector3(0, 0.85, 0), Vector3(0.07, 1.6, 2.9), Color(0.16, 0.34, 0.20), Kit.PAINT, 0.02)
	for e: float in [-1.0, 1.0]:
		k.at_ = Transform3D(Basis(Vector3.BACK, -e * 0.55), b + Vector3(e * 0.28, 2.72, 0))
		k.box(Vector3.ZERO, Vector3(0.75, 0.05, 3.5), Color(0.34, 0.25, 0.18), Kit.WOOD, 0.01)
		k.at_ = Transform3D()
	_text("ZAGRODA ŻUBRÓW\nPodskok, Pontycja, Potulanka, Pośmiewna\ni ich maluchy\n\nProsimy nie karmić żubrów!\nMówimy cicho. Psy zostają w domu.", b + Vector3(0.045, 1.66, 0), PI * 0.5, 0.0027)
	boxes.append([b + Vector3.UP * 1.3, Vector3(0.3, 2.6, 3.1)])
	for i in 3:
		blocks.append([b.x, b.z - 1.4 + i * 1.4, 0.6])
	for p: Vector2 in [Vector2(1895.0, 80.0), Vector2(1895.0, 85.0)]:
		var o := _at(p)
		k.box(o + Vector3(0, 0.42, 0), Vector3(0.42, 0.07, 2.0), oak.lightened(0.16), Kit.WOOD, 0.015)
		for z: float in [-0.75, 0.75]:
			k.tube([o + Vector3(0, -0.1, z), o + Vector3(0, 0.44, z)], 0.13, oak, Kit.WOOD, 10)
		boxes.append([o + Vector3.UP * 0.25, Vector3(0.42, 0.55, 2.0)])
		blocks.append([o.x, o.z, 0.9])
	k.put(self)
	_solid(boxes)
	_wood()
	var front := Vector2(sin(STOP[3]), cos(STOP[3]))
	for i in 3:                                                 # (round the shelter at the stop, not through it)
		var p := Vector2(STOP[1], STOP[2]) + Vector2(front.y, -front.x) * (-1.6 + i * 1.6) - front * 1.1
		blocks.append([p.x, p.y, 1.3])


## The forest round the clearing: it's there on the map, but has no trees of its own there
func _wood() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 12
	var by: Array = [[], [], []]
	var free := PEN.merge(HUB).grow(4.0)
	for i in 5200:
		var p := Vector2(r.randf_range(1745.0, 1985.0), r.randf_range(-45.0, 200.0))
		var a: Color = town.pixel(0, p.x, p.y)
		if town.pixel(1, p.x, p.y).b < 0.6 or free.has_point(p) or RANCH.grow(5.0).has_point(p) or Vector2(p.x - STOP[1], p.y - STOP[2]).length() < 9.0:
			continue
		var clear := true
		for q: Vector2 in [Vector2.ZERO, Vector2(3.2, 0), Vector2(-3.2, 0), Vector2(0, 3.2), Vector2(0, -3.2)]:
			var c: Color = town.pixel(0, p.x + q.x, p.y + q.y)
			if c.r + c.g + c.b > 0.12:
				clear = false
		if not clear or a.r + a.g + a.b > 0.1:
			continue
		var s := r.randf_range(0.75, 1.30)
		by[[0, 0, 1, 2, 2][r.randi() % 5]].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s * r.randf_range(0.95, 1.15), s)), Vector3(p.x, town.height(p.x, p.y) - 0.08, p.y)))
	for k in 3:
		var spots: Array[Transform3D] = []
		spots.assign(by[k])
		for q: Array in town._many(preload("res://scripts/battle/props_trees.gd").tree_mesh("temperate", k), spots, 50.0, 42.0):
			if not q[0] in town._tree_groups[k]:
				town._tree_groups[k].append(q[0])
		var far := {}
		for q: Array in town._many(town._far_tree(k), spots, 50.0, 700.0):
			far[q[0]] = true
			if not q[0] in town._far_groups:
				town._far_groups.append(q[0])
		for mi: MultiMeshInstance3D in far:
			mi.visibility_range_begin = 77.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _heap(k: Kit, o: Vector3, r: Vector3, n: int, seed_: int) -> void:
	k.ball(o + Vector3(0, r.y * 0.25, 0), Vector3(r.x * 0.92, r.y * 0.72, r.z * 0.92), Color(0.72, 0.60, 0.30), Kit.CLOTH, 14, 0.05)
	for i in n:
		var h := absi(hash([i, seed_]))
		var a := float(h % 628) / 100.0
		var f := sqrt(float((h / 628) % 100) / 100.0)
		var p := o + Vector3(cos(a) * f * r.x, r.y * (0.25 + 0.72 * sqrt(maxf(0.0, 1.0 - f * f))), sin(a) * f * r.z)
		var d := Vector3(cos(a * 3.0), 0.15 + 0.4 * sin(i), sin(a * 3.0)) * 0.13
		k.tube([p - d, p + d + Vector3(0, -0.03, 0)], [0.007, 0.003], Color(0.86, 0.74, 0.42).darkened(0.07 * float(i % 4)), Kit.CLOTH, 4)


## Who lives there (called by critters.gd, so that they're in the animal book and in your pictures)
func herd_in(c: Node3D) -> void:
	for i in 6:
		var a: Node3D = c._put("bison", i, Vector2(1868.0 - (i % 3) * 7.0, 82.0 + (i / 3) * 9.0), 14.0)
		a.home = Vector3(PEN.get_center().x + 14.0, 0, PEN.get_center().y)
		a.box = Vector2(20.0, PEN.size.y * 0.5 - 2.6)
		herd.append(a)


# ------------------------------------------------------------------ hay
func status() -> String:
	if task == 0:
		return ""
	return Words.two("Racks with hay: %d of 3" % full.count(true), "Paśniki z sianem: %d z 3" % full.count(true))


func _next() -> int:
	var p: Vector3 = town.walker.global_position
	var best := -1
	for i in 3:
		if not full[i] and (best < 0 or Vector2(p.x, p.z).distance_to(RACKS[i]) < Vector2(p.x, p.z).distance_to(RACKS[best])):
			best = i
	return best


func _hay_at() -> Vector2:
	return SHED + Vector2(0.4, -2.0)


func offer(p: Vector3) -> Array:
	if task == 0:
		return []
	var q := Vector2(p.x, p.z)
	if not hands_full and q.distance_to(_hay_at()) < 2.4:
		return ["bison:hay", "Take an armful of hay", "Weź naręcze siana"]
	if hands_full:
		for i in 3:
			if not full[i] and q.distance_to(RACKS[i]) < 2.6:
				return ["bison:rack%d" % i, "Push the hay through the hatch", "Wepchnij siano przez klapę"]
	return []


func _show_way() -> void:
	if hands_full:
		var i := _next()
		var r: Vector2 = RACKS[i] + Vector2(1.6, 0)
		town.life.lead([["Rack %d" % (i + 1), "Paśnik %d" % (i + 1)], _at(r)])
	else:
		town.life.lead([["The hay", "Siano"], _at(_hay_at())])


func use(what: String) -> void:
	var w: Node3D = town.walker
	w.hands.work("Give it", 0.9)
	get_tree().create_timer(0.9).timeout.connect(func() -> void: w.hands.work("", 0.0))
	Sfx.near("step_grass")
	if what == "hay":
		hands_full = true
		_show_way()
	elif what.begins_with("rack"):
		var i := int(what.right(1))
		hands_full = false
		full[i] = true
		_hay[i].visible = true
		var n := 0
		for a in herd:                                             # the nearest two come at once
			if a.doing != "eat" and n < 2 and a.doing != "come":
				a.come(_at(RACKS[i] + Vector2(-3.4, -0.9 + n * 1.8)))
				n += 1
		if false in full:
			_show_way()
		else:
			task = 0
			town.life.lead([])
			var got: int = town.life.won("grzegorz", maxi(1, int(town.life.stars.get("grzegorz", 0))), 8)
			town.hud.card(["Breakfast's served!", "Śniadanie podane!"], ["+ %d zł. A bison is the heaviest animal in Europe that lives on land: a bull weighs as much as a small car. About a hundred years ago there was not one left in the wild. People saved them, and there are thousands again, many of them in Poland." % got,
				"+ %d zł. Żubr to najcięższe zwierzę lądowe Europy: byk waży tyle co mały samochód. Około stu lat temu na wolności nie było już ani jednego. Ludzie je uratowali i dziś są ich znów tysiące, bardzo wiele w Polsce." % got], "")


func start_hay() -> void:
	task = 1
	hands_full = false
	full = [false, false, false]
	for h in _hay:
		h.visible = false
	_show_way()


func talk(_who: String) -> void:
	var s := int(town.life.stars.get("grzegorz", 0))
	var ways: Array = []
	for i in 3:
		var mark := "★  " if s > i else "☆  "
		ways.append([mark + ["Hay for breakfast", "Exactly so many litres", "Share it in half"][i], mark + ["Siano na śniadanie", "Dokładnie tyle litrów", "Podziel po równo"][i], town.hud.how.bind("hay", start_hay) if i == 0 else town.hud.how.bind("jugs", _jugs.bind(i + 1))])
	town.hud.ask(["At the bison farm", "W zagrodzie żubrów"], ["Good that you're here! Visitors mustn't feed them, but keepers do, and I could use a helper. Speak softly: Poturbowana's still little.", "Dobrze, że jesteś! Odwiedzającym nie wolno ich karmić, ale opiekunom tak, a mnie przyda się pomoc. Mów cicho: Poturbowana jest jeszcze mała."], ways)


func _jugs(level: int) -> void:
	var g: Control = load("res://scripts/jugs_game.gd").new()
	g.level = level
	town.hud.play(g, true)
