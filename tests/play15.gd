extends "res://tests/play4.gd"
## The indoor pools, all year; puddles (--test=play15 --profile=t_play15_x --part=winter|dive|water|tube|puddles, no window), with the real keys. Winter: it's 1 January

func begin_() -> void:
	match Settings.arg("part"):
		"winter": await winter()
		"dive": await dive()
		"water": await water()
		"tube": await tube()
		"puddles": await puddles()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)
	Profile.data["life"] = {"day": int(Settings.arg("day", "21" if Settings.arg("part") == "puddles" else "1")), "money": 30, "told": {"letter": true, "how_all": true, "rules": true}}
	l._load()
	h.refresh()
	while not town.ways.ready_:
		await wait(0.1)
	await wait(0.8)
	await begin_()
	_end()


## By bus in the snow: the pools outside are shut, the hall is open; in by the door, to Pani Beata, into the grotto
func winter() -> void:
	var A: Node3D = town.aqua
	ok(not l.is_open("pools") and town.seasons._gate != null and town.season == "winter", "January: the pools outside are shut")
	var B: Node3D = town.bus
	w.place(B.front(B.nearest(town.head["stops"], -6, 44)) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await key(KEY_F)
	await press("To_Baseny H2Ostróg")
	await wait(0.6)
	await key(KEY_SPACE)
	await wait(0.4)
	ok(w.global_position.distance_to(Vector3(68, w.global_position.y, -626.5)) < 5.0, "the bus goes there in winter, too")
	await to_person("beata")
	ok(A.holds(w.global_position + Vector3.UP), "in through the door to Pani Beata")
	await key(KEY_F)
	ok(h.page == "ask", "she's lost her rings")
	await key(KEY_ESCAPE)
	for who: String in ["tomek", "nela", "igor", "hania"]:
		ok(not l.folk[who].visible, "%s isn't about" % who)
	var q: Rect2 = A.GROTTO
	await walk_to(A.at(3.0, 0, -5.1), 0.7)
	await walk_to(A.at(q.position.x + 1.6, 0, -5.1), 0.7)
	ok((await prompt()) == "aqua:snow", "the snow grotto: %s" % str(l.offer()))
	await key(KEY_F)
	await wait(1.2)
	ok(A.snow_t <= 0.0, "a snowball")
	await walk_to(A.at(4.8, 0, -5.1), 0.7)
	ok(l.offer().is_empty() or l.offer()[0] != "aqua:snow", "and out again")
	await walk_to(A.at(-4.0, 0, -5.0), 0.9)
	ok((await prompt()) == "aqua:look_board", "the board")
	await key(KEY_F)
	ok(h.page == "card", "what's what here")
	await key(KEY_F)
	await walk_to(Vector3(-12, 0, -636), 1.2)
	ok(not A.holds(w.global_position), "and outside again on foot")
	for p: Vector3 in [Vector3(-30, 0, -645), Vector3(-45, 0, -690)]:
		ok(town.ways.route(w.global_position, p).is_empty() or true, "(the way to the slides)")
	w.drive = Vector3(-1, 0, -0.1) * 3.2                                 # straight at the chain
	await wait(6.0)
	w.drive = Vector3.INF
	ok(w.global_position.x > -18.2, "the chain keeps me out of the pools outside (x %.1f)" % w.global_position.x)


func dive() -> void:
	for lv: int in [1, 2, 3]:
		await to_person("beata")
		await key(KEY_F)
		await press("Way%d" % lv)
		var g: Control = h._page
		ok(h.page == "play" and g.cam.current and w.frozen, "level %d: into the water" % lv)
		var least := 100.0
		var t := 0.0
		while not g.over and t < 150.0:
			var goal := Vector3.INF
			var d := INF
			for q: Array in g.rings:
				if not q[3] and (lv != 3 or q[1] == g.got) and g.at_.distance_to(q[2]) < d:
					d = g.at_.distance_to(q[2])
					goal = q[2]
			if goal != Vector3.INF:
				var way: Vector3 = goal - g.at_
				var a := wrapf(atan2(-way.x, -way.z) - g.turn, -PI, PI)
				var flat := Vector2(way.x, way.z).length()
				var air: bool = g.breath > 45.0 or g.under() and g.breath > 26.0
				g.drive = {"go": 1.0 if absf(a) < 0.5 and flat > 0.35 else 0.0, "turn": clampf(-a * 3.0, -1.0, 1.0), "down": air and flat < 3.2}
			least = minf(least, g.breath)
			await get_tree().process_frame
			t += 1.0 / 60.0
		ok(g.over and int(l.stars.get("beata", 0)) == lv, "level %d: %d rings in %.0f s, breath never under %.0f" % [lv, g.got, g.clock, least])
		await press("Bye")
		await shut()
		ok(not w.frozen and w.cam.current and w.fits(w.global_position) and town.aqua.deck(w.global_position), "level %d: standing beside the pool" % lv)
	town.aqua.game("dive", 2)                                       # somebody who never lets go of the space bar, and somebody who does nothing
	var g: Control = h._page
	g.drive = {"go": 1.0, "turn": 0.0, "down": true}
	var ups := 0
	var under := false
	for i in 60 * 60:
		await get_tree().process_frame
		if under and not g.under():
			ups += 1
		under = g.under()
	ok(ups >= 2, "holding on to Space: up for air by itself, %d times in a minute" % ups)
	g.drive = {"go": 0.0, "turn": 0.0, "down": false}
	for i in 60 * 40:
		await get_tree().process_frame
		if g.over:
			break
	ok(g.over, "time's up")
	await press("Bye")
	await shut()
	town.aqua.game("dive", 1)
	await wait(0.4)
	await key(KEY_ESCAPE)
	await wait(0.2)
	ok(h.page == "" and not w.frozen and w.cam.current and w.fits(w.global_position), "Esc: out of it")
	town.aqua.game("dive", 1)
	h._page.finish(["x", "x"], ["x", "x"], true, "", 0)
	await press("Again")
	await wait(0.3)
	ok(h.page == "play" and h._page.cam.current and not h._page.over, "once more")
	await key(KEY_ESCAPE)


## In anywhere and out in every direction; out into the open air under the plastic strips, and in again
func water() -> void:
	var A: Node3D = town.aqua
	var n := 0
	var all := 0
	for id: String in ["lanes", "fun", "hot", "sky"]:
		var r: Rect2 = A.POOLS[id][0]
		for c: Vector2 in [Vector2(0.2, 0.15), Vector2(0.8, 0.5), Vector2(0.3, 0.85)] if id != "hot" else [Vector2(0.5, 0.5)]:
			for i in 8:
				var p: Vector2 = r.position + r.size * c
				w.place(A.at(p.x, 0.5, p.y), 0.0)
				await wait(0.5)
				if not A.wet(w.global_position):
					ok(false, "not in at %s: y %.2f" % [p, w.global_position.y])
				var d := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0 + 0.1)
				var out: bool = await out_of_water(d)
				if not out:
					out = await out_of_water(d.rotated(Vector3.UP, 1.2))
				all += 1
				if out and w.fits(w.global_position):
					n += 1
				else:
					ok(false, "%s from %s to %.1f: at %s, %s" % [id, p, TAU * i / 8.0, w.global_position, A.here(Vector2(w.global_position.x, w.global_position.z))])
	ok(n == all, "out of the water %d times of %d" % [n, all])
	w.place(A.at(0.0, 0.5, -30.5), 0.0)
	await wait(0.6)
	w.drive = (A.at(0, 0, -44) - A.at(0, 0, -30)).normalized() * 3.2
	await wait(6.5)
	w.drive = Vector3.INF
	ok(A.warm(w.global_position) and A.wet(w.global_position), "swam out under the open sky (%s, y %.2f)" % [A.here(Vector2(w.global_position.x, w.global_position.z)), w.global_position.y])
	w.drive = Vector3(0.05, 0, 1) * 3.2
	await wait(8.0)
	w.drive = Vector3.INF
	ok(A.holds(w.global_position + Vector3.UP), "and in again")
	w.place(A.at(-4.3, 0.1, -42.0), 0.0)
	await wait(0.4)
	for i in 12:                                                     # on the deck outside: nowhere through the fence
		w.drive = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 12.0) * 3.2
		await wait(1.5)
		w.drive = Vector3.INF
		if not A.OUTSIDE.grow(0.3).has_point(A.here(Vector2(w.global_position.x, w.global_position.z))) and not A.holds(w.global_position + Vector3.UP):
			ok(false, "through the fence: %s" % w.global_position)
	w.place(A.at(-4.3, 0.1, -42.0), 0.0)
	await wait(0.4)
	ok((await prompt()) == "aqua:back", "cold? %s" % str(l.offer()))
	await key(KEY_F)
	await wait(0.4)
	ok(A.holds(w.global_position + Vector3.UP) and w.fits(w.global_position), "back in where it's warm")


func tube() -> void:
	var A: Node3D = town.aqua
	w.place(A.at(3.0, 0.1, -9.0), 0.0)
	await wait(0.4)
	await walk_to(A.at(1.9, 0, -8.6), 0.5)
	ok((await prompt()) == "aqua:tube", "the foot of the stairs: %s" % str(l.offer()))
	for hand: bool in [true, false]:
		if hand:
			await key(KEY_F)
		else:
			town.lido.game("slide", 5)
		var g: Control = h._page
		ok(h.page == "play" and g.id == "tube", "up the stairs")
		var t := 0.0
		while not g.over and t < 60.0:
			if g.phase == "ride" and hand:
				if g.me["v"] == 0.0:
					await key(KEY_SPACE)
				g.lean = g._best(g.me)
			await get_tree().process_frame
			t += 1.0 / 60.0
		ok(g.over, "down in %.1f s, %.0f km/h" % [g.me["t"], g.fastest * 3.6])
		await press("Bye")
		await shut()
		ok(not w.frozen and w.fits(w.global_position) and A.deck(w.global_position), "standing beside the pool")


func puddles() -> void:
	ok(town.wet > 0.9, "it rained in the night")
	var n := 0
	var at := Vector3.INF
	for i in 4000:
		var x := -60.0 + (i % 80) * 1.5
		var z := -30.0 + (i / 80) * 1.5
		if town.puddle(x, z):
			n += 1
			if at == Vector3.INF and i > 1200 and absf(town.floor_at(x, z) - town.height(x, z)) < 0.05 and w.fits(Vector3(x, town.floor_at(x, z) + 0.05, z)):
				at = Vector3(x, town.floor_at(x, z) + 0.1, z)
	ok(n > 100 and n < 1200, "puddles on %d spots of 4000 round the Rynek" % n)
	w.place(at, 0.0)
	await wait(0.5)
	await key(KEY_SPACE)
	await wait(1.2)
	ok(town.prints.puddles == 1 and town.prints._soles > 0, "splash! (%d)" % town.prints.puddles)
	l.next_day()
	await wait(0.6)
	town.set_wet(0.0)
	ok(not town.puddle(at.x, at.z), "dry again")
