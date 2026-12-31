extends "res://tests/play6.gd"
## The playground and the puppets (--test=play10 --profile=t_10_x --part=klasy|tag|rides|turnips|reach, no window): with the real keys; everything can be won, by somebody who plays like a child too, and lost, and nobody's left stuck in it
var P: Node3D


func _init() -> void:
	run = 6.8


func klasy() -> void:
	P = town.playground
	for lv: int in [1, 2, 3]:
		P.game("klasy", lv)
		await wait(0.2)
		var g: Control = h._page
		var t0 := Time.get_ticks_msec()
		var n := 0
		var was := ""
		while not g.over and n < 9000:
			n += 1
			if g.phase == "throw" and g.clock > 0.35 and absf(g.aim / P.STEP - 0.5 - g._row_of(g.target())) < 0.3:
				await key(KEY_SPACE)
			elif g.phase == "hop" and g.wait > 0.25:
				was = g.need()
				await key({"1": KEY_1, "2": KEY_2, "over": KEY_SPACE}[was])
			await get_tree().process_frame
		ok(g.over and int(l.stars.get("zuzia", 0)) == lv and g.lives == 3, "hopscotch %d: to the sky and back, %d stones, %.0f s of play" % [lv, g.stones.size(), n / 60.0])
		h.close()
		await wait(0.2)
		ok(w.cam.current and not w.frozen, "and I can walk again")
	P.game("klasy", 3)                                                     # somebody who presses 2 all the time
	await wait(0.2)
	var g: Control = h._page
	var n := 0
	while not g.over and n < 4000:
		n += 1
		if g.phase == "throw" and g.clock > 0.35:
			await key(KEY_SPACE)
		elif g.phase == "hop":
			await key(KEY_2)
		await get_tree().process_frame
	ok(g.over and g.lives == 0, "only two feet: it says so, three times, and that's it")
	h.close()
	await wait(0.2)
	await shut_cards()
	P.game("klasy", 1)
	await wait(0.5)
	await key(KEY_ESCAPE)
	await wait(0.2)
	ok(h.page == "" and w.cam.current, "Esc: out")


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(((p + Vector2(18, 10)) / 0.5).floor()).clamp(Vector2i.ZERO, Vector2i(71, 39))


func tag() -> void:
	P = town.playground
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0, 0, 72, 40)
	grid.cell_size = Vector2(0.5, 0.5)
	grid.offset = Vector2(-17.75, -9.75)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for i in 72:
		for j in 40:
			var p := grid.get_point_position(Vector2i(i, j))
			if P.ROUND.any(func(q: Array) -> bool: return p.distance_to(q[0]) < float(q[1]) - 0.15):
				grid.set_point_solid(Vector2i(i, j))
	for lv: int in [1, 2, 3]:
		var won_ := 0
		var secs := 0.0
		for i in 4:
			P.start_tag(lv)
			var t := 0.0
			while P.task > 0 and t < 120.0:
				t += 1.0 / 60.0
				var best: Dictionary = {}
				for r: Dictionary in P.runners:
					if not r["held"] and (best.is_empty() or r["p"].distance_to(_you()) < best["p"].distance_to(_you())):
						best = r
				if not best.is_empty():
					var goal: Vector2 = best["p"] + best["v"] * 0.15
					var from := _cell(_you())
					var way := grid.get_point_path(from, _cell(goal), true)
					if way.size() > 2:                                                  # (round what's in the way, as anybody would)
						goal = way[mini(2, way.size() - 1)]
					var to: Vector3 = P.w(goal) - w.global_position
					w.drive = Vector3(to.x, 0, to.z).normalized() * 6.8
				await get_tree().physics_frame
			w.drive = Vector3.INF
			w.velocity = Vector3.ZERO
			await shut_cards()
			if t < P.SECS[lv] - 0.1:
				won_ += 1
				secs += t
		ok(won_ >= 3, "tag %d: %d of 4 won, in %.0f s" % [lv, won_, secs / maxf(1.0, won_)])
		ok(l.folk["antek"].visible and l.folk["zuzia"].visible and P._others[0].visible, "everybody's back in their place")
	ok(int(l.stars.get("antek", 0)) == 3, "three stars")
	P.start_tag(2)                                                          # and somebody who only stands there
	var t := 0.0
	while P.task > 0 and t < 70.0:
		t += 1.0 / 60.0
		await get_tree().physics_frame
	await shut_cards()
	ok(t > 50.0, "whoever stands still doesn't catch them: %.0f s" % t)
	P.start_tag(1)
	await wait(0.3)
	w.place(town.start_place(), 0.0)
	await wait(0.3)
	ok(P.task == 0 and l.folk["antek"].visible, "gone home: it's over")
	P.start_tag(3)                                                          # nobody runs through anything, or off the place
	var bad := 0
	for i in 60 * 40:
		var a := TAU * i / 700.0
		w.global_position = P.w(Vector2(cos(a), sin(a * 1.7)) * 5.0, 0.3)
		w.velocity = Vector3.ZERO
		await get_tree().physics_frame
		if P.task == 0:
			P.start_tag(3)
		for r: Dictionary in P.runners:
			for q: Array in P.ROUND:
				bad += int((r["p"] as Vector2).distance_to(q[0]) < float(q[1]) - 0.02)
			bad += int(not P.FIELD.grow(0.01).has_point(r["p"]))
	ok(bad == 0, "forty seconds of running, never through the swings")
	P.stop_tag()


## (a present, a golden cup: the town waits while they're shown)
func shut_cards() -> void:
	for i in 4:
		await wait(0.4)
		if h.page != "":
			h.close()


func _you() -> Vector2:
	return P.into(Vector2(w.global_position.x, w.global_position.z))


func rides() -> void:
	P = town.playground
	w.place(P.w(P.SWINGS + Vector2(P.SEATS[0], -1.2), 0.1), 0.0)
	await wait(0.3)
	l._look_round()
	ok(str(l.offer()[0]) == "play:swing", "F: %s" % str(l.offer()))
	await key(KEY_F)
	ok(h.page == "play" and h._page.mode == "swing", "on the swing")
	var g: Control = h._page
	var n := 0
	while n < 60 * 40:
		n += 1
		if absf(g.where()) < 0.25 and g.clock - g._last > 1.5:
			await key(KEY_SPACE)
		await get_tree().process_frame
	ok(g.top > 90.0 and g.top < 130.0, "swinging in time: %d cm" % g.top)
	var at: Variant = g.high()
	n = 0
	while n < 60 * 12:
		n += 1
		if absf(g.where() - 1.9) < 0.2 and g.clock - g._last > 1.0:
			await key(KEY_SPACE)
		await get_tree().process_frame
	ok(sqrt(pow(g.angle, 2) + pow(g.turn_ / g.W0, 2)) < 1.0, "at the wrong moment it slows")
	var best := int(g.top)
	await key(KEY_F)
	await wait(0.4)
	ok(h.page == "" and w.cam.current and int(l.told["swing"]) == best and w.fits(w.global_position), "off again, and my best is kept: %d cm" % best)
	for i in 3:
		w.place(P.w(P.SLIDES[i] + Vector2(0.5, -1.8), 0.1), 0.0)
		await wait(0.3)
		l._look_round()
		ok(str(l.offer()[0]) == "play:slide" and P.which == i, "F: %s" % str(l.offer()))
		await key(KEY_F)
		await wait(2.2)
		await key(KEY_SPACE)
		await wait(4.0)
		ok(h.page == "" and w.cam.current and w.fits(w.global_position) and _you().distance_to(P.SLIDES[i] + Vector2(0.75, 4.75)) < 0.6, "down slide %d, and standing at the bottom" % i)
	for e: float in [-1.0, 1.0]:
		w.place(P.w(P.SAW + Vector2(e * P.ARM, 1.1), 0.1), 0.0)
		await wait(0.3)
		l._look_round()
		ok(str(l.offer()[0]) == "play:saw", "F: %s" % str(l.offer()))
		await key(KEY_F)
		g = h._page
		for i in 700:
			await get_tree().process_frame
			if P.tilt * e <= -g.LOW + 0.001 and g._lean == 0.0 and g._down > 0.2:
				await key(KEY_SPACE)
		ok(g.ups >= 3 and g.row_ == g.ups, "up and down on the seesaw: %d times" % g.ups)
		await key(KEY_F)
		await wait(0.3)
		ok(h.page == "" and w.fits(w.global_position), "and off")
	await wait(0.3)
	w.place(P.w(P.SPIN + Vector2(-2.2, 0.6), 0.1), 0.0)
	await wait(0.3)
	l._look_round()
	ok(str(l.offer()[0]) == "play:spin", "F: %s" % str(l.offer()))
	await key(KEY_F)
	g = h._page
	for i in 12:
		await key(KEY_SPACE)
		await wait(0.4)
	ok(g.turns > 1.0, "round and round: %.1f times" % g.turns)
	await key(KEY_F)
	await wait(0.4)
	ok(h.page == "" and w.fits(w.global_position), "and off")
	w.place(P.w(P.SAND + Vector2(0, 1.0), 0.2), 0.0)
	await wait(0.4)
	l._look_round()
	ok(str(l.offer()[0]) == "play:sand", "F: %s" % str(l.offer()))
	for i in 9:
		await key(KEY_F)
		await wait(1.9)
		l.today.clear()
	ok(int(l.told["sand"]) == 9, "nine days of digging")
	var f: Node3D = P._others[0]
	var kids: int = f._head.get_child_count()
	for d: int in [1, 14, 1, 14, 28]:                                         # the seasons: jackets and T-shirts, never two hats
		l.day = d
		P.season("")
	ok(f._head.get_child_count() <= kids + 2, "dressed for the weather")


func turnips() -> void:
	l.told.erase("turnips")
	var at_: Vector3 = l.folk["gustaw"].global_position
	w.place(at_ + Vector3(1.5, 0.3, -0.4), 0.0)
	await wait(0.3)
	look(at_)
	await wait(0.2)
	await key(KEY_F)
	ok(h.page == "play" and h._page.phase == "tale", "the story comes first")
	for i in 5:
		await wait(0.2)
		await key(KEY_SPACE)
	await wait(0.2)
	ok(h.page == "ask", "then: which field?")
	h.close()
	for lv: int in [1, 2, 3]:
		var quick := 99.0
		var all := 0
		for i in 40:                                                        # the sums are right, the answers all different
			town.theatre.play(lv)
			var q: Control = h._page
			q.set_process(false)
			var n := 0
			for f: Array in q.fields:
				n += int(f[0]) * int(f[1]) - (f[2] as Dictionary).size()
			var once := {}
			for a: int in q.answers:
				once[a] = 1
			if n != q.number or once.size() != 4 or not n in q.answers or q.answers.min() < 1:
				ok(false, "level %d: %s %s" % [lv, q.fields, q.answers])
			quick = minf(quick, q.slow() * (q.number + q.again_at + 3))
			all += q.number
			h.close()
			await get_tree().process_frame
		ok(quick > 8.0, "level %d: he takes at least %.0f s; about %d turnips" % [lv, quick, all / 40])
		town.theatre.play(lv)
		var g: Control = h._page
		var n := 0
		while not g.over and n < 60 * 60:
			n += 1
			if g.phase == "look" and g.counted > 1.5:
				await key([KEY_1, KEY_2, KEY_3, KEY_4][g.answers.find(g.number)])
			elif g.phase == "home":
				await key(KEY_SPACE)
			await get_tree().process_frame
		ok(g.over and int(l.stars.get("gustaw", 0)) == lv, "Emma's home, level %d" % lv)
		h.close()
		await get_tree().process_frame
	town.theatre.play(1)                                                    # somebody who only watches
	var g: Control = h._page
	var n := 0
	while not g.over and n < 60 * 200:
		n += 1
		g.step(1.0 / 30.0)
		if n % 60 == 0:
			await get_tree().process_frame
	ok(g.over and g.right == 0, "he counts them all if nobody helps")
	h.close()


## On foot from the Rynek to all of it, and out again from every corner of the playground
func reach() -> void:
	P = town.playground
	for who: String in ["zuzia", "antek", "gustaw"]:
		var p: Vector3 = l.folk[who].global_position
		var r: Array = town.ways.route(town.start_place(), p)
		var gap := 99.0 if r.size() < 2 else Vector2(r[-1].x - p.x, r[-1].z - p.z).length()
		ok(r.size() > 2 and gap < 2.6, "a way to %s (to within %.1f m)" % [who, gap])
	var bad: Array = []
	var from := 0
	for i in range(-15, 15):
		for j in range(-7, 8):
			if not Geometry2D.is_point_in_polygon(Vector2(i, j), PackedVector2Array(P.FENCE)):
				continue
			var q: Variant = P.w(Vector2(i, j), 0.15)
			if not w.fits(q):
				continue
			from += 1
			w.place(q, 0.0)
			var out := Vector2(i, j).normalized() if Vector2(i, j) != Vector2.ZERO else Vector2(0, 1)
			var free := false
			for a: float in [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, PI]:
				w.place(q, 0.0)
				w.drive = Vector3(out.rotated(a).x, 0, out.rotated(a).y) * 6.8
				for k in 22:
					await get_tree().physics_frame
				if Vector2(w.global_position.x - q.x, w.global_position.z - q.z).length() > 1.3:
					free = true
					break
			if not free:
				bad.append([i, j])
	w.drive = Vector3.INF
	ok(bad.is_empty() and from > 150, "from %d places on the playground you get away: %s" % [from, bad])


func look(p: Vector3) -> void:
	var d := p - w.global_position
	w.rotation.y = atan2(-d.x, -d.z)
