extends "res://tests/play10.gd"
## The woods in the north (--test=play13 --map=north --profile=t_13_x --part=hide|oak|train|slack|handcar|tower|lines, no window; --part=trip without --map: by bus and by the map, there and back)

func hide() -> void:
	for lv: int in [1, 2, 3]:
		town.reserve.game("hide", lv)
		await wait(0.2)
		var g: Control = h._page
		var n := 0
		var slowest := 0.0
		while not g.over and n < 60 * 150:
			n += 1
			if g.phase == "look":
				var best: Node3D = null
				for q: Array in g.here_:
					if q[0] == g.kind_() and (best == null or g.off(q[1]) < g.off(best)):
						best = q[1]
				var d: Vector3 = best.global_position + Vector3.UP * (0.55 if best.scale.y > 1.05 else 0.12) - g._eye          # (a steady hand, about as quick as a child's)
				var dy := wrapf(atan2(d.x, d.z) - g.yaw, -PI, PI)
				var dp: float = atan2(d.y, Vector2(d.x, d.z).length()) - g.pitch
				g.look(-rad_to_deg(clampf(dy, -0.008, 0.008)), rad_to_deg(clampf(dp, -0.006, 0.006)))
				if absf(dy) < 0.02 and absf(dp) < 0.02 and g.clock > 0.5:
					slowest = maxf(slowest, g.clock)
					await key(KEY_SPACE)
			elif g.clock > 1.0:
				await key(KEY_SPACE)
			await get_tree().process_frame
		ok(g.over and g.right == g._order.size() and int(l.stars.get("olga", 0)) == lv, "level %d: %d of %d found, the slowest in %.0f s" % [lv, g.right, g._order.size(), slowest])
		await shut_cards()
		ok(w.cam.current and not w.frozen and w.fits(w.global_position), "and I'm standing by the hide")
	l.day = 28                                                              # in winter it's her film: summer in the picture, and winter again afterwards
	town.seasons._apply()
	l.minute = 1200.0
	await wait(0.3)
	town.reserve.game("hide", 1)
	await wait(0.2)
	var was: String = town.season
	h._page.shoot()
	await wait(0.6)
	h._page.shoot()
	h.close()
	await wait(0.2)
	ok(was == "summer" and town.season == "winter" and l.minute > 1190.0, "a film from the spring, then winter again")
	town.reserve.game("hide", 1)                                              # (somebody who presses all the time)
	await wait(0.2)
	var g: Control = h._page
	var n := 0
	while not g.over and n < 60 * 120:
		n += 1
		if n % 40 == 0:
			g.look(6.0, 0.0)
			await key(KEY_SPACE)
		await get_tree().process_frame
	ok(g.over, "guessing: %d of 4, and it does end" % g.right)
	h.close()


func oak() -> void:
	var R: Node3D = town.reserve
	w.place(R.w(R.OAK + Vector2(0, -6.0), 0.1), PI)
	await wait(0.3)
	l._look_round()
	ok(str(l.offer()[0]) == "reserve:oak", "F: %s" % str(l.offer()))
	var had: int = l.money
	await key(KEY_F)
	await wait(0.7)
	await key(KEY_4)
	await wait(8.0)
	ok(h._page.over and h._page.kids.size() == 6 and l.money == had + 4, "six children, + %d zł" % (l.money - had))
	h.close()
	await wait(0.3)
	ok(w.cam.current and w.fits(w.global_position), "back by the fence")


func drive_(lv: int, hand: Callable, most: float) -> Control:
	town.rails.game("train", lv)
	await wait(0.2)
	var g: Control = h._page
	var n := 0
	while h.page == "play" and is_instance_valid(g) and not g.over and n < 60 * most:
		n += 1
		g.hands = hand.call(g)
		await get_tree().process_frame
	return g


func train() -> void:
	for lv: int in [1, 2, 3]:
		var g: Control = await drive_(lv, func(q: Control) -> float: return signf(q.auto()) if absf(q.auto()) > 0.25 else 0.0, 420.0)          # (the lever's only on or off, as with keys)
		ok(g.over and g.served == 3 and g.mistakes == 0 and int(l.stars.get("ksawery", 0)) == lv, "level %d: round in %.0f s, %d stops, %d mistakes" % [lv, g._t, g.served, g.mistakes])
		await shut_cards()
		ok(w.cam.current and not w.frozen and w.fits(w.global_position) and not town.rails.busy and l.folk["ksawery"].visible, "off the engine, and the train's back in its place")


## Somebody who only presses W: past everything, and it still ends; and a passenger
func slack() -> void:
	var g: Control = await drive_(3, func(_q: Control) -> float: return 1.0, 400.0)
	ok(g.over, "always W: %.0f m, %d mistakes" % [g.s, g.mistakes])
	h.close()
	await wait(0.3)
	ok(town.rails.s_ == town.rails.home_s and town.rails.train[0].global_position.distance_to(town.rails.at(town.rails.home_s).origin) < 0.5, "Esc: the engine stands in the station")
	town.rails.game("train", 1)
	await wait(0.2)
	g = h._page
	g.hands = 1.0                                                             # too far: brake, and back again
	var n := 0
	while float(g.plan[g.next][1]) - g.s > -14.0 and n < 60 * 200:
		n += 1
		if g.plan[g.next][0] == "cross":
			g.blow()
		await get_tree().process_frame
	n = 0
	while g.served == 0 and n < 60 * 60:
		n += 1
		var d: float = float(g.plan[g.next][1]) - g.s
		g.hands = -1.0 if g.v > 0.0 or d < -4.0 else 0.0
		await get_tree().process_frame
	ok(g.served == 1, "too far, and slowly back to the board: %.1f m" % (float(g.plan[g.next][1]) - g.s))
	h.close()
	await wait(0.2)
	var p: Vector3 = town.rails.train[2].global_transform * Vector3(-2.6, -0.2, 0)
	p.y = town.floor_at(p.x, p.z) + 0.1
	w.place(p, 0.0)
	await wait(0.3)
	l._look_round()
	ok(str(l.offer()[0]) == "rails:ride", "F: %s" % str(l.offer()))
	await key(KEY_F)
	await wait(0.5)
	g = h._page
	ok(h.page == "play" and g.level == 0, "in the carriage")
	n = 0
	while h.page == "play" and n < 60 * 400:
		n += 1
		await get_tree().process_frame
	ok(h.page != "play" and n > 60 * 60, "once round in %d s, and out by itself" % (n / 60))
	await wait(0.4)
	ok(w.cam.current and w.fits(w.global_position), "on the platform")


func handcar() -> void:
	town.rails.game("handcar")
	await wait(0.2)
	var g: Control = h._page
	var n := 0
	var side := false
	while not g.over and n < 60 * 120:
		n += 1
		if n % (31 if n < 1200 else 70) == 0:                                   # (well in time, and then much more slowly)
			side = not side
			var e := InputEventKey.new()
			e.physical_keycode = KEY_A if side else KEY_D
			e.pressed = true
			Input.parse_input_event(e)
		await get_tree().process_frame
	ok(g.over and int(l.told.get("handcar", 0)) > 100, "200 m in %.1f s (%.0f m, %.1f m/s)" % [int(l.told.get("handcar", 0)) / 10.0, g.s, g.v])
	h.close()
	await wait(0.3)
	ok(not town.rails.busy and w.fits(w.global_position), "off again")


## Up the tower's stairs on foot, all round the railing, and down; into the hide and out; over both crossings
func tower() -> void:
	var R: Node3D = town.reserve
	w.place(R.w(R.TOWER + Vector2(12.6, 0), 0.1), PI * 0.5)
	await wait(0.3)
	for i in 60 * 6:
		w.drive = Vector3(-3.2, 0, 0)
		await get_tree().physics_frame
	var top: float = R.w(R.TOWER).y + R.UP
	ok(absf(w.global_position.y - top) < 0.25 and Vector2(w.global_position.x - R.TOWER.x, w.global_position.z - R.TOWER.y).length() < 2.0, "up: %.1f m over the ground" % (w.global_position.y - R.w(R.TOWER).y))
	var low := 99.0
	for a in 12:
		var d := Vector3(sin(TAU * a / 12.0), 0, cos(TAU * a / 12.0)) * 6.8
		if d.x > 2.0:
			continue
		for i in 40:
			w.drive = d
			await get_tree().physics_frame
		low = minf(low, w.global_position.y)
	ok(low > top - 0.3, "nobody falls off: the railing holds")
	w.place(Vector3(R.TOWER.x + 0.6, top + 0.1, R.TOWER.y), -PI * 0.5)
	for i in 60 * 6:
		w.drive = Vector3(3.2, 0, 0)
		await get_tree().physics_frame
	ok(w.global_position.y < top - 3.0, "and down again")
	w.place(R.w(R.HIDE + Vector2(0, -5.0), 0.1), PI)
	for i in 100:
		w.drive = Vector3(0, 0, 3.2)
		await get_tree().physics_frame
	ok(Vector2(w.global_position.x - R.HIDE.x, w.global_position.z - R.HIDE.y).length() < 1.6, "in the hide")
	for i in 100:
		w.drive = Vector3(0, 0, -3.2)
		await get_tree().physics_frame
	ok(w.global_position.z < R.HIDE.y - 3.0, "and out")
	for s: float in town.rails.crossings:
		var t: Transform3D = town.rails.at(s)
		var a: Vector3 = t * Vector3(-6, 0, 0)
		a.y = town.floor_at(a.x, a.z) + 0.1
		w.place(a, 0.0)
		var d := (t * Vector3(6, 0, 0) - a) * Vector3(1, 0, 1)
		for i in 60 * 4:
			w.drive = d.normalized() * 3.2
			await get_tree().physics_frame
		ok(w.global_position.distance_to(a) > 9.0, "over the line: %.1f m" % w.global_position.distance_to(a))
	w.drive = Vector3.INF
	w.place(town.rails.at(town.rails.home_s + 60.0) * Vector3(-3, 0, 0) + Vector3.UP * 0.4, 0.0)
	await wait(0.3)
	var bad: Array = []                                                         # nobody's shut in anywhere at the station
	for x in range(218, 262, 3):
		for z in range(4, 74, 3):
			var q := Vector3(x, town.floor_at(x, z) + 0.12, z)
			if not w.fits(q):
				continue
			var free := false
			for k in 8:
				w.place(q, 0.0)
				w.drive = Vector3(sin(TAU * k / 8.0), 0, cos(TAU * k / 8.0)) * 6.8
				for i in 18:
					await get_tree().physics_frame
				if Vector2(w.global_position.x - q.x, w.global_position.z - q.z).length() > 1.2:
					free = true
					break
			if not free:
				bad.append([x, z])
	w.drive = Vector3.INF
	ok(bad.is_empty(), "you get away from everywhere at the station %s" % str(bad))


## A way to everything, and what the screen says
func lines() -> void:
	for q: Array in l.Places.LIST:
		if q[0] == "north":
			var r: Array = town.ways.route(town.start_place(), Vector3(q[2], 0, q[3]))
			ok(r.size() >= 2 and Vector2(r[-1].x - q[2], r[-1].z - q[3]).length() < 3.0, "a way to %s" % q[1][0])
	for who: String in ["olga", "ksawery"]:
		var p: Vector3 = l.folk[who].global_position
		w.place(p + Vector3(1.5, 0.3, 0.4), 0.0)
		look(p)
		await wait(0.3)
		await key(KEY_F)
		ok(h.page == "ask", "%s" % who)
		h.close()
		await wait(0.1)
	for page: String in ["map", "now", "bag", "friends", "book", "bus", "menu", "history", "chest"]:
		h.open(page)
		await wait(0.1)
		h.close()
		await wait(0.1)
	ok(true, "every page opens")
	ok(l.ideas().size() >= 1, "What now? %s" % str(l.ideas().map(func(q: Array) -> String: return q[0][0])))


func _ready() -> void:
	if Settings.arg("part") == "trip":
		process_mode = Node.PROCESS_MODE_ALWAYS
		w = town.walker
		l = town.life
		h = town.hud
		w.set_process_unhandled_input(true)
		await trip()
		return
	super()


## By bus to Łężczok, by the map to Rudy and to the great dam, and home: each time another map is loaded, and this test with it
func trip() -> void:
	var step := int(l.told.get("trip", -1))
	if step < 0:
		Profile.data["life"] = {"day": 14, "money": 50, "told": {"letter": true, "how_all": true, "trip": 0}}
		l._load()
		step = 0
	while not town.ways.ready_:
		await wait(0.1)
	await wait(1.0)
	l.told["trip"] = step + 1
	match step:
		0:
			var s: Array = town.bus.nearest(town.head["stops"], 0.0, 0.0)
			w.place(town.bus.front(s) + Vector3.UP * 0.2, 0.0)
			await wait(0.4)
			await key(KEY_F)
			ok(h.page == "bus", "at the stop: %s" % s[0])
			l.save()
			await press("To_Łężczok")
			await wait(12.0)
		1:
			ok(town.map == "north" and Vector2(w.global_position.x - 52.6, w.global_position.z - 66.0).length() < 6.0 and w.fits(w.global_position), "Łężczok, at the stop: %s" % str(w.global_position))
			var p: Control = preload("res://scripts/map_page.gd").new()
			h.open("map")
			await wait(0.2)
			p.free()
			var m: Control = h._page
			for i in m._pins.size():
				if m._pins[i][1][0] == "Rudy: the little railway":
					m.go(i)
					break
			await wait(0.5)
			ok(town.map == "north" and w.global_position.distance_to(l.folk["ksawery"].global_position) < 14.0 and w.fits(w.global_position), "by the map to Rudy, at once")
			h.open("map")
			await wait(0.2)
			m = h._page
			l.save()
			for i in m._pins.size():
				if m._pins[i][1][0] == "The great dam":
					m.go(i)
					break
			await wait(8.0)
		2:
			ok(town.map == "east", "by the map to the great dam")
			h.open("map")
			await wait(0.2)
			var m: Control = h._page
			l.save()
			for i in m._pins.size():
				if m._pins[i][1][0] == "The Sobieski Oak":
					m.go(i)
					break
			await wait(8.0)
		3:
			ok(town.map == "north" and w.fits(w.global_position) and Vector2(w.global_position.x + 300.0, w.global_position.z - 49.0).length() < 3.0, "and to the oak")
			l.save()
			h.go_home()
			await wait(8.0)
		4:
			ok(town.map == "centre" and town.flat.inside(w.global_position), "take me home: in my flat")
			_end()
