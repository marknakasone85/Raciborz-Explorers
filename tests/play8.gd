extends "res://tests/play6.gd"
## Step eight (--test=play8 --profile=t_play8_x --part=boards|pong|dough|catch|clothes|cold|market|swaps|makers|drive|give_way): clothes, jars, pierogi, ping-pong, the van, the market, the flat, the Maluch
const Clothes := preload("res://scripts/data/clothes.gd")


func _init() -> void:
	run = 7.5


func open_game(name_: String, level: int) -> Control:
	var g: Control = load("res://scripts/%s_game.gd" % name_).new()
	g.level = level
	h.play(g, true)
	await get_tree().process_frame
	g.set_process(false)
	return g


func shut_(g: Control) -> void:
	h.close()
	await get_tree().process_frame


## Every room can be done, in as many moves as it says
func boards() -> void:
	var worst := 0
	for lv: int in [1, 2, 3]:
		var g: Control = await open_game("van", lv)
		var rooms: Array = g.Rooms.ROOMS[lv - 1]
		for i in rooms.size():
			g._start = rooms[i][1]
			g.best = rooms[i][0]
			g.again()
			var n := 0
			while g._done_t < 0.0 and n < 40:
				n += 1
				var t0 := Time.get_ticks_msec()
				var q: Array = g.next_move()
				worst = maxi(worst, Time.get_ticks_msec() - t0)
				if q.is_empty():
					break
				var c: Vector2i = g.cells(q[0])[0]                          # (as a hand would: click it, then the square)
				g.click(g._at() + (Vector2(c) + Vector2(0.5, 0.5)) * g.CELL, false)
				var to: int = q[1] if q[1] < int(g.pieces[q[0]][3]) else q[1] + int(g.pieces[q[0]][1]) - 1
				var e := Vector2i(to, g.pieces[q[0]][2]) if g.pieces[q[0]][0] else Vector2i(g.pieces[q[0]][2], to)
				g.click(g._at() + (Vector2(e) + Vector2(0.5, 0.5)) * g.CELL, false)
			if g._done_t < 0.0 or n != int(rooms[i][0]):
				ok(false, "level %d, room %d: %d moves, should be %d" % [lv, i, n, rooms[i][0]])
		await shut_(g)
	ok(true, "36 rooms, all of them out; the longest tip took %d ms" % worst)
	ok(worst < 1500, "a tip doesn't keep you waiting")


## Somebody who watches the ball wins; somebody who stands still loses
func pong() -> void:
	for lv: int in [1, 2, 3]:
		var won_ := 0
		var hits := 0
		for n in 6:
			var g: Control = await open_game("pong", lv)
			var t := 0
			g.set_meta("bat", 0.0)
			while not g.over and t < 60 * 400:
				t += 1
				if g.dir < 0:                                                # a child's eye: a little off, and aims away from the other one
					g.set_meta("bat", g.to - (0.16 if g.foe < 0.0 else -0.16) + 0.05 * sin(t * 0.07))
				g.step(1.0 / 60.0)
			won_ += int(g.mine > g.theirs)
			hits = maxi(hits, g.longest)
			if not g.over:
				ok(false, "level %d: it never ended, %d : %d" % [lv, g.mine, g.theirs])
			await shut_(g)
		var s: Control = await open_game("pong", lv)
		s.set_meta("bat", 0.9)
		var t := 0
		while not s.over and t < 60 * 400:
			t += 1
			s.step(1.0 / 60.0)
		ok(won_ >= 4 and s.theirs > s.mine, "level %d: %d of 6 won, the longest rally %d; standing still: %d : %d" % [lv, won_, hits, s.mine, s.theirs])
		await shut_(s)
	ok(int(l.stars.get("kuba", 0)) == 3, "three stars")


func dough() -> void:
	for lv: int in [1, 2, 3]:
		var won_ := 0
		for n in 5:
			var g: Control = await open_game("pierogi", lv)
			while g.stage == 0:
				var p: Vector2 = g.best_spot()
				if p == Vector2.INF:
					break
				g.click(p, false)
			if g.stage == 0:
				ok(false, "level %d: not enough dough: %d of %d" % [lv, g.cuts.size(), g.need])
				await shut_(g)
				continue
			var t := 0
			var slow := 0.0
			while not g.over and t < 60 * 130:
				t += 1
				slow -= 1.0 / 60.0
				for i in g.marks.size():
					if not g.marks[i] and absf(g.mark_at(i) - g.thumb) < 0.022 and g.miss <= 0.0 and g._shut_t <= 0.0 and slow <= 0.0:
						g.pinch()
						slow = 0.12
				g.step(1.0 / 60.0)
			won_ += int(g.now >= g.need)
			if n == 0:
				print("     level %d: %d pierogi in %.0f s, she takes %.0f" % [lv, g.now, g.clock, g.HERS[lv - 1]])
			await shut_(g)
		ok(won_ == 5, "level %d: %d of 5 won" % [lv, won_])
	var idle: Control = await open_game("pierogi", 1)
	idle._fill()
	for t in 60 * 100:
		if idle.over:
			break
		idle.step(1.0 / 60.0)
	ok(idle.over and idle.now == 0, "whoever does nothing loses")
	await shut_(idle)
	ok(int(l.stars.get("roza", 0)) == 3 and town.makers.plates() == 4, "three stars, and four plates a day, no more (%d)" % town.makers.plates())


func catch_() -> void:
	for d: int in [1, 9, 12, 14, 16, 19, 21, 23]:                        # one of every season's kinds
		l.day = d
		var lv := d % 3 + 1
		l.today.clear()
		var g: Control = await open_game("jar", lv)
		var t := 0
		var bad := 0
		g.set_meta("to", 0.5)
		while g.stage == 0 and t < 60 * 200:
			t += 1
			var best: Array = []
			var danger: Array = []
			for q: Array in g.fly:
				var y: float = g.path(q, q[4]).y
				if q[0] == "good" and y < 446.0 and (best.is_empty() or q[4] / 1.0 > best[4]):
					best = q
				if q[0] in ["bad", "wasp"] and y > 180.0 and y < 446.0 and q[4] > 0.5:
					danger = q
			if not best.is_empty():
				g.set_meta("to", best[2] / g.wide)
			if not danger.is_empty() and absf(danger[2] / g.wide - g.basket) < 0.11:
				g.set_meta("to", danger[2] / g.wide + (0.16 if danger[2] / g.wide < 0.5 else -0.16))
			g.step(1.0 / 60.0)
		if g.stage == 0:
			ok(false, "day %d, level %d: jars never full: %s" % [d, lv, str(g.jars)])
			await shut_(g)
			continue
		var secs := t / 60
		if g.answers.size() != 3 or g.answers.count(g.sum[0]) != 1 or g.answers.any(func(a: int) -> bool: return a <= 0):
			ok(false, "the sum's wrong: %s" % str(g.answers))
		g.answer((g.answers.find(g.sum[0]) + 1) % 3)
		if g.over:
			ok(false, "a wrong answer counted")
		g.answer(g.answers.find(g.sum[0]))
		ok(g.over and int(town.makers.jars().get(g.kind, 0)) > 0, "%s: %s, level %d in %d s, %s" % [l.Year.text(d)[1], g.KINDS[g.kind]["name"][1], lv, secs, str(g.answers)])
		await shut_(g)
	ok(int(l.stars.get("jadzia", 0)) == 3 and town.makers.jar_count() >= 8, "three stars, %d jars in the pantry, %s in the basket" % [town.makers.jar_count(), str(l.bag)])


func clothes() -> void:
	var W: Node3D = town.wardrobe
	l.money = 200
	ok(W.on() == "home" and W.owned("warm") and not W.owned("krakow"), "in July: everyday clothes")
	await _inside_to(town.flat.to_global(W._spot() + Vector3(-town.flat.s * 1.0, 0, 0.35)), 0.5)
	ok((await prompt()) == "wear:open", "at the wardrobe: %s" % str(l.offer()))
	await key(KEY_F)
	ok(h.page == "wear", "in front of the mirror")
	await press("Look1")
	ok(W.look() == 1, "somebody else looks out of it")
	await press("Wear_warm")
	ok(W.on() == "warm" and W.Costume.sleeves("warm")[0] == w.hands._worn()[0], "the coat's on, and my sleeves are blue")
	await key(KEY_ESCAPE)
	await to_person("stefa")
	await key(KEY_F)
	ok(h.page == "clothshop", "Pani Stefania's things")
	await press("Wear_krakow")
	ok(W.owned("krakow") and l.money == 200 - int(Clothes.LIST["krakow"]["price"]), "a Kraków costume, %d zł left" % l.money)
	l.money = 3
	await press("Wear_hussar")
	ok(not W.owned("hussar") and l.money == 3, "no money, no hussar")
	await key(KEY_ESCAPE)
	W.put_on("krakow")
	l.today.clear()
	await wait(1.6)
	ok(l.today.has("fine_stefa") and l.money == 5, "she likes it: + 2 zł")
	for id: String in Clothes.ORDER:                                        # all of them on all of you
		for k in Clothes.LOOKS.size():
			var f: Node3D = W.Costume.figure(k, id)
			town.add_child(f)
			if f._parts.size() < 12:
				ok(false, "%s on %d" % [id, k])
			f.free()
	ok(true, "nine outfits, six looks")


func cold() -> void:
	var W: Node3D = town.wardrobe
	l.day = 27
	l.minute = 700
	W.put_on("home")
	w.place(Vector3(-6, town.floor_at(-6, 44) + 0.2, 44), 0.0)
	await wait(0.3)
	ok(W.freezing(), "a shirt in December")
	for i in 60 * 170:
		W._process(1.0 / 60.0)
	ok(W.chill > 0.95 and W.legs() < 0.7 and W.legs() > 0.6, "frozen: my legs do %.2f" % W.legs())
	w.place(town.flat.start(), 0.0)
	await wait(0.4)
	for i in 60 * 9:
		W._process(1.0 / 60.0)
	ok(W.chill < 0.05, "warm again indoors")
	W.put_on("warm")
	w.place(Vector3(-6, town.floor_at(-6, 44) + 0.2, 44), 0.0)
	await wait(0.3)
	ok(not W.freezing(), "and with the coat on it's fine")
	l.day = 14
	W.put_on("home")
	ok(not W.freezing(), "nor in July")


func _inside_to(p: Vector3, near_: float) -> void:
	if not town.flat.inside(w.global_position) and town.flat.inside(p):
		w.place(town.flat.start(), town.flat.start_way())
		await wait(0.3)
	await _straight(p, "wardrobe or chest", near_)


func market() -> void:
	var D: Node3D = town.decor
	l.money = 500
	for who: String in ["gosia", "hubert"]:
		await to_person(who)
		await key(KEY_F)
		ok(h.page == "decorshop", "%s's stall" % who)
		for id: String in D.Data.LIST:
			if D.Data.LIST[id]["from"] == who:
				await press("Thing_" + id)
				if not D.owned(id):
					ok(false, "%s: not bought" % id)
		await key(KEY_ESCAPE)
	ok(D._all().size() == 11 and l.money >= 500 - 246 and l.money < 512 - 246, "eleven things, %d zł left" % l.money)
	ok(D.where("vase") != "" and D.where("clock") != "" and D.where("books") != D.where("clock"), "each has a place: %s" % str(D._all()))
	await _inside_to(town.flat.to_global(town.gear._spot() + Vector3(-town.flat.s * 0.95, 0, -0.2)), 0.3)
	ok((await prompt()) == "gear:chest", "my chest: %s" % str(l.offer()))
	await key(KEY_F)
	await press("Decor")
	ok(h.page == "decor", "the plan of the flat")
	await press("Thing_armchair")
	var plan: Control = h._page.find_child("Plan", true, false)
	var was: String = D.where("armchair")
	var other: String = D.at_("f4")
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = plan.centre("f4")
	plan._gui_input(e)
	await wait(0.2)
	ok(D.where("armchair") == "f4" and (other in ["", "armchair"] or D.where(other) == was), "the armchair's moved, and %s with it" % other)
	await press("Away")
	ok(D.where("armchair") == "", "put away")
	await key(KEY_ESCAPE)
	for s: String in D.Data.SPOTS:                                            # and nothing stands in anybody's way
		for id: String in D.Data.LIST:
			if D.Data.LIST[id]["kind"] == D.Data.SPOTS[s][0] and D.owned(id) and D.where(id) == "":
				D.put(id, s)
	await wait(0.3)
	w.place(town.flat.start(), town.flat.start_way())
	await wait(0.3)
	for q: Array in [["bed", town.flat.bed()], ["shelves", town.flat.shelves()], ["stove", town.flat.to_global(town.flat.at(0.0, 0.05, town.flat.deep - 1.4))], ["way round", town.flat.to_global(town.flat.at(1.75, 0.05, 8.2))], ["way round", town.flat.to_global(town.flat.at(1.75, 0.05, 4.2))], ["table", town.flat.table()], ["door", town.flat.start()]]:
		await _straight(q[1], str(q[0]))


## Through the full flat, round the furniture: a few tries to the side when something's in the way
func _straight(p: Vector3, name_: String, near_ := 0.75) -> void:
	var t := 0.0
	var side := 0.0
	var best := 99.0
	var since := 0.0
	while t < 14.0:
		t += 1.0 / 60.0
		var d := (p - w.global_position) * Vector3(1, 0, 1)
		if d.length() < near_:
			break
		if d.length() < best - 0.05:
			best = d.length()
			since = 0.0
		since += 1.0 / 60.0
		if since > 0.5:
			side = 1.0 if side <= 0.0 else -1.0
			since = -0.9
			best = d.length() + 0.4
		w.drive = d.normalized().rotated(Vector3.UP, side * 1.25 if since < 0.0 else 0.0) * 3.0
		await get_tree().physics_frame
	w.drive = Vector3.INF
	ok(((p - w.global_position) * Vector3(1, 0, 1)).length() < maxf(0.9, near_ + 0.15), "to the %s in %.0f s" % [name_, t])


func swaps() -> void:
	var M: Node3D = town.makers
	l.day = 3
	await to_person("alojzy")
	await key(KEY_F)
	ok(h.page == "swap" and M.offers().size() == 6, "six things: %s" % str(M.offers()))
	await press("Thing_globe")
	ok(not town.decor.owned("globe"), "no jars, no globe")
	M.jars()["plums"] = 2
	M.jars()["cherries"] = 1
	l.told["plates"] = 1
	await press("Thing_globe")
	ok(town.decor.owned("globe") and M.jar_count() == 1, "two jars for a globe, one left")
	var f: String = M.food_today()
	await press("Thing_" + f)
	ok(f in l.bag and M.plates() == 0 and M.food_today() == "", "a plate of pierogi for: %s" % f)
	await key(KEY_ESCAPE)
	await key(KEY_B)
	ok(h.page == "bag", "the basket says what's in the pantry")
	await key(KEY_ESCAPE)


## All four of them, from "hello" to the game and out again
func makers() -> void:
	for q: Array in [["kuba", "pong"], ["roza", "pierogi"], ["romek", "van"], ["jadzia", "jars"]]:
		await to_person(q[0])
		ok((await prompt()) == "person:" + q[0], str(l.offer()))
		await key(KEY_F)
		ok(h.page == "ask", "which one?")
		await press("Way2")
		ok(h.page == "play" and h._page.level == 2, "%s, level two" % q[1])
		await wait(0.5)
		h._page.tip()
		await wait(0.3)
		await press("Leave")
		ok(h.page == "", "and out again")


## The Maluch: buy it, drive it to Park Roth along the streets, get out, come back in the morning
func drive() -> void:
	var M: Node3D = town.maluch
	l.stars["romek"] = 3
	l.money = 20
	await to_person("romek")
	await key(KEY_F)
	await press("Way1")
	ok(not M.mine() and l.money < 30, "not for twenty")
	l.money = 100
	await key(KEY_F)
	await press("Way1")
	ok(M.mine() and l.money < 20, "mine!")
	for i in 3:
		if h.page != "":
			await key(KEY_ESCAPE)
	await walk_to(M.car.global_position, 1.9)
	ok((await prompt()) == "maluch:in", "beside it: %s" % str(l.offer()))
	await key(KEY_F)
	ok(w.ride == "maluch" and not M.car.visible, "in")
	await key(KEY_SPACE)
	var goal := Vector3(-100.0, 0, 748.0)
	var secs: Array = await _wheel_to(goal)
	ok(secs[0], "drove to Park Roth in %d s, held up %d times, at %.0f, %.0f" % [secs[1], secs[2], w.global_position.x, w.global_position.z])
	await key(KEY_F)
	await wait(0.4)
	ok(w.ride == "" and M.car.visible and not w.shut_in() and w.fits(w.global_position + Vector3.UP * 0.05), "out, beside it (%.1f m)" % w.global_position.distance_to(M.car.global_position))
	ok((await prompt()) == "maluch:in" or w.global_position.distance_to(M.car.global_position) < 3.2, "and could get in again")
	l.to_bed()
	await wait(0.4)
	ok(Vector2(M.car.global_position.x, M.car.global_position.z).distance_to(M.HOME) < 0.5, "in the morning it's in its yard")


func _wheel_to(goal: Vector3) -> Array:
	var way: Array = town.ways.route(w.global_position, goal)
	var t := 0.0
	var stuck := 0
	var still := 0.0
	var i := 0
	var back := 0.0
	var turn_ := 1.0
	while i < way.size() and t < 420.0:
		t += 1.0 / 60.0
		var q: Vector3 = way[i]
		var d := (q - w.global_position) * Vector3(1, 0, 1)
		if d.length() < (4.0 if i < way.size() - 1 else 6.0):
			i += 1
			continue
		var want := atan2(-d.x, -d.z)
		var off := wrapf(want - w.rotation.y, -PI, PI)
		still = still + 1.0 / 60.0 if absf(w.speed) < 0.3 else 0.0
		if still > 1.6:
			back = 1.7
			still = 0.0
			stuck += 1
			turn_ = -signf(off)
			town.maluch.honk()
		if back > 0.0:
			back -= 1.0 / 60.0
			w.auto = Vector2(turn_, -1.0)
		else:
			w.auto = Vector2(clampf(off * 2.0, -1.0, 1.0), 1.0 if absf(off) < 0.7 else 0.45)
		await get_tree().physics_frame
	w.auto = Vector2.INF
	return [i >= way.size(), int(t), stuck]


## Nobody's ever run into, however hard you press
func give_way() -> void:
	l.told["maluch"] = true
	var M: Node3D = town.maluch
	M._stand(Vector3(-88.0, town.floor_at(-88.0, 80.0), 80.0), 0.0)
	M.use("in")
	var f: Node3D = l.folk["tadek"]
	var near_ := 99.0
	town.get_node("Street").process_mode = Node.PROCESS_MODE_DISABLED
	for q: Array in town.get_node("Street")._walkers + town.get_node("Street")._strollers:
		q[0].visible = false
	f.global_position = Vector3(-87.6, town.floor_at(-87.6, 63.0), 63.0)
	for n in 60 * 9:
		w.auto = Vector2(0.0, 1.0)
		near_ = minf(near_, ((f.global_position - w.global_position) * Vector3(1, 0, 1)).length())
		await get_tree().physics_frame
	ok(near_ > 2.2 and near_ < 6.0 and w.speed < 0.2, "stopped %.1f m from him, by itself (still %.2f m/s, at %.1f, %.1f)" % [near_ - 1.5, w.speed, w.global_position.x, w.global_position.z])
	w.auto = Vector2(0.0, -1.0)
	await wait(1.5)
	ok(w.global_position.distance_to(f.global_position) > near_ + 0.8, "and it backs away")
	w.auto = Vector2.INF
	w.speed = 0.0
	w.global_position = Vector3(-6, town.floor_at(-6, 50) + 0.1, 50)
	w.rotation.y = 0.0
	var top := 0.0
	for n in 60 * 4:
		w.auto = Vector2(0.0, 1.0)
		top = maxf(top, w.speed)
		await get_tree().physics_frame
	w.auto = Vector2.INF
	ok(top < 3.0, "on the Rynek no faster than %.1f m/s" % top)
