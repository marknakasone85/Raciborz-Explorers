extends "res://tests/play2.gd"
## Step three, played with the real keys (--test=play3 --profile=t_play3_x --part=zoo|mushrooms|maze (--map=east) | photo|strays|hedgehogs|bus, no window).

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)
	Profile.data["life"] = {"day": l.first_day(), "money": 30, "told": {"letter": true, "how_all": true}}
	l._load()
	h.refresh()
	while not town.ways.ready_:
		await wait(0.1)
	await wait(0.5)
	if has_method(str(Settings.arg("part"))):
		await call(Settings.arg("part"))
	else:
		await call("feast", str(Settings.arg("part")))          # (playyear.gd)
	_end()


## To somebody or something, along the paths, on foot
var run := 3.9                                                         # how fast on long ways (playyear.gd runs)
func walk_to(p: Vector3, near := 1.6, secs := 200.0) -> void:
	var way: Array = town.ways.route(w.global_position, p)
	var stuck := 0
	for q: Vector3 in way + [p]:
		var t := 0.0
		var from := w.global_position
		var still := 0.0
		while Vector2(q.x - w.global_position.x, q.z - w.global_position.z).length() > (near if q == p else 0.7) and t < secs:
			var d := Vector3(q.x - w.global_position.x, 0, q.z - w.global_position.z)
			w.drive = d.normalized() * (3.9 if way.size() < 12 or w.global_position.distance_to(p) < 25.0 else run)
			w.rotation.y = atan2(-d.x, -d.z)
			t += 1.0 / 60.0
			still = still + 1.0 / 60.0 if from.distance_to(w.global_position) < 0.02 else 0.0
			from = w.global_position
			if h.page != "":                                       # (somebody's given me something on the way: the game waits)
				w.drive = Vector3.INF
				return
			if still > 2.0:
				stuck += 1
				print("     stuck at %.1f, %.1f on the way to %.1f, %.1f" % [w.global_position.x, w.global_position.z, q.x, q.z])
				break
			await get_tree().physics_frame
	w.drive = Vector3.INF
	w.velocity = Vector3.ZERO
	await wait(0.25)
	if stuck > 0:
		ok(false, "stuck %d times" % stuck)


func to_person(who: String) -> void:
	var f: Node3D = l.folk[who]
	await walk_to(f.global_position, 2.2)
	ok(l.near_person() == who, "beside %s" % who)


func shut() -> void:
	for i in 5:
		if h.page == "card":
			await key(KEY_F)
		await wait(0.6)


## F until something's done, standing still: what it says before
func prompt() -> String:
	await wait(0.25)
	l._look_round()
	var o: Array = l.offer()
	return str(o[0]) if not o.is_empty() else ""


func zoo() -> void:
	var F: Node3D = town.forest
	w.place(town.bus.front(town.bus.OWN) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await to_person("ania")
	await key(KEY_F)
	ok(h.page == "ask", "Pani Ania asks what I'd like to do")
	await press("Way1")
	ok(F.task == "feed" and int(l.pocket["feed"]) == 5, "feeding, with a handful")
	for n in 9:
		if F.task != "feed":
			break
		var best: Node3D = null
		for a: Node3D in F.beasts:
			if a.kind in ["goat", "sheep"] and a.fed < 1 and (best == null or a.global_position.distance_to(w.global_position) < best.global_position.distance_to(w.global_position)):
				best = a
		await walk_to(best.global_position, 1.7)
		if (await prompt()) == "forest:feed":
			await key(KEY_F)
			await wait(1.8)
	ok(int(l.stars.get("ania", 0)) == 1, "five fed: a star, %d zł" % l.money)
	await to_person("ania")
	await key(KEY_F)
	await press("Way2")
	ok(F.runaways.size() == 3, "three rabbits are out")
	for n in 3:
		await walk_to(F.runaways[0].global_position, 1.2)
		for i in 8:
			if (await prompt()) == "forest:rabbit":
				break
			await walk_to(F.runaways[0].global_position, 1.0)
		await key(KEY_F)
		ok(F.carried != null, "rabbit %d in my arms" % (n + 1))
		await walk_to(F.ground(F.HUTCH.x, F.HUTCH.y + 2.4), 0.9)
		await key(KEY_F)
		ok(F.carried == null, "and at home")
	await shut()
	ok(int(l.stars["ania"]) == 2 and "acacia" in l.bag, "two stars, acacia honey")
	await to_person("ania")
	await key(KEY_F)
	await press("Way3")
	for i in 6:
		await press("Answer%d" % (h._page.answers.find(h._page.Animals.LIST[h._page.asked[i]]["eats"]) + 1))
		await press("Next")
	await press("Bye")
	await shut()
	ok(int(l.stars["ania"]) == 3 and h.page == "", "three stars, %d zł" % l.money)
	ok(l.seen.size() >= 2 and l.seen.has("goat"), "and in my animal book: %s" % str(l.seen.keys()))
	w.place(F.ground(F.MACHINE.x + 1.0, F.MACHINE.y + 1.0) + Vector3.UP * 0.2, 0.0)
	var before: int = int(l.pocket.get("feed", 0))
	ok((await prompt()) == "forest:machine", "the machine")
	await key(KEY_F)
	ok(int(l.pocket["feed"]) == before + 5, "gives me more")
	await key(KEY_K)
	ok(h.page == "book", "K: the book")
	await press("Animal_goat")
	await key(KEY_K)
	ok(h.page == "", "and shut again")


func mushrooms() -> void:
	var F: Node3D = town.forest
	w.place(F.ground(430, -1668) + Vector3.UP * 0.2, 0.0)
	for lv in 3:
		await to_person("hela")
		await key(KEY_F)
		await shut()
		for n in 6:
			var c: Array = F.caps[0]
			for q: Array in F.caps:
				if q[1].distance_to(w.global_position) < c[1].distance_to(w.global_position):
					c = q
			await walk_to(c[1], 1.1)
			ok((await prompt()) == "forest:cap", "a mushroom: %s" % c[0])
			await key(KEY_F)
		await to_person("hela")
		await key(KEY_F)
		ok(h.page == "play", "level %d: she looks at them" % (lv + 1))
		var g: Control = h._page
		for i in g.caps.size():
			await press("Keep" if g.Mushrooms.LIST[g.caps[i]]["kind"] == "good" else "Leave")
			await press("Next")
		await press("Bye")
		await shut()
		ok(int(l.stars["hela"]) == lv + 1, "%d stars, %d zł, basket %s" % [lv + 1, l.money, str(l.bag)])
	for q: Array in F.PATCHES:
		if not F.ripe(q[0]):                                              # (nuts only in autumn: then)
			ok(q[0] == "hazelnuts" and l.day == 14, "%s: not yet in July" % q[0])
			await walk_to(F.ground(q[1].x, q[1].y), 1.9)
			ok((await prompt()) == "forest:bush", "but the bush says when")
			await key(KEY_F)
			l.day = 21
			F.new_day()
		await walk_to(F.ground(q[1].x, q[1].y), 1.9)
		ok((await prompt()) == "forest:patch", str(q[0]))
		await key(KEY_F)
		ok(q[0] in l.bag or l.bag.size() >= l.room(), "picked, or no room (%d)" % l.bag.size())


func maze() -> void:
	var F: Node3D = town.forest
	w.place(F.ground(462, -1912) + Vector3.UP * 0.2, 0.0)
	for n in 3:
		await to_person("stefan")
		await key(KEY_F)
		await press("Way%d" % (n + 1))
		ok(F.flags.size() == [1, 3, 1][n], "maze %d" % (n + 1))
		if n == 2:                                                   # round the outside doesn't count
			var was := w.global_position
			w.place(F.flags[0][0] + Vector3.UP * 0.2, 0.0)
			await wait(0.4)
			ok(F.flags.size() == 1 and F.task == "maze3", "not round the outside")
			w.place(was, 0.0)
			await wait(0.3)
			await walk_to(F.ground(501.6, -1916.0), 1.2)              # (the way there on foot leads round the hedges: by the middle, then)
		for i in 4:
			if F.flags.is_empty():
				break
			await walk_to(F.flags[0][0], 1.2)
			await wait(0.2)
		await shut()
		ok(int(l.stars.get("stefan", 0)) == n + 1, "%d stars after %d s" % [n + 1, int(F.clock)])
	ok("gingerbread" in l.bag, "a gingerbread heart")


func aim(at: Vector3) -> void:
	var d: Vector3 = at - w.cam.global_position
	w.rotation.y = atan2(-d.x, -d.z)
	w._pitch = atan2(d.y, Vector2(d.x, d.z).length())
	w.cam.rotation.x = w._pitch
	await wait(0.2)


func photo() -> void:
	var S: Node3D = town.snaps
	S.forget_all()
	await key(KEY_C)
	ok(not S.up and not l.guide.is_empty(), "no camera yet: they show me where to get one")
	w.place(door("photo", 2.4), 0.0)
	await wait(0.3)
	await into("photo")
	await key(KEY_F)
	l.money = 60
	await press("Way1")
	await press("Gear_camera")
	ok(l.told.has("camera") and town.gear.with_me("camera") and l.money == 36, "I've bought one from Pan Edek")
	l.money = 20
	await key(KEY_ESCAPE)
	await key(KEY_F)
	ok(h.page == "photos", "his counter, with nothing to sell")
	await key(KEY_ESCAPE)
	await out_of("photo")
	var bird: Node3D = town.critters.beasts[0]
	bird.calm = true
	bird.doing = "stand"
	w.place(bird.global_position + Vector3(-1.7, 0.1, 1.2), 0.0)
	await wait(0.3)
	await key(KEY_C)
	await wait(0.5)
	ok(S.up and S._finder != null and not h._over.visible, "C: the camera's at my eye")
	for i in 9:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP
		e.pressed = true
		S.handle(e)
	ok(S.zoom > 2.0, "the wheel brings it nearer: %.1f" % S.zoom)
	await aim(bird.global_position + Vector3.UP * 0.13)
	print("ok       ", S.judge(), " ", bird.doing, " ", bird.pace)
	await key(KEY_SPACE)
	await wait(0.2)
	ok(S.album.size() == 1 and S.album[0]["key"] == "animal:pigeon" and S.album[0]["stars"] == 3, "a pigeon: %s" % str(S.album))
	ok(l.seen.has("pigeon"), "and in the book as well")
	await key(KEY_SPACE)
	await wait(0.2)
	S.zoom = 1.0
	S._fov()
	l.minute = 1246                                                 # (golden in July: the sun goes down at 20:55)
	l.paint_sky()
	w.place(Vector3(-6, town.floor_at(-6, 44) + 0.1, 44), 0.0)
	await wait(0.2)
	await key(KEY_SPACE)
	await wait(0.2)
	ok(S.album[-1]["key"] == "place:The Rynek" and S.album[-1]["gold"], "the Rynek in golden light: %s" % str(S.album[-1]))
	w.place(Vector3(172, town.floor_at(172, -262) + 0.1, -262), 0.0)
	await aim(w.cam.global_position + town.sun.global_basis.z * 100.0 - Vector3.UP * 6.0)
	await key(KEY_SPACE)
	await wait(0.2)
	ok(S.album[-1]["key"] == "sunset" and S.album[-1]["stars"] == 3, "a sunset: %s" % str(S.album[-1]))
	await key(KEY_M)
	ok(not S.up and h.page == "map" and is_equal_approx(w.cam.fov, Settings.fov), "M: camera down, map open")
	await key(KEY_ESCAPE)
	ok(h._over.visible, "everything's back on the screen")
	await key(KEY_C)
	await wait(0.4)
	await key(KEY_ESCAPE)
	ok(not S.up and h.page == "", "Esc only puts the camera away")
	w.place(door("photo", 2.4), 0.0)
	await wait(0.3)
	await into("photo")
	await key(KEY_F)
	var before: int = l.money
	for q: Dictionary in S.album.duplicate():
		var worth: int = S.worth(q)
		var had: int = l.money
		await press("Photo%d" % q["id"])
		ok(q["sold"] and l.money == had + worth, "sold %s for %d zł" % [q["key"], worth])
	ok(S.bought == 4 and l.money > before + 15, "four sold: %d zł more" % (l.money - before))
	ok(int(l.stars.get("photo", 0)) == 1, "a star with Pan Edek")
	await key(KEY_ESCAPE)
	await key(KEY_P)
	ok(h.page == "album", "P: the album")
	await press("Photo3")
	await press("Hang")
	ok(S.of(3)["hung"] and town.flat._hung.size() == 1, "one hangs over my bed")
	await press("Photo2")
	await press("Bin")
	ok(S.of(2).is_empty() and S.album.size() == 3, "and one's in the bin")
	await key(KEY_P)
	for i in 30:                                                  # more than fit
		S.toggle()
		S.up = true
		S.album.append({"id": S._next, "key": "", "stars": 0, "gold": false, "many": false, "day": 1, "sold": false, "hung": false})
		S._next += 1
		if S.album.size() >= S.MOST:
			break
	S.lower()
	ok(S._room() and S.album.size() == S.MOST - 1 and not S.of(3).is_empty(), "a full album makes room, and keeps what hangs on the wall")
	var was: Dictionary = S.pack().duplicate(true)
	S.unpack(JSON.parse_string(JSON.stringify(was)))
	ok(S.album.size() == was["album"].size() and S.of(3)["hung"] and S.best.size() == 3, "saved and read again")
	S.unpack({"album": [{"id": -4, "key": "animal:dragon"}, 7, {"key": "place:The Rynek", "stars": 99}], "sold": {"x": 3}, "bought": 900})
	ok(S.album.size() == 1 and S.album[0]["stars"] == 3 and S.bought == S.A_DAY, "and rubbish in the file does no harm")
	S.forget_all()


func strays() -> void:
	var C: Node3D = town.critters
	w.place(l.folk["magda"].global_position + Vector3(3, 0.2, 2), 0.0)
	await wait(0.3)
	for day in 3:
		for i in 2:
			await to_person("magda")
			await key(KEY_F)
			ok(int(l.pocket.get("kibble", 0)) > 0 and not l.guide.is_empty(), "Pani Magda gives me food for it")
			var a: Node3D = C.strays[0][0]
			for i2 in 12:                                          # (the walk there is roads.gd's business)
				var o2 := Vector3(4, 0.3, 0).rotated(Vector3.UP, i2 * 0.52)
				w.place(a.global_position + o2, 0.0)
				if w.fits(w.global_position) and not w._wall_between(a.global_position + Vector3.UP, w.global_position + Vector3.UP):
					break
			await wait(0.3)
			await walk_to(a.global_position, 1.8)
			ok((await prompt()) == "critters:stray", "%s: %s" % [a.kind, str(l.offer())])
			await key(KEY_F)
			await wait(2.6)
			ok(C.friend == a and a.doing == "follow", "it comes with me (%s, %s, page %s, %.1f m, %s)" % [a.doing, C.friend, h.page, a.global_position.distance_to(w.global_position), l.pocket])
			w.place(l.folk["magda"].global_position + Vector3(12, 0.3, 4), 0.0)
			a.global_position = w.global_position + Vector3(1.5, 0, 1)
			await to_person("magda")
			for t in 12:
				if C.friend == null:
					break
				await wait(0.4)
			ok(C.friend == null, "handed over: %d" % int(l.told.get("rescued", 0)))
			await shut()
		l.day += 1
		l.today.clear()
		await wait(0.5)
	ok(int(l.stars["magda"]) == 3 and l.told.has("dog") and town.flat._dog != null, "three stars, and Burek lives with me")


func hedgehogs() -> void:
	var C: Node3D = town.critters
	w.place(l.folk["lila"].global_position + Vector3(2, 0.2, 2), 0.0)
	await wait(0.3)
	await to_person("lila")
	await key(KEY_F)
	await key(KEY_F)
	for n in 3:
		for i in 12:
			if C._enough():
				break
			var best: Array = []
			for b: Array in C.bits:
				if int(l.pocket.get(b[0], 0)) < (C.STICKS if b[0] == "stick" else C.LEAVES) and (best.is_empty() or b[1].distance_to(w.global_position) < best[1].distance_to(w.global_position)):
					best = b
			if best.is_empty():
				ok(false, "nothing left to gather")
				break
			await walk_to(best[1], 0.9)
			ok((await prompt()) == "critters:bit", str(best[0]))
			await key(KEY_F)
		await walk_to(l.guide[1] if not l.guide.is_empty() else Vector3(C.CORNERS[n].x, 0, C.CORNERS[n].y), 1.6)
		ok((await prompt()) == "critters:house", "a quiet corner")
		await key(KEY_F)
		await wait(2.2)
		await shut()
		ok(C._houses.size() == n + 1 and int(l.stars["lila"]) == n + 1, "house %d stands, %d zł" % [n + 1, l.money])
	l.minute = 1310
	await wait(0.6)
	ok(C.hogs.size() == 3, "after dark they come")
	await walk_to(C.hogs[0].global_position, 2.0)
	await aim(C.hogs[0].global_position)
	await wait(1.8)
	ok(l.seen.has("hedgehog"), "one's in my book")
	# ducks and grain
	l.minute = 700
	w.place(Vector3(C.GRAIN[1].x + 1.0, town.floor_at(C.GRAIN[1].x + 1.0, C.GRAIN[1].y) + 0.2, C.GRAIN[1].y), 0.0)
	ok((await prompt()) == "critters:grain", "the box of grain")
	await key(KEY_F)
	ok(int(l.pocket["grain"]) == 5, "five handfuls")
	await walk_to(Vector3(-184.5, 0, 772.0), 0.8)
	ok((await prompt()) == "critters:throw" or (await prompt()) == "critters:grain", "by the pond: %s" % str(l.offer()))
	w.place(Vector3(-184.0, town.floor_at(-184.0, 775.0) + 0.2, 775.0), 1.5)
	ok((await prompt()) == "critters:throw", "throw some")
	await key(KEY_F)
	await wait(2.0)
	ok(int(l.pocket["grain"]) == 4, "in it goes")


func bus() -> void:
	var B: Node3D = town.bus
	for i in B.TO.size():
		var q: Array = B.TO[i]
		if q[0] != town.map:
			continue
		var stop: Array = B.nearest(town.head["stops"], q[2], q[3])
		w.place(B.front(stop) + Vector3.UP * 0.2, 0.0)
		await wait(0.3)
		ok(w.is_on_floor() and w.fits(w.global_position) and (await prompt()) == "bus:page", "at the stop %s" % stop[0])
	w.place(B.front(B.nearest(town.head["stops"], -6, 44)) + Vector3.UP * 0.2, 0.0)
	var had: int = l.money
	await key(KEY_F)
	ok(h.page == "bus", "where to?")
	await press("To_Dworzec")
	ok(B.riding and l.money == had - 2, "on the bus, 2 zł")
	var from: Vector3 = B._bus.global_position
	await wait(5.0)
	ok(B.riding and B._bus.global_position.distance_to(from) > 20.0, "it's going: %d m so far" % B._bus.global_position.distance_to(from))
	await wait(7.0)
	ok(not B.riding and h.page == "" and w.global_position.distance_to(Vector3(281, w.global_position.y, 125)) < 25.0 and w.is_on_floor(), "and I'm at the station")
	l.money = 0
	await key(KEY_F)
	await press("To_Zamek")
	await wait(1.0)
	await key(KEY_SPACE)
	ok(not B.riding and not w.frozen and l.money == 0, "without money he takes me too; Space: there at once")
	w.place(B.front(B.nearest(town.head["stops"], -6, 44)) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	if h.page == "":
		await key(KEY_F)
	h._then = Callable()
	ok(h._page.find_child("To_Arboretum", true, false) != null, "and to the arboretum: %s" % str(h.page))
	h.close()
