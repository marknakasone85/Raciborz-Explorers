extends "res://tests/play10.gd"
## The watchman's round, the town wall and Tworków (--test=play14 --profile=t_14_x --part=tower|bricks|rub|ring, no window; --map=south --part=dama|dama2|dama3|clock|climb|lost|places; --part=trip: by bus and by the map, there and back)

func _wait_for(g: Control, what: String, secs := 30.0) -> bool:
	var n := 0
	while is_instance_valid(g) and g.phase != what and not g.over and n < 60 * secs:
		n += 1
		await get_tree().process_frame
	return is_instance_valid(g) and g.phase == what


func tower() -> void:
	var mask: int = town.sun.light_cull_mask
	for lv: int in [1, 2, 3]:
		town.walls.game("tower", lv)
		await wait(0.3)
		var g: Control = h._page
		ok(g.things_.size() == g.MANY[lv] and l.mood > 0.0, "level %d: %d things by lantern light" % [lv, g.things_.size()])
		var kinds: Array = []
		for r in int(g.ROUNDS[lv]):
			await wait(0.8)
			await key(KEY_SPACE)
			ok(await _wait_for(g, "find", 6.0), "he's back")
			await wait(0.4)
			kinds.append(g.change[0])
			var spots: Array = g.things_.values().map(func(q: Dictionary) -> Vector3: return q["spot"])
			ok(spots.size() == spots.reduce(func(a: Array, p: Vector3) -> Array: return a if p in a else a + [p], []).size(), "nothing stands inside something else")
			for p: Vector3 in g.answer:
				if not Rect2(Vector2(20, 60), g.size - Vector2(40, 160)).has_point(g.on_screen(p)):
					ok(false, "can't be seen: %s" % p)
			g.pick(g.on_screen(g.answer[0]))
			ok(g.phase == "told", "%s: %s" % [g.change[0], g._line()[0]])
			await wait(0.8)
			await key(KEY_SPACE)
		ok(await _wait_for(g, "top", 4.0) and int(l.stars.get("baltazar", 0)) == lv - 1, "up on the roof (%s)" % ", ".join(kinds))
		await wait(7.5)
		ok(g.over and int(l.stars.get("baltazar", 0)) == lv, "level %d: the star" % lv)
		h.close()
		await wait(0.2)
		await shut_cards()
		ok(w.cam.current and not w.frozen and w.fits(w.global_position) and l.mood < 0.0 and town.sun.light_cull_mask == mask, "back before the tower, and it's day again")
	town.walls.game("tower", 2)                                               # somebody who clicks anywhere
	await wait(0.2)
	var g: Control = h._page
	var n := 0
	while not g.over and n < 60 * 100:
		n += 1
		if n % 45 == 0:
			if g.phase == "find":
				g.pick(g.on_screen((g.STAND + g.HOOKS)[(n / 45) % 17]))
			else:
				await key(KEY_SPACE)
		await get_tree().process_frame
	ok(g.over, "clicking about: it ends, %d lanterns left" % g.lives)
	h.close()
	await wait(0.2)
	town.walls.game("tower", 1)
	await wait(0.3)
	town.walls.game("tower", 0)                                              # one after another; then only the roof
	await wait(0.4)
	ok(h._page.cam.current and l.mood < 0.0 and h._page.phase == "top", "only up on the roof")
	await key(KEY_SPACE)
	await wait(0.3)
	ok(h.page == "" and w.cam.current, "and down again")


func bricks() -> void:
	for lv: int in [1, 2, 3]:
		for go in 6:
			town.walls.play(lv)
			await get_tree().process_frame
			var g: Control = h._page
			var many := 0
			while not g.over and many < 200:
				many += 1
				var a: Array = g.answer()
				if a.is_empty() and g.now_() >= 0:
					ok(false, "level %d: no brick fits" % lv)
					break
				if not a.is_empty():
					g.lay(a[0])
				await get_tree().process_frame
			if go == 0:
				ok(g.over and int(l.stars.get("cecylia", 0)) == lv and g.lives == 5, "level %d: the hole's filled" % lv)
			elif not g.over:
				ok(false, "level %d, once more: not filled" % lv)
			h.close()
			await get_tree().process_frame
			await shut_cards()
	for go in 12:                                                             # a child who tries this and that, and takes one away when nothing fits
		town.walls.play(3)
		await get_tree().process_frame
		var g: Control = h._page
		var rng := RandomNumberGenerator.new()
		rng.seed = go
		var n := 0
		while not g.over and n < 900:
			n += 1
			var good: Array = g.pieces().filter(func(k: String) -> bool: return g.wrong(k) == "")
			if good.is_empty():
				for i in 1 + rng.randi() % 3:
					g.back()
			else:
				g.lay(good[rng.randi() % good.size()])
			await get_tree().process_frame
		if not g.over or g.lives < 5:
			ok(false, "try-out %d: stuck after %d" % [go, n])
		h.close()
		await get_tree().process_frame
		await shut_cards()
	ok(true, "trying about in level 3: always finished")
	town.walls.play(1)
	await wait(0.1)
	var g: Control = h._page
	for i in 40:
		if not g.over:
			g.lay("short")
		await get_tree().process_frame
	ok(g.over, "only short ones: five are broken, and it says so")
	h.close()
	for lv: int in [1, 2, 3]:
		town.walls.play(lv)
		await wait(0.1)
		await key(KEY_1)
		ok((h._page.courses[0]["laid"] as Array).size() + 5 - h._page.lives == 1 or h._page._msg_t > 0.0, "key 1 does something")
		h._page.click(h._page.pile(0).get_center(), false)
		h.close()


func rub() -> void:
	var W: Node3D = town.walls
	for i in W.ALL.size():
		var id: String = W.ALL[i]
		var p: Vector3 = W.where(id)
		var r: Array = town.ways.route(town.start_place(), p)
		var gap := 99.0 if r.size() < 2 else Vector2(r[-1].x - p.x, r[-1].z - p.z).length()
		ok(r.size() > 2 and gap < 2.6, "a way to %s (%.1f m)" % [id, gap])
		w.place(p + Vector3.UP * 0.1, W._tiles[id].basis.get_euler().y)
		await wait(0.15)
		ok(w.fits(w.global_position), "room to stand")
		l._look_round()
		ok(l._offers().any(func(q: Array) -> bool: return q[0] == "walls:" + id), "F: %s" % str(l.offer()))
		W.use(id)
		await wait(0.1)
		var g: Control = h._page
		if i % 2 == 0:                                                         # with the mouse, up and down
			var n := 0
			while not g.over and n < 400:
				g.rub(Vector2(2 + (n * 5) % 60, 2.0), Vector2(5 + (n * 5) % 60, 62.0))
				n += 1
		else:                                                                  # Space
			var n := 0
			while not g.over and n < 60 * 20:
				n += 1
				g.rub(g._snake(n / 60.0 * 0.16 - 0.0027), g._snake(n / 60.0 * 0.16))
				await get_tree().process_frame
			ok(g.over, "with Space: %.0f s" % (n / 60.0))
		await wait(2.0)
		ok(id in W.have() and h.page == "card", "%d found" % W.have().size())
		await shut_cards()
		ok(int(l.stars.get("walls", 0)) == (2 if i >= 5 else (1 if i >= 2 else 0)), "stars: %d" % int(l.stars.get("walls", 0)))
	for who: String in ["cecylia", "baltazar"]:
		var q: Vector3 = l.folk[who].global_position
		var r: Array = town.ways.route(town.start_place(), q)
		ok(r.size() > 2 and Vector2(r[-1].x - q.x, r[-1].z - q.z).length() < 3.0, "a way to %s" % who)
	h.open("map")
	await wait(0.3)
	h.close()


func ring() -> void:
	l.told["walls"] = town.walls.ALL.duplicate()
	town.walls._ring()
	await wait(0.1)
	var g: Control = h._page
	for i in g.OFF.size():
		g.click(g.at(g.OFF[i][0]), false)
		ok(g._miss == i and g.way.size() == 1, "peg %d is wrong: %s" % [i, g._msg[0].substr(0, 40)])
	for i in g.ON.size():
		for j in g.OFF.size():
			if g.peg(i).distance_to(g.at(g.OFF[j][0])) < 40.0:
				ok(false, "pegs too close: %d and %d" % [i, j])
		if g.peg(i).distance_to(g.peg((i + 1) % g.ON.size())) < 40.0:
			ok(false, "pegs too close: %d and the next" % i)
	g.click(g.peg(5), false)
	ok(g.way.size() == 1, "not past the others")
	for k in range(g.ON.size() - 1, -1, -1):                                   # the other way round, why not
		g.click(g.peg(k), false)
	await wait(2.8)
	ok(g.over and l.told.has("ring"), "right round")
	h.close()
	await shut_cards()
	h.open("map")
	await wait(0.3)
	ok(h.page == "map", "and it's on the map")
	h.close()
	var len_ := 0.0
	var R: Array = town.walls.RING
	for i in R.size():
		len_ += R[i].distance_to(R[(i + 1) % R.size()])
	ok(len_ > 1500.0 and len_ < 2000.0, "the ring is %.0f m long (about 1750)" % len_)


# ------------------------------------------------------------------ Tworków
func _seek(lv: int) -> void:
	var C: Node3D = town.castle
	w.place(Vector3(2.0, town.floor_at(2.0, 26.0) + 0.1, 26.0), 0.0)
	await wait(0.2)
	C.start(lv)
	var places := {}
	var way: Array = []
	var goal := -1
	var n := 0
	var stuck := 0
	var last := w.global_position
	while C.task > 0 and n < 60 * 320:
		n += 1
		if C._show_t >= 0.0 or C.here_ < 0:
			w.drive = Vector3.ZERO
			goal = -1
		else:
			if goal != C.here_ or n % 240 == 0:
				goal = C.here_
				places[goal] = true
				way = town.ways.route(w.global_position, C._spot(goal))
				if way.size() < 2:
					way = [w.global_position, C._spot(goal)]
			while way.size() > 1 and Vector2(way[0].x - w.global_position.x, way[0].z - w.global_position.z).length() < 0.9:
				way.pop_front()
			var d: Vector3 = way[0] - w.global_position
			w.drive = Vector3(d.x, 0, d.z).normalized() * 4.2
			w.rotation.y = lerp_angle(w.rotation.y, atan2(-d.x, -d.z), 0.15)
			if n % 60 == 0:
				stuck = stuck + 1 if last.distance_to(w.global_position) < 0.4 else 0
				last = w.global_position
				if stuck > 5:
					ok(false, "stuck at %s on the way to %s" % [w.global_position, C.HIDES[goal][2][0]])
					break
		await get_tree().physics_frame
	w.drive = Vector3.INF
	w.velocity = Vector3.ZERO
	await wait(0.2)
	ok(int(l.stars.get("klementyna", 0)) == lv, "level %d: found %d times in %d s: %s" % [lv, C.NEED[lv], n / 60, ", ".join(places.keys().map(func(i: int) -> String: return C.HIDES[i][2][0]))])
	await shut_cards()
	ok(l.mood < 0.0 and C.candle == null and not C.lady.visible and w.fits(w.global_position), "day again, the candle's out")


func dama() -> void:
	await _seek(1)


func dama2() -> void:
	l.stars["klementyna"] = 1
	await _seek(2)


func dama3() -> void:
	l.stars["klementyna"] = 2
	await _seek(3)


## Every hiding place: a way there, room for her, and she isn't seen from the middle of the courtyard; and giving up
func lost() -> void:
	var C: Node3D = town.castle
	w.place(Vector3(0, C.Y + 0.1, 8), 0.0)
	await wait(0.3)
	var space := town.get_world_3d().direct_space_state
	for i in C.HIDES.size():
		var p: Vector3 = C._spot(i)
		var r: Array = town.ways.route(Vector3(0, C.Y, 60), p)
		var gap := 99.0 if r.size() < 2 else Vector2(r[-1].x - p.x, r[-1].z - p.z).length()
		ok(gap < 2.6 and w.fits(p + Vector3.UP * 0.1), "a way to her %s (%.1f m)" % [C.HIDES[i][2][0], gap])
		var q := PhysicsRayQueryParameters3D.create(Vector3(0, C.Y + 1.7, 16), p + Vector3.UP * 1.3, 1, [w.get_rid()])
		if space.intersect_ray(q).is_empty():
			ok(false, "seen at once: %s" % C.HIDES[i][2][0])
	C.start(1)
	await wait(0.5)
	C.clock = 0.1
	await wait(0.5)
	ok(C.task == 0 and h.page == "card" and l.mood < 0.0, "the candle burns down: it says so")
	await shut_cards()
	C.start(2)
	await wait(0.3)
	w.place(Vector3(0, town.floor_at(0, 130) + 0.1, 130), 0.0)
	await wait(0.4)
	ok(C.task == 0 and l.mood < 0.0, "gone away: it's over")
	w.place(Vector3(0, C.Y + 0.1, 24), 0.0)
	await wait(0.2)
	C.start(3)
	await wait(0.3)
	C._move = 0.01
	var was: int = C.here_
	await wait(0.3)
	ok(C.here_ != was or C._show_t >= 0.0, "in level 3 she moves")
	C.talk("klementyna")
	await wait(0.2)
	await press("Way2")
	await wait(0.2)
	ok(C.task == 0, "Pani Klementyna: stop")
	C.start(1)
	await wait(0.2)
	C.stop()


## Where could she hide? (--part=scan: nothing's tested) places in the rooms that can't be seen from the courtyard
func scan() -> void:
	var C: Node3D = town.castle
	w.place(Vector3(0, C.Y + 0.1, 26), 0.0)
	await wait(0.3)
	var space := town.get_world_3d().direct_space_state
	for z in range(-24, 24, 1):
		var s := "%4d " % z
		for x in range(-40, 36, 1):
			var p := Vector3(x, C.Y, z)
			var n := 0
			for a: Vector3 in [Vector3(0, C.Y + 1.7, 16), Vector3(3, C.Y + 1.7, 24), Vector3(-3, C.Y + 1.7, 5), Vector3(5, C.Y + 1.7, 1), Vector3(-10, C.Y + 1.7, 0)]:
				n += int(space.intersect_ray(PhysicsRayQueryParameters3D.create(a, p + Vector3.UP * 1.3, 1, [w.get_rid()])).is_empty())
			s += "#" if not w.fits(p + Vector3.UP * 0.1) else str(n)
		print(s)


func clock() -> void:
	for lv: int in [1, 2, 3]:
		town.castle.game("clock", lv)
		await wait(0.1)
		var g: Control = h._page
		var n := 0
		var asked: Array = []
		while not g.over and n < 60 * 60:
			n += 1
			if g._next_t < 0.0 and n % 4 == 0:
				if g.minute != g.goal[1]:                                       # a click on the dial
					var a: float = g.goal[1] / 60.0 * TAU - PI * 0.5
					g.click(g.MID + Vector2.from_angle(a) * 150.0, false)
				elif g.hour != g.goal[0]:
					await key(KEY_UP)
				else:
					asked.append(g.task[1])
					await key(KEY_SPACE)
			await get_tree().process_frame
		ok(g.over and g.lives == 3 and int(l.stars.get("wincenty", 0)) == lv, "level %d: %s" % [lv, "  ".join(asked)])
		h.close()
		await wait(0.1)
		await shut_cards()
	var C := preload("res://scripts/clock_game.gd")
	var all := {}
	for hr in range(1, 13):
		for m in range(0, 60, 5):
			var s: Array = C.says(hr, m)
			ok(not all.has(s[0]) and not all.has(s[1]), "twice: %s" % s[0]) if all.has(s[0]) or all.has(s[1]) else null
			all[s[0]] = true
			all[s[1]] = true
	ok(C.says(3, 30)[1] == "wpół do czwartej" and C.says(7, 25)[1] == "za pięć wpół do ósmej" and C.says(12, 45)[1] == "za kwadrans pierwsza" and C.says(12, 45)[0] == "a quarter to one", "144 times, all different")
	town.castle.game("clock", 2)
	await wait(0.1)
	for i in 3:
		h._page.add(5)
		if [h._page.hour, h._page.minute] == h._page.goal:
			h._page.add(5)
		h._page.check()
	ok(h._page.over, "three times wrong: it tells you how it should have been")
	h.close()


func climb() -> void:
	var C: Node3D = town.castle
	w.place(Vector3(C.DOOR.x + 0.6, town.floor_at(C.DOOR.x, C.DOOR.y) + 0.1, C.DOOR.y), PI * 0.5)
	await wait(0.3)
	l._look_round()
	ok(l._offers().any(func(q: Array) -> bool: return q[0] == "castle:up"), "F: %s" % str(l.offer()))
	C.use("up")
	await wait(0.6)
	ok(C.up(w.global_position) and w.is_on_floor(), "up on the tower: %.1f m" % (w.global_position.y - C.Y))
	for i in 12:                                                              # run against the battlements on every side
		w.drive = Vector3(cos(TAU * i / 12.0), 0, sin(TAU * i / 12.0)) * 6.8
		await wait(0.9)
	w.drive = Vector3.INF
	ok(C.up(w.global_position), "you can't fall off")
	l._look_round()
	ok(str(l.offer()[0]) == "castle:down", "F: %s" % str(l.offer()))
	await key(KEY_F)
	await wait(0.5)
	ok(not C.up(w.global_position) and w.is_on_floor() and w.fits(w.global_position), "and down again")


func places() -> void:
	for who: String in ["klementyna", "wincenty"]:
		var p: Vector3 = l.folk[who].global_position
		var r: Array = town.ways.route(town.start_place(), p)
		ok(r.size() > 1 and Vector2(r[-1].x - p.x, r[-1].z - p.z).length() < 3.0, "a way to %s from %s: %d corners, ends %s" % [who, town.start_place(), r.size(), r[-1] if not r.is_empty() else "nowhere"])
	for i in 14:                                                              # through every arch and door, there and back
		var C: Node3D = town.castle
		var a: Vector3 = C._spot(i % C.HIDES.size())
		var b: Vector3 = C._spot((i * 5 + 3) % C.HIDES.size())
		if a == b:
			continue
		var r: Array = town.ways.route(a, b)
		w.place(a + Vector3.UP * 0.1, 0.0)
		await wait(0.1)
		var n := 0
		while r.size() > 0 and n < 60 * 60:
			n += 1
			if Vector2(r[0].x - w.global_position.x, r[0].z - w.global_position.z).length() < 0.8:
				r.pop_front()
				continue
			var d: Vector3 = r[0] - w.global_position
			w.drive = Vector3(d.x, 0, d.z).normalized() * 6.0
			await get_tree().physics_frame
		w.drive = Vector3.INF
		ok(r.is_empty(), "from %s to %s in %d s%s" % [C.HIDES[i % C.HIDES.size()][2][0], C.HIDES[(i * 5 + 3) % C.HIDES.size()][2][0], n / 60, "" if r.is_empty() else ": stuck at %s" % w.global_position])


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


## From the town by bus, by the map to the oak in the north, back to Tworków, and home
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
	var by_map := func(what: String) -> void:
		h.open("map")
		await wait(0.2)
		var m: Control = h._page
		l.save()
		for i in m._pins.size():
			if m._pins[i][1][0] == what:
				m.go(i)
				break
	match step:
		0:
			var s: Array = town.bus.nearest(town.head["stops"], 0.0, 0.0)
			w.place(town.bus.front(s) + Vector3.UP * 0.2, 0.0)
			await wait(0.4)
			await key(KEY_F)
			ok(h.page == "bus", "at the stop: %s" % s[0])
			l.save()
			await press("To_Tworków")
			await wait(12.0)
		1:
			ok(town.map == "south" and Vector2(w.global_position.x - 40.0, w.global_position.z - 85.6).length() < 6.0 and w.fits(w.global_position), "Tworków, at the stop: %s" % str(w.global_position))
			town.castle.start(1)
			await wait(0.3)
			await by_map.call("The Sobieski Oak")
			await wait(8.0)
		2:
			ok(town.map == "north" and l.mood < 0.0, "by the map to the oak, in the middle of hide-and-seek")
			await by_map.call("The castle in Tworków")
			await wait(8.0)
		3:
			ok(town.map == "south" and w.fits(w.global_position) and Vector2(w.global_position.x, w.global_position.z - 34.0).length() < 3.0, "and to the castle")
			l.save()
			h.go_home()
			await wait(8.0)
		4:
			ok(town.map == "centre" and town.flat.inside(w.global_position), "take me home: in my flat")
			_end()
