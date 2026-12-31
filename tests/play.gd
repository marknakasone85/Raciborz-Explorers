extends Node
## A child plays (--test=play --profile=t_play, no window needed): presses the real keys, walks the real way, buys with the real coins. From an empty flat to all the foods there are, two nights, and a second
## start that must find everything as it was. Says where it got stuck.
var town: Node3D
var w: CharacterBody3D
var l: Node
var h: CanvasLayer
var bad := 0
static var second := false


func ok(yes: bool, what: String) -> void:
	bad += int(not yes)
	print("%s %s" % ["ok  " if yes else "BAD ", what])
	if bad > 6:
		_end()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)          # (tests leave the keyboard alone, but this one is about the keys)
	if Settings.has_arg("again"):
		await wait(0.5)
		ok(l.home.size() == sold().size() and l.day == 3 and l.told.has("letter") and l.money >= 0, "a second start finds everything: %d foods, day %d, %d zł" % [l.home.size(), l.day, l.money])
		_end()
		return
	Profile.data["life"] = {}
	l._load()
	h.refresh()
	await wait(0.6)
	ok(town.flat.inside(w.global_position) and w.is_on_floor(), "I start in my flat, standing on the floor")
	await key(KEY_N)
	ok(h.page == "now" and h._ideas.size() == 3, "N: three ideas")
	await key(KEY_1)
	ok(h.page == "" and (not l.guide.is_empty() or w.global_position.distance_to(town.flat.table()) < 3.3), "1: I'm shown the way (or I'm there already)")
	await go(town.flat.table(), 0.7)
	await key(KEY_F)
	ok(h.page == "card" and l.told.has("letter"), "F: Grandma's letter")
	l.told["how_all"] = true                                       # (the cards of instructions: play4.gd reads those)
	await key(KEY_F)
	ok(h.page == "", "F again: closed")
	for k: Array in [[KEY_M, "map"], [KEY_B, "bag"], [KEY_ESCAPE, "menu"]]:
		await key(k[0])
		var was: String = h.page
		await key(KEY_ESCAPE)
		ok(was == k[1] and h.page == "", "%s opens and closes" % k[1])
	# the bakery: a roll with the right coin, flour with too much
	await out_of("home")
	await into("bakery")
	await key(KEY_F)
	ok(h.page == "shop", "F at the bakery's counter: the shop")
	await buy("roll", [1])
	await buy("flour", [5])
	ok(l.money == 16 and l.bag == ["roll", "flour"], "bought two things, %d zł left" % l.money)
	# work until there's money for everything
	var jobs := 0
	var nights := 0
	while l.home.size() < sold().size() and jobs < 24:
		var want: Array = sold().filter(func(f: String) -> bool: return not l.has(f) and int(l.Foods.LIST[f]["price"]) <= l.money)
		if want.is_empty() and l.home.size() + l.bag.size() < sold().size() or jobs < 5:
			await into("bakery")
			if h.page != "shop":
				await key(KEY_F)
			await press("Job1")
			ok(l.job != "" and h.page == "card", "a job: bread for %s" % l.job)
			await key(KEY_F)
			var who: String = l.job
			var at: Vector3 = l.folk[who].global_position
			await out_of("bakery")
			if w.global_position.distance_to(at) > 60.0:          # (round corners: from 14 m away)
				var from := at
				for i in 16:
					var a := at + Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 16.0) * 8.0
					a.y = town.floor_at(a.x, a.z) + 0.2
					var sky := w.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3.UP, a + Vector3.UP * 60.0, 1, [w.get_rid()])).is_empty()
					if sky and w.fits(a) and not w._wall_between(a + Vector3.UP, at + Vector3.UP):
						from = a
						break
				ok(from != at, "there's a way to %s" % who)
				w.place(from, 0.0)
				await wait(0.4)
			await go(at, 2.2)
			var before: int = l.money
			await key(KEY_F)
			ok(l.job == "" and l.money > before, "%s has the bread, and I've %d zł" % [who, l.money])
			jobs += 1
			continue
		for k: String in ["bakery", "deli", "milkbar"]:
			for f: String in l.Foods.sold(k):
				if not l.has(f) and int(l.Foods.LIST[f]["price"]) <= l.money and l.bag.size() < l.BAG:
					await into(k)
					if h.page != "shop":
						await key(KEY_F)
					await buy(f, [])
			if h.page == "shop":
				await key(KEY_ESCAPE)
		await into("home")
		await go(town.flat.shelves(), 0.6)
		var n: int = l.home.size()
		await key(KEY_F)
		ok(l.home.size() > n and l.bag.is_empty(), "on the shelf: %d foods" % l.home.size())
		for i in 12:
			if h.page == "card":
				await key(KEY_F)
		ok(h.page == "", "all the cards read")
		if nights < 2:
			nights += 1
			await go(town.flat.table() + (town.flat.bed() - town.flat.table()) * Vector3(0.5, 0, 0.5), 0.6)
			await go(town.flat.bed(), 0.6)
			await key(KEY_F)
			await wait(3.0)
			ok(l.day == nights + 1 and h.page in ["", "ask"], "slept: day %d, %s" % [l.day, l.clock()])
			if h.page == "ask":                                      # (a feast: somebody needs a hand; not in this test)
				await key(KEY_ESCAPE)
			await go(town.flat.table(), 0.7)
	ok(l.home.size() == sold().size(), "every food there is: %d, after %d jobs" % [l.home.size(), jobs])
	ok(l.been.size() >= 1, "%d places found on the way" % l.been.size())
	while nights < 2:
		nights += 1
		l.to_bed()
		await wait(3.0)
		if h.page == "ask":
			await key(KEY_ESCAPE)
	l.save()
	_end()


## (what friends give you is tests/play2.gd's business)
func sold() -> Array:
	return l.Foods.ready().filter(func(f: String) -> bool: return l.Foods.LIST[f].has("price"))


func _end() -> void:
	print("RESULT %s" % ("ALL GOOD" if bad == 0 else "%d PROBLEMS" % bad))
	get_tree().quit()


func wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, false).timeout


func key(k: Key) -> void:
	for down: bool in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.keycode = k
		e.pressed = down
		Input.parse_input_event(e)
		await wait(0.12)
	await wait(0.2)


func press(nm: String) -> void:
	var b: BaseButton = h._page.find_child(nm, true, false) if h._page else null
	ok(b != null and not b.disabled, "the button %s is there" % nm) if b == null or b.disabled else null
	if b and not b.disabled:
		b.pressed.emit()
	await wait(0.15)


func buy(f: String, coins: Array) -> void:
	await press("Food_" + f)
	var price := int(l.Foods.LIST[f]["price"])
	if coins.is_empty():
		var left := price
		for c: int in [10, 5, 2, 1]:
			while left >= c:
				coins.append(c)
				left -= c
	for c: int in coins:
		await press("Coin%d" % c)
	await press("Pay")
	if not l.has(f):
		ok(false, "couldn't buy %s (%d zł, I've %d, page %s)" % [f, price, l.money, h.page])


## Walk there in a straight line, as W does. Not getting nearer for 3 s: stuck
func go(to: Vector3, near_: float) -> void:
	var best := 1e9
	var t := 0.0
	while true:
		var d := to - w.global_position
		d.y = 0.0
		if d.length() < near_:
			break
		if d.length() < best - 0.05:
			best = d.length()
			t = 0.0
		t += 1.0 / 60.0
		if t > 3.0:
			ok(false, "STUCK at %.1f, %.1f on the way to %.1f, %.1f (%.1f m short)" % [w.global_position.x, w.global_position.z, to.x, to.z, d.length()])
			print("     page '%s' frozen %s speed %.2f" % [h.page, w.frozen, w.velocity.length()])
			for k in w.get_slide_collision_count():
				var c := w.get_slide_collision(k)
				var at_: Object = c.get_collider_shape()
				print("     touches ", c.get_collider().get_path(), " at ", c.get_position(), " normal ", c.get_normal(), " ", at_.shape if at_ is CollisionShape3D else "")
			w.place(Vector3(to.x, to.y + 0.3, to.z), w.rotation.y)
			break
		w.rotation.y = atan2(-d.x, -d.z)
		w.drive = d.normalized() * minf(6.0, 1.5 + d.length() * 2.0)
		await get_tree().physics_frame
	w.drive = Vector3.INF
	await wait(0.35)


func door(k: String, out: float) -> Vector3:
	var c: Dictionary = town.rooms.shop_plan(k)
	var p: Vector2 = c["door"] - c["x"] * out
	return Vector3(p.x, town.floor_at(p.x, p.y), p.y)


func out_of(k: String) -> void:
	if h.page != "":
		await key(KEY_ESCAPE)
	if town.rooms.inside(w.global_position + Vector3.UP * 0.5) == "shop_" + k:
		await go(door(k, -1.6), 0.5)
		await go(door(k, 2.2), 0.6)


func into(k: String) -> void:
	var here: String = town.rooms.inside(w.global_position + Vector3.UP * 0.5)
	if here == "shop_" + k:
		return
	if here.begins_with("shop_"):
		await out_of(here.trim_prefix("shop_"))
	if w.global_position.distance_to(door(k, 2.2)) > 75.0:          # a long way: the map, "Take me there"
		await key(KEY_M)
		h._page.choose(0)
		await press("Go")
		ok(h.page == "" and Vector2(w.global_position.x + 6.0, w.global_position.z - 44.0).length() < 2.0, "the map took me to the Rynek")
	while not town.ways.ready_:
		await wait(0.1)
	for p: Vector3 in town.ways.route(w.global_position, door(k, 2.2)).slice(0, -1):          # (round the stalls of the Christmas market)
		await go(p, 1.0)
	await go(door(k, 2.2), 0.8)
	await go(door(k, -1.6), 0.5)
	if k != "home":
		await go(town.rooms._counter(k), 0.8)
