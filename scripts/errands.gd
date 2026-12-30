extends Node3D
## What the neighbours would like today (/root/Town/Errands; data/wishes.gd): two of them have a wish, others tomorrow, and other wishes in another season. A golden ! over their head; F, and you're asked. One at a time.
## life.told["errand"]: {"id", "day", "left": [places still to do] or [] } while you're at it; ["errands"]: {"day", "done": [ids]}; ["helped"]: how many in all. Only in the town; not on a feast day until the feast's done.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Data := preload("res://scripts/data/wishes.gd")
var town: Node3D
var things := {}                        # which -> the node
var spots := {}                         # which -> where it lies (Vector3)
var _marks := {}                        # who -> the ! over them
var _day := -1
var _t := 0.0


func _life() -> Node:
	return town.life


## Today's wishes: two people of this season's list, others every day
func today() -> Array:
	var l: Node = _life()
	var all := Data.of(int(l.Year.at(l.day)[0]))
	var out: Array = []
	var who: Array = []
	for i in all.size():
		var id: String = all[posmod(l.day * 2 + i, all.size())]
		var w: Dictionary = Data.LIST[id]
		if not w["who"] in who and not w.get("to", "") in who and l.folk.has(w["who"]):
			out.append(id)
			who.append(w["who"])
			who.append(w.get("to", "-"))
		if out.size() == 2:
			break
	return out


func done() -> Array:
	var d: Variant = _life().told.get("errands")
	return d["done"] if d is Dictionary and int(d.get("day", 0)) == _life().day and d.get("done") is Array else []


func now() -> Dictionary:                # the one you're at, or {}
	var d: Variant = _life().told.get("errand")
	return d if d is Dictionary and int(d.get("day", 0)) == _life().day and Data.LIST.has(str(d.get("id", ""))) and d.get("left") is Array else {}


func _open() -> bool:                    # (a feast comes first)
	return town.map == "centre" and (town.feasts == null or town.feasts.info().is_empty() or town.feasts.done_today())


func wish_of(who: String) -> String:
	if not _open() or not now().is_empty():
		return ""
	for id: String in today():
		if Data.LIST[id]["who"] == who and not id in done():
			return id
	return ""


# ------------------------------------------------------------------ people
func prompt(who: String) -> Array:
	var d := now()
	if d.is_empty():
		return []
	var w: Dictionary = Data.LIST[d["id"]]
	var q: Dictionary = _life().People.LIST[who]
	if w["do"] == "take" and who == w["to"]:
		return ["person:" + who, "Give %s %s" % [q["name"], w["thing"][0]], "Daj %s %s" % [q["pl"][1], w["thing"][1]]]
	if w["do"] == "bring" and who == w["who"] and _life().bag.has(w["food"]):
		var f: Dictionary = _life().Foods.LIST[w["food"]]
		return ["person:" + who, "Give %s the %s" % [q["name"], (f["name"][0] as String).to_lower()], "Daj %s %s" % [q["pl"][1], f["buy"]]]
	return []


func talk(who: String) -> bool:
	var l: Node = _life()
	var q: Dictionary = l.People.LIST[who]
	var d := now()
	if not d.is_empty():
		var w: Dictionary = Data.LIST[d["id"]]
		if w["do"] == "take" and who == w["to"]:
			_hand()
			_finish(q["name"], w["say"])
			return true
		if w["do"] == "bring" and who == w["who"] and l.bag.has(w["food"]):
			l.bag.erase(w["food"])
			_hand()
			_finish(q["name"], w["end"])
			return true
		if who == w["who"]:
			l.town.hud.ask([q["name"], q["name"]], w["short"], [["I'm on my way!", "Już się robi!", show_way], ["I'd rather not after all", "Jednak nie dam rady", drop], ["Something else", "Coś innego", l._talk.bind(who, true)]])
			return true
		return false
	var id := wish_of(who)
	if id == "":
		return false
	town.hud.ask([q["name"], q["name"]], Data.LIST[id]["hello"], [["Of course!", "Jasne!", begin.bind(id)], ["Not now", "Nie teraz", func() -> void: pass], ["Something else", "Coś innego", l._talk.bind(who, true)]])
	return true


func begin(id: String) -> void:
	var w: Dictionary = Data.LIST[id]
	_life().told["errand"] = {"id": id, "day": _life().day, "left": range(int(w["n"])) if w["do"] == "collect" else []}
	_life().save()
	_lay_out()
	_look_after()
	if w["do"] == "bring":
		var f: Dictionary = _life().Foods.LIST[w["food"]]
		if not _life().bag.has(w["food"]):
			var s: Dictionary = _life().Foods.SHOPS[f["at"]]
			town.hud.tell("%s: %s, %d zł." % [f["name"][0], s["name"][0], f["price"]], "%s: %s, %d zł." % [f["name"][1], s["in"], f["price"]])
	show_way()


func drop() -> void:
	_life().told.erase("errand")
	_life().lead([])
	_life().save()
	_lay_out()
	_look_after()


func _finish(name_: String, line: Array) -> void:
	var l: Node = _life()
	var id: String = now()["id"]
	var d := done().duplicate()
	d.append(id)
	l.told["errands"] = {"day": l.day, "done": d}
	l.told["helped"] = int(l.told.get("helped", 0)) + 1
	l.told.erase("errand")
	var pay := int(Data.LIST[id]["pay"])
	l.money += pay
	l.lead([])
	l.save()
	Sfx.near("coin")
	_lay_out()
	_look_after()
	town.hud.say(name_, line, pay)


func _hand() -> void:
	var w: Node3D = town.walker
	w.hands.work("Give it", 1.0)
	get_tree().create_timer(1.0).timeout.connect(func() -> void: w.hands.work("", 0.0))


# ------------------------------------------------------------------ what lies about
func offer(p: Vector3) -> Array:
	var best := 2.1
	var out: Array = []
	for i: int in spots:
		var d: float = Vector2(p.x - spots[i].x, p.z - spots[i].z).length()
		if d < best and absf(p.y - spots[i].y) < 2.0:
			best = d
			var w: Dictionary = Data.LIST[now()["id"]]
			out = ["errand:%d" % i, w["verb"][0], w["verb"][1]]
	return out


func use(arg: String) -> void:
	var i := int(arg)
	var d := now()
	if d.is_empty() or not spots.has(i):
		return
	var w: Dictionary = Data.LIST[d["id"]]
	if str(w["work"]) != "":
		town.walker.hands.work(w["work"], 1.2)
		get_tree().create_timer(1.1).timeout.connect(func() -> void: town.walker.hands.work("", 0.0))
	else:
		Sfx.near("step_grass")
	(d["left"] as Array).assign((d["left"] as Array).filter(func(k: Variant) -> bool: return int(k) != i))
	var n: Node3D = things[i]
	var at_: Vector3 = spots[i]
	things.erase(i)
	spots.erase(i)
	_after(w["item"], n, at_)
	if (d["left"] as Array).is_empty():
		var q: Dictionary = _life().People.LIST[w["who"]]
		_finish(q["name"], w["end"])
		return
	Sfx.near("tick")
	_life().save()
	show_way()


## Some things change instead of going away: a pot has a flower in it, a feeder's full
func _after(item: String, n: Node3D, at_: Vector3) -> void:
	if not is_instance_valid(n):
		return
	var into: String = {"pot": "planted", "thirsty": "flower", "feeder": "full"}.get(item, "")
	if into != "":
		var m := _thing(into, 0)
		add_child(m)
		m.global_position = at_
		m.rotation.y = n.rotation.y
		get_tree().create_timer(90.0).timeout.connect(m.queue_free)
	n.queue_free()


func status() -> String:
	var d := now()
	if d.is_empty() or town.map != "centre":
		return ""
	var w: Dictionary = Data.LIST[d["id"]]
	return Words.pick(w["short"]) + (": %d / %d" % [int(w["n"]) - (d["left"] as Array).size(), w["n"]] if w["do"] == "collect" else "")


## [label, where]: the next thing, the shop, or whoever it's for
func target() -> Array:
	var d := now()
	if d.is_empty() or town.map != "centre":
		return []
	var l: Node = _life()
	var w: Dictionary = Data.LIST[d["id"]]
	match str(w["do"]):
		"collect":
			var p: Vector3 = town.walker.global_position
			var k: Array = spots.keys()
			k.sort_custom(func(a: int, b: int) -> bool: return spots[a].distance_to(p) < spots[b].distance_to(p))
			return [w["verb"], spots[k[0]]] if not k.is_empty() else []
		"take": return [w["short"], l.folk[w["to"]].global_position]
		"bring": return [w["short"], l.folk[w["who"]].global_position] if l.bag.has(w["food"]) else [l.Foods.SHOPS[l.Foods.LIST[w["food"]]["at"]]["name"], l.shop_at(l.Foods.LIST[w["food"]]["at"])]
	return []


func show_way() -> void:
	_life().lead(target())


## For the page "What now?"
func idea() -> Array:
	if not _open():
		return []
	var t := target()
	if not t.is_empty():
		return [Data.LIST[now()["id"]]["short"], ["You've said you'd help.", "To już obiecane."], t[1], ""]
	for id: String in today():
		if not id in done():
			var w: Dictionary = Data.LIST[id]
			var q: Dictionary = _life().People.LIST[w["who"]]
			return [w["short"], ["%s, %s, would be glad of a hand. It pays %d zł." % [q["name"], q["where"][0], w["pay"]], "%s, %s, prosi o pomoc. Do zarobienia: %d zł." % [q["name"], q["where"][1], w["pay"]]], _life().folk[w["who"]].global_position, ""]
	return []


# ------------------------------------------------------------------ laying it out
func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or town.life == null or town.walker == null or town.map != "centre":
		return
	_t = 0.6
	if _day != _life().day:
		_day = _life().day
		_lay_out()
	_look_after()


## The ! over whoever has a wish
func _look_after() -> void:
	for who: String in _life().folk:
		var want := wish_of(who) != ""
		if want == _marks.has(who):
			continue
		if not want:
			_marks[who].queue_free()
			_marks.erase(who)
			continue
		var l := Label3D.new()
		l.text = "!"
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.font_size = 130
		l.pixel_size = 0.0042
		l.modulate = Color(1.0, 0.79, 0.24)
		l.outline_size = 26
		l.outline_modulate = Color(0.11, 0.17, 0.33)
		l.position.y = 2.36
		l.visibility_range_end = 70.0
		l.layers = town.snaps.HIDE
		_life().folk[who].add_child(l)
		_marks[who] = l


func _lay_out() -> void:
	for i: int in things:
		if is_instance_valid(things[i]):
			things[i].queue_free()
	things.clear()
	spots.clear()
	var d := now()
	if d.is_empty() or Data.LIST[d["id"]]["do"] != "collect":
		return
	var w: Dictionary = Data.LIST[d["id"]]
	var all := places(w["who"], int(w["n"]), hash(d["id"]) + int(d["day"]), w["item"] == "snail")
	for q: Variant in d["left"]:
		var i := int(q)
		if i >= all.size():
			continue
		var n := _thing(w["item"], i)
		add_child(n)
		n.global_position = all[i]
		n.rotation.y = i * 2.3
		things[i] = n
		spots[i] = all[i]
	d["left"] = (d["left"] as Array).filter(func(k: Variant) -> bool: return int(k) < all.size())


## Open places round somebody: on the ground, outside, seen from where they stand, not in each other's way
func places(who: String, n: int, seed_: int, on_path := false) -> Array:          # (on_path: on something hard, if there is enough of it)
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	var o: Vector3 = _life().folk[who].global_position
	var space := get_world_3d().direct_space_state
	var out: Array = []
	for i in 500:
		if out.size() == n:
			break
		var a := r.randf() * TAU
		var far := r.randf_range(3.2, 9.0 + i * 0.03)
		var x := o.x + cos(a) * far
		var z := o.z + sin(a) * far
		var y: float = town.floor_at(x, z)
		var p := Vector3(x, y, z)
		if absf(y - town.height(x, z)) > 0.12 or absf(y - o.y) > 1.6 or y < town.river + 0.6 or town.pixel(3, x, z).r > 0.02 or out.any(func(q: Vector3) -> bool: return q.distance_to(p) < 2.4):
			continue
		if on_path and i < 400:
			var a0: Color = town.pixel(0, x, z)
			if maxf(maxf(a0.r, a0.g), maxf(a0.b, maxf(town.pixel(1, x, z).r, town.pixel(2, x, z).g))) < 0.6:
				continue
		if _life().folk.values().any(func(f: Node3D) -> bool: return f.global_position.distance_to(p) < 1.8):
			continue
		if town.rooms and town.rooms.inside(p + Vector3.UP * 0.5) != "" or not town.walker.fits(p + Vector3.UP * 0.05):
			continue
		var ray := PhysicsRayQueryParameters3D.create(o + Vector3.UP * 1.3, p + Vector3.UP * 0.7, 1)
		ray.exclude = [town.walker.get_rid()]
		if not space.intersect_ray(ray).is_empty() or not space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.0, p + Vector3.UP * 12.0, 1, [town.walker.get_rid()])).is_empty():
			continue
		out.append(p)
	return out


func _thing(item: String, i: int) -> Node3D:
	var k := Kit.new()
	var n := Node3D.new()
	var clay := Color(0.72, 0.38, 0.24)
	match item:
		"snow":
			for q: Array in [[Vector3(0, 0.10, 0), Vector3(0.62, 0.42, 0.55)], [Vector3(0.38, 0.05, 0.16), Vector3(0.42, 0.28, 0.40)], [Vector3(-0.36, 0.04, -0.12), Vector3(0.40, 0.25, 0.42)]]:
				k.ball(q[0], q[1], Color(0.95, 0.97, 1.0), Kit.SOFT, 22, 0.05)
		"feeder", "full":
			k.tube([Vector3.ZERO, Vector3(0, 1.25, 0)], 0.035, Color(0.42, 0.29, 0.18), Kit.WOOD, 9)
			k.box(Vector3(0, 1.25, 0), Vector3(0.46, 0.04, 0.38), Color(0.58, 0.40, 0.24), Kit.WOOD, 0.008)
			for e: Vector2 in [Vector2(-0.2, -0.16), Vector2(0.2, -0.16), Vector2(-0.2, 0.16), Vector2(0.2, 0.16)]:
				k.box(Vector3(e.x, 1.29, e.y), Vector3(0.03, 0.26, 0.03), Color(0.48, 0.33, 0.20), Kit.WOOD, 0.004)
			for s: float in [-1.0, 1.0]:
				k.at_ = Transform3D(Basis(Vector3.BACK, -s * 0.55), Vector3(s * 0.14, 1.60, 0))
				k.box(Vector3.ZERO, Vector3(0.36, 0.03, 0.50), Color(0.62, 0.20, 0.14), Kit.WOOD, 0.006)
			k.at_ = Transform3D()
			if item == "full":
				for j in 26:
					k.ball(Vector3(-0.16 + (j % 7) * 0.053, 1.305, -0.12 + (j / 7) * 0.075), Vector3(0.022, 0.014, 0.016), [Color(0.86, 0.72, 0.42), Color(0.20, 0.18, 0.17), Color(0.72, 0.50, 0.26)][j % 3], Kit.SOFT, 7)
		"mitten":
			var c: Color = [Color(0.86, 0.18, 0.20), Color(0.20, 0.46, 0.78), Color(0.98, 0.76, 0.18), Color(0.28, 0.62, 0.36), Color(0.72, 0.34, 0.68)][i % 5]
			k.ball(Vector3(0, 0.055, 0), Vector3(0.085, 0.05, 0.13), c, Kit.CLOTH, 18, 0.02)
			k.ball(Vector3(0.10, 0.05, 0.03), Vector3(0.035, 0.035, 0.07), c, Kit.CLOTH, 12)
			k.turn(Vector3(0, 0.02, 0.17), [[0.0001, 0.0], [0.07, 0.0], [0.075, 0.035], [0.07, 0.07], [0.0001, 0.07]], c.lightened(0.45), Kit.CLOTH, 14)
		"litter":
			match i % 3:
				0:
					k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 0.05, 0))
					k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.045, 0.0], [0.048, 0.16], [0.018, 0.22], [0.018, 0.26], [0.0001, 0.26]], Color(0.36, 0.66, 0.48), Kit.GLAZE, 16)
				1:
					k.at_ = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 0.035, 0))
					k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.033, 0.0], [0.033, 0.115], [0.026, 0.125], [0.0001, 0.125]], Color(0.84, 0.20, 0.18), Kit.METAL, 16)
				_:
					k.ball(Vector3(0, 0.06, 0), Vector3(0.12, 0.06, 0.10), Color(0.92, 0.91, 0.86), Kit.CLOTH, 9, 0.12)
			k.at_ = Transform3D()
		"pot", "planted", "thirsty", "flower":
			k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.15, 0.0], [0.20, 0.24], [0.225, 0.24], [0.225, 0.30], [0.195, 0.30], [0.185, 0.25]], clay, Kit.PAINT, 22)
			k.turn(Vector3(0, 0.262, 0), [[0.19, 0.0], [0.0001, 0.02]], Color(0.24, 0.16, 0.11), Kit.CLOTH, 16)
			if item != "pot":
				var sad := item == "thirsty"
				for j in 5:
					var a := TAU * j / 5.0
					var top := Vector3(cos(a) * (0.20 if sad else 0.10), 0.34 if sad else 0.50, sin(a) * (0.20 if sad else 0.10))
					k.tube([Vector3(cos(a) * 0.05, 0.28, sin(a) * 0.05), Vector3(cos(a) * 0.09, 0.42, sin(a) * 0.09), top], 0.009, Color(0.42, 0.52, 0.22) if sad else Color(0.26, 0.56, 0.24), Kit.CLOTH, 6)
					k.ball(top, Vector3(0.055, 0.03, 0.055), [Color(0.50, 0.26, 0.70), Color(0.98, 0.80, 0.18), Color(0.92, 0.36, 0.48)][j % 3].darkened(0.25 if sad else 0.0), Kit.SOFT, 12)
					k.ball(top + Vector3(0, 0.02, 0), Vector3(0.02, 0.02, 0.02), Color(0.98, 0.84, 0.24), Kit.SOFT, 8)
		"clover":
			for j in 4:
				var a := TAU * j / 4.0 + 0.4
				k.ball(Vector3(cos(a) * 0.055, 0.12, sin(a) * 0.055), Vector3(0.05, 0.008, 0.05), Color(0.20, 0.62, 0.24), Kit.CLOTH, 12)
			k.tube([Vector3(0, 0, 0), Vector3(0.01, 0.12, 0)], 0.008, Color(0.30, 0.60, 0.26), Kit.CLOTH, 6)
			for j in 5:
				k.ball(Vector3(cos(j * 1.9) * 0.10, 0.02, sin(j * 1.9) * 0.10), Vector3(0.035, 0.006, 0.035), Color(0.26, 0.50, 0.22), Kit.CLOTH, 8)
		"snail":
			k.limb([Vector3(-0.09, 0.018, 0), Vector3(0.0, 0.026, 0), Vector3(0.09, 0.03, 0)], [0.008, 0.024, 0.018], Color(0.72, 0.62, 0.46), Kit.GLAZE, 9)
			k.ball(Vector3(-0.01, 0.065, 0), Vector3(0.055, 0.052, 0.036), Color(0.62, 0.40, 0.20), Kit.GLAZE, 18)
			k.ball(Vector3(-0.012, 0.068, 0.012), Vector3(0.034, 0.032, 0.034), Color(0.80, 0.60, 0.34), Kit.GLAZE, 14)
			for e: float in [-0.012, 0.012]:
				k.tube([Vector3(0.09, 0.035, e), Vector3(0.11, 0.075, e * 2.0)], 0.004, Color(0.72, 0.62, 0.46), Kit.GLAZE, 5)
		"ball":
			k.ball(Vector3(0, 0.12, 0), Vector3.ONE * 0.12, [Color(0.90, 0.22, 0.20), Color(0.22, 0.50, 0.84), Color(0.98, 0.80, 0.18), Color(0.30, 0.68, 0.36), Color(0.95, 0.95, 0.93)][i % 5], Kit.GLAZE, 22)
			k.turn(Vector3(0, 0.10, 0), [[0.120, 0.0], [0.1225, 0.02], [0.120, 0.04]], Color.WHITE, Kit.GLAZE, 24)
		"leaves":
			var r := RandomNumberGenerator.new()
			r.seed = i + 3
			for j in 60:
				var a := r.randf() * TAU
				var d := sqrt(r.randf()) * 0.55
				k.at_ = Transform3D(Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(-0.6, 0.6)), Vector3(cos(a) * d, 0.02 + (0.55 - d) * 0.42 * r.randf(), sin(a) * d))
				k.ball(Vector3.ZERO, Vector3(0.075, 0.006, 0.05), [Color(0.86, 0.46, 0.12), Color(0.94, 0.70, 0.18), Color(0.66, 0.26, 0.12), Color(0.56, 0.42, 0.18)][j % 4], Kit.CLOTH, 6)
			k.at_ = Transform3D()
		"chestnut":
			k.ball(Vector3(0, 0.035, 0), Vector3(0.042, 0.034, 0.040), Color(0.42, 0.17, 0.07), Kit.GLAZE, 16)
			k.ball(Vector3(0.012, 0.058, 0), Vector3(0.020, 0.012, 0.022), Color(0.80, 0.66, 0.46), Kit.SOFT, 10)
			if i % 2 == 0:
				k.ball(Vector3(-0.09, 0.03, 0.02), Vector3(0.055, 0.035, 0.05), Color(0.52, 0.60, 0.26), Kit.SOFT, 10, 0.10)
		"paper":
			k.at_ = Transform3D(Basis(Vector3.BACK, 0.16), Vector3(0, 0.03, 0))
			k.box(Vector3.ZERO, Vector3(0.21, 0.003, 0.29), Color(0.97, 0.96, 0.92), Kit.CLOTH, 0.001)
			for j in 7:
				k.box(Vector3(-0.01, 0.0035, -0.11 + j * 0.034), Vector3(0.15 - (j % 3) * 0.02, 0.001, 0.006), Color(0.24, 0.28, 0.46), Kit.CLOTH, 0.0003)
			k.at_ = Transform3D()
	k.put(n)
	return n
