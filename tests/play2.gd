extends "res://tests/play.gd"
## Step two, played like a child plays it (--test=play2 --profile=t_play2 --part=music|chess|bread2|bread3|bike, no window): the accordion with the number keys, chess by clicking, bread rounds by bicycle along the golden trail, a
## bicycle of your own.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)
	Profile.data["life"] = {"day": 2, "money": 30, "told": {"letter": true, "how_all": true}}
	l._load()
	h.refresh()
	while not town.ways.ready_:
		await wait(0.1)
	await wait(0.5)
	match Settings.arg("part"):
		"music": await music()
		"chess": await chess()
		"bread3": await bread(3)
		"bread2": await bread(2)
		"bike": await bike()
	_end()


func music() -> void:
	w.place(l.folk["walenty"].global_position - l.folk["walenty"].global_basis.z * 5.0 + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await go(l.folk["walenty"].global_position, 2.0)
	var from := w.global_position
	await key(KEY_F)
	ok(h.page == "play" and not get_tree().paused, "F: Pan Walenty's tunes")
	var before: int = l.money
	for t in 3:
		await press("Tune%d" % (t + 1))
		var g: Control = h._page
		ok(g.tune == t and g.balls.size() > 12, "tune %d: %d notes on %d buttons" % [t + 1, g.balls.size(), g.lanes.size()])
		var most := 0.0
		for i in 60 * 60:
			await get_tree().process_frame
			most = maxf(most, l.figa._now)
			if g._over:
				break
			for q: Array in g.balls:
				if q[3] == 0 and absf(q[0] - g.now) < 0.04 or (t == 0 and q[3] == 0 and g._still > 0.2 and q == g.balls[g._next()]):
					var e := InputEventKey.new()                  # (the real key, without waiting)
					e.physical_keycode = (KEY_1 + q[1]) as Key
					e.pressed = true
					Input.parse_input_event(e)
					break
		ok(g._over and g.good == g.balls.size() and int(l.stars.get("walenty", 0)) == t + 1, "played it: %d of %d right, %d stars, Figa danced %.1f" % [g.good, g.balls.size(), int(l.stars.get("walenty", 0)), most])
		await press("Other")
	await press("Bye")
	await wait(1.0)
	ok(h.page == "card" and "bagel" in l.bag, "a present: %s" % str(l.bag))
	await key(KEY_F)
	await wait(1.0)
	ok(h.page == "card", "and the golden cup")
	await key(KEY_F)
	ok(h.page == "" and not w.frozen and w.global_position.distance_to(from) < 0.5 and l.money > before + 8, "and I'm standing where I was, with %d zł" % l.money)
	# somebody who only bangs on it
	await key(KEY_F)
	await press("Tune3")
	for i in 60 * 60:
		await get_tree().process_frame
		if h._page._over:
			break
		if i % 12 == 0:
			h._page.press(i / 12 % 7)
	ok(h._page._over and int(l.stars["walenty"]) == 3, "banging on it does no harm")
	await key(KEY_ESCAPE)
	ok(h.page == "" and not w.frozen, "Esc in the middle of it: out again")


func chess() -> void:
	w.place(l.folk["bolek"].global_position + Vector3(0, 0.3, 0) - l.folk["bolek"].global_basis.z * 2.4, 0.0)
	await wait(0.4)
	ok(w.is_on_floor(), "standing by the chess table")
	for t in 4:
		await key(KEY_F)
		var g: Control = h._page
		ok(h.page == "play" and g.level == mini(t, 2), "game %d with Pan Bolek" % (t + 1))
		var n := 0
		var before: int = l.money
		while g._over == "" and n < 150:
			n += 1
			if n == 2:                                          # help, and a move taken back
				g.help()
				ok(g._show.size() > 1, "he helps me")
				g.undo()
				ok(g.game.worth(1) == 39, "and I may take a move back")
				await get_tree().process_frame
			var m: Array = g.game.hint()
			await click(g, m[0])
			await click(g, m[1])
			for i in 60:
				await get_tree().process_frame
				if not g._busy:
					break
		ok(g._over in ["mate", "gives up"] and l.money > before, "game %d: %s after %d moves, +%d zł" % [t + 1, g._over, n, l.money - before])
		await press("Bye")
		await wait(0.8)
		if h.page == "card":
			ok("applecake" in l.bag, "a present, or the cup: %s" % str(l.bag))
			await key(KEY_F)
			await wait(0.6)
	ok(int(l.stars["bolek"]) == 3, "three stars with Pan Bolek")


func click(g: Control, s: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = g._at(s).get_center()
	g._gui_input(e)
	await get_tree().process_frame


## Rides the golden trail, as W and the mouse do
func ride_trail(fast := true) -> void:
	var stuck := 0
	var still := 0.0
	var t := 0.0
	while not l.guide.is_empty() and t < 400.0:
		t += 1.0 / 60.0
		var at: Array = l._along(w.global_position)
		var ahead: float = 3.5 + w.speed * 0.25
		var to: Vector3 = l.guide[1]
		var from: Vector3 = at[2]
		for i in range(int(at[0]) + 1, l.trail.size()):
			var d := Vector2(l.trail[i].x - from.x, l.trail[i].z - from.z).length()
			if d >= ahead:
				to = from.lerp(l.trail[i], ahead / d)
				break
			ahead -= d
			from = l.trail[i]
			to = from
		var d := to - w.global_position
		var turn: float = angle_difference(w.rotation.y, atan2(-d.x, -d.z))
		w.auto = Vector2(clampf(turn * 2.5, -1.0, 1.0), 0.35 if absf(turn) > 0.7 else 1.0)
		if w.speed < 0.4:
			still += 1.0 / 60.0
			if still > 3.0:
				stuck += 1
				print("     stuck at %.1f, %.1f" % [w.global_position.x, w.global_position.z])
				w.global_position = to + Vector3.UP * 0.3
				still = 0.0
				if stuck > 4:
					break
		else:
			still = 0.0
		await get_tree().physics_frame
	w.auto = Vector2.INF
	w.speed = 0.0
	ok(stuck == 0 and l.guide.is_empty() or stuck == 0 and l.near_person() != "", "rode there in %d s, stuck %d times" % [t, stuck])


func to_rack() -> void:
	await go(town.bikes.stands()[1][1], 1.2)
	await key(KEY_F)
	ok(w.ride == "bike", "on a borrowed bicycle")


func bread(many: int) -> void:
	l.loaves = 8
	for r in 1:
		w.place(door("bakery", 2.4), 0.0)
		await wait(0.3)
		await into("bakery")
		await key(KEY_F)
		await press("Job%d" % many)
		await key(KEY_F)
		var n: int = l.round_.size()
		var warm: float = l.warm
		await out_of("bakery")
		await to_rack()
		while l.job != "":
			var who: String = l.job
			await ride_trail()
			for i in 40:
				if l.near_person() == who:
					break
				w.global_position = w.global_position.move_toward(l.folk[who].global_position, 0.1) if l.near_person() == "" else w.global_position
				await get_tree().physics_frame
			var left: float = l.warm
			await key(KEY_F)
			ok(not who in l.round_, "bread for %s, %s (%.0f of %.0f s left)" % [who, "warm" if left > 0.0 else "cold", left, l.warm_all])
			if h.page == "card":
				await key(KEY_F)
		ok(l.hot > 0, "round %d: %d loaves, %d warm ones so far, %d zł" % [r + 1, n, l.hot, l.money])
		await key(KEY_F)
		ok(w.ride == "", "off again")
	if many == 3:                                               # (and what comes of it: the other half's business)
		return
	l.hot = 13
	l.round_ = ["ola"]
	l.warm = 50.0
	w.place(l.folk["ola"].global_position + Vector3(0, 0.2, 1.8), 0.0)
	await wait(0.3)
	await key(KEY_F)
	await wait(1.0)
	ok(int(l.stars.get("krysia", 0)) == 3, "three stars with Pani Krysia")
	for i in 4:
		if h.page == "card":
			await key(KEY_F)
			await wait(0.8)
	ok("challah" in l.bag and "poppyroll" in l.bag and h.page == "", "and her presents: %s" % str(l.bag))


func bike() -> void:
	l.money = 60
	w.place(l.folk["jozek"].global_position + Vector3(1.2, 0.2, -1.4), 0.0)
	await wait(0.3)
	var where: Array = l.offer()
	if where.is_empty() or not str(where[0]).begins_with("person"):
		await go(l.folk["jozek"].global_position, 1.3)
	await key(KEY_F)
	ok(h.page == "card", "Pan Józek offers me the blue one (%s)" % str(l.offer()))
	await press("Yes")
	ok(l.told.has("own_bike") and l.money >= 15 and l.room() == 14, "it's mine: %d zł left, room for %d things" % [l.money, l.room()])
	await go(town.bikes.left.global_position, 1.0)
	town.bikes.get_on("left")
	w.auto = Vector2(0.3, 1)
	await wait(2.0)
	await key(KEY_SPACE)
	ok(w.ride == "bike" and w.speed > 4.0 and town.bikes.own_now, "riding it: %.1f m/s" % w.speed)
	w.auto = Vector2.INF
	w.speed = 0.0
	await key(KEY_M)
	ok(h.page == "map", "the map opens on the bicycle too")
	for i in h._page._pins.size():
		if h._page._pins[i][1][0] == "The station":
			h._page.choose(i)
			break
	await press("Go")
	await wait(0.6)
	ok(w.ride == "" and w.global_position.distance_to(Vector3(401, w.global_position.y, 241)) < 3.0, "and takes me to the station, on foot")
	l.to_bed()
	await wait(3.0)
	h.go_home()
	await wait(0.4)
	await out_of("home")
	ok(town.bikes._mine != null and town.bikes._mine.visible and town.bikes._mine.global_position.distance_to(w.global_position) < 6.0, "in the morning it's by my door")
	await go(town.bikes._mine.global_position, 1.6)
	await key(KEY_F)
	ok(w.ride == "bike" and town.bikes.own_now and not town.bikes._mine.visible, "on it, and off for the day")
	# straight at a wall, and through a door
	w.auto = Vector2(0, 1)
	w.rotation.y = town.flat.global_rotation.y
	await wait(3.0)
	w.auto = Vector2.INF
	ok(w.ride == "" or town.rooms.inside(w.global_position) == "", "it doesn't come indoors")
	if w.ride == "bike":
		town.bikes.get_off()
	await wait(0.3)
	ok(w.is_on_floor() and w.fits(w.global_position), "and I stand beside it")
