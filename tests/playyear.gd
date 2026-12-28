extends "res://tests/play6.gd"
## The year (--test=playyear --profile=t_year_x --part=calendar|puzzles|money|bench|<a feast's id>|all [--map=east for the horses' second half]): every feast played from the morning to the end, by somebody who follows the arrows and answers right

func _init() -> void:
	run = 7.5


func calendar() -> void:
	var Y := preload("res://scripts/data/year.gd")
	var seen_ := {}
	for d in range(1, 31):
		var q: Array = Y.text(d)
		if Y.feast(d) != "":
			seen_[Y.feast(d)] = true
			ok(town.feasts.Data.LIST.has(Y.feast(d)), "%2d  %-26s %-28s %-8s sunset %d:%02d  %s" % [d, q[0], q[1], Y.at(d)[2], Y.sunset(d) / 60, Y.sunset(d) % 60, Y.feast(d)])
	ok(seen_.size() == town.feasts.Data.LIST.size() and seen_.size() == 19, "%d feasts, every one has its day" % seen_.size())
	ok(Y.text(6)[1] == "sobota, 27 marca" and Y.text(1)[1] == "piątek, 1 stycznia" and Y.text(30)[1] == "czwartek, 6 stycznia", "the weekdays are right")
	ok(not Y.open("pools", 1) and Y.open("pools", 8) and Y.open("pools", 12) and not Y.open("pools", 20) and Y.open("ice", 1) and not Y.open("ice", 14) and Y.open("tree", 1) and Y.open("tree", 28), "what's open when")
	var P: Dictionary = l.People.LIST
	for id: String in town.feasts.Data.LIST:
		var f: Dictionary = town.feasts.Data.LIST[id]
		var who: Array = [f["who"]]
		for s: Dictionary in f["steps"]:
			who.append_array(s.get("to", []) if s.get("to") is Array else ([s["to"]] if s.has("to") else []))
			who.append_array(s.get("from", []))
			if s["do"] in ["give", "fetch"]:
				for k: String in (s["to"] if s["do"] == "give" else s["from"]):
					if not s["say"].has(k):
						ok(false, "%s: %s has nothing to say" % [id, k])
			if s["do"] == "riddle":
				who.append_array(s["pairs"].map(func(q: Array) -> String: return q[1]))
		for k: String in who:
			if not P.has(k):
				ok(false, "%s: nobody's called %s" % [id, k])
		for k: String in f["food"]:
			if not l.Foods.LIST.has(k) or not preload("res://scripts/food.gd").has(k):
				ok(false, "%s: no such food: %s" % [id, k])
	ok(l.Foods.ready().size() == 60, "all sixty foods can be had: %d" % l.Foods.ready().size())


## The new puzzles, many times, solved by somebody who knows how
func solve_(g: Control) -> void:
	var guard := 0
	var name_: String = (g.get_script() as Script).resource_path.get_file().get_basename()
	while not g.over and guard < 6000:
		guard += 1
		match name_:
			"donut_game":
				g.set_meta("hold", g.stopped and g.told_ == "" and g.jam < g.line - 0.02)
				g.step(1.0 / 60.0)
			"egg_game":
				if g._done_t < 0.0:
					for y in 6:
						for x in 6:
							var i := y * 6 + x
							if g._in(x, y) and g.have[i] != g.want[i]:
								g.ink = g.want[i]
								g.click(g._cell(x, y).get_center(), false)
				g.step(0.4)
			"splash_game":
				for i in 9:
					if g.heads[i][0] == 1 and g.heads[i][2] <= 0.0 and g.heads[i][1] < 0.95:
						g.click(g._spot(i), false)
				g.step(1.0 / 30.0)
			"timeline_game": g.pick(g.first())
			"pack_game":
				if g._done_t < 0.0:
					for i in g.pieces.size():
						if g.pieces[i][2].x < 0:
							g.hand = i
							g.put_(i, g.pieces[i][1])
				g.step(0.4)
			"wax_game":
				if Geometry2D.triangulate_polygon(g.shape(g.now)).is_empty():
					ok(false, "a shadow that can't be drawn: " + g.now)
				g.answer(g.ways.find(g.now))
				g.step(0.5)
			"stars_game":
				if g._done_t < 0.0:
					g.click(g.stars[g.path[g.at_]][0], false)
				g.step(0.3)
			"pipes_game":
				await turn_right(g)
				g.step(0.4)
			_:
				ok(false, "nobody knows how to play " + name_)
				return
	if not g.over:
		ok(false, name_ + " never ends")


func puzzles() -> void:
	for q: Array in [["donut", [1]], ["egg", [2]], ["splash", [1, 2, 3]], ["timeline", [1, 2, 3]], ["pack", [1, 2, 3]], ["wax", [1, 2, 3]], ["stars", [1, 2, 3]]]:
		for lv: int in q[1]:
			var won := 0
			for k in 8:
				var g: Control = await puzzle(q[0], lv)
				g.set_process(false)
				await solve_(g)
				won += int(g._page != null and g._page.find_child("More", true, false) != null)
				h.close()
				await get_tree().process_frame
			ok(won == 8, "%s, level %d" % [q[0], lv])
	town.feasts.remove_meta("won")


## Doing the same thing again and again soon pays nothing; something new does
func money() -> void:
	var paid: Array = []
	for i in 6:
		paid.append(l.won("bolek", 1, 10))
	ok(paid == [10, 7, 4, 2, 0, 0], "chess six times in a day: %s" % str(paid))
	l.today.clear()
	var again: Variant = l.won("bolek", 1, 10)
	ok(again < 10, "and the next morning still tired of it: %d" % again)
	for i in 6:
		l.day += 1
		l.today.clear()
		var t: Dictionary = l._tired()
		for k: Variant in t.keys():
			t[k] = maxf(0.0, float(t[k]) - 2.0)
	ok(l.won("bolek", 1, 10) == 10, "a few days later it's all of it again")
	l.today.clear()
	var m: int = l.money
	for k: String in ["a", "b", "c"]:
		l.won(k, 0, 0)
	ok(l.money == m + 7, "three different things in a day: a little extra")
	l.told["fish"] = [["carp", 60], ["carp", 58], ["carp", 55], ["carp", 50], ["roach", 25]]
	var d: Array = town.fishing.deal()
	ok(d[0].size() == 4 and d[0].filter(func(q: Array) -> bool: return q[0] == "carp").size() == 3 and d[1] < town.fishing.value(), "four carp and a roach: she takes %d of 5 for %d instead of %d zł" % [d[0].size(), d[1], town.fishing.value()])
	town.fishing.talk("halina")
	await press("Way1")
	ok(town.fishing.bucket().size() == 1 and town.fishing.deal()[0].is_empty(), "and then no more today")


## Through a hole in the ice (east), by somebody who jigs; and what's closed in winter says so
func ice() -> void:
	l.day = 1
	l.minute = 600
	await wait(0.6)
	for id: String in ["rod", "box", "net", "spoon"]:
		town.gear._all()[id] = "back"
	w.place(town.fishing.end() + Vector3.UP * 0.2, 0.0)
	await wait(0.4)
	ok((await prompt()) == "fish:go", "on the jetty in January: %s" % str(l.offer()))
	await key(KEY_F)
	print("     page: ", h.page, " ", h._page)
	ok(h.page == "play" and (town.hud._page.get("ice") == true or town.hud._page.find_children("*", "", true, false).any(func(n: Node) -> bool: return n.get("ice") == true)), "it's ice fishing")
	await press("Leave")
	var got := {}
	var still := 0
	for n in 40:
		var g: Control = load("res://scripts/fish_game.gd").new()
		g.water = "canal"
		g.ice = true
		h.play(g, true)
		await get_tree().process_frame
		g.set_process(false)
		var bs: Array = g.baits()
		var b: int = n % bs.size()
		g.click(g._bait_at(b), false)
		g.click(Vector2(600, lerpf(g.TOP, g.FLOOR, [0.2, 0.35, 0.48][n % 3])), false)
		var t := 0
		var jig: bool = n % 8 != 7
		while g.stage in ["wait", "reel", "net"] and t < 4000:
			t += 1
			var up := t % 40 < 20
			for q: Array in [[KEY_W, jig and up and g.stage == "wait"], [KEY_S, jig and not up and g.stage == "wait"], [KEY_SPACE, g.stage == "reel" and not g.pulls and g.strain < 0.8]]:
				var e := InputEventKey.new()
				e.physical_keycode = q[0]
				e.pressed = q[1]
				Input.parse_input_event(e)
			Input.flush_buffered_events()
			if g.stage == "wait" and g.under > 0.0 and g.under < 1.0:
				g.strike()
			elif g.stage == "net" and absf(sin(g.swing)) < 0.25:
				g.scoop()
			g.step(1.0 / 60.0)
		for k: Key in [KEY_W, KEY_S, KEY_SPACE]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			Input.parse_input_event(e)
		if g.stage == "look":
			got[g.catch_[0]] = int(got.get(g.catch_[0], 0)) + 1
			still += int(not jig)
		h.close()
		await get_tree().process_frame
	ok(got.size() >= 3 and still == 0, "40 tries: %s; %d without moving the bait" % [str(got), still])
	for id: String in ["hela", "lila"]:
		if l.folk.has(id):
			await _go_to(id)
			await key(KEY_F)
			ok(h.page != "how", "%s in January: %s" % [id, h.page])
			await key(KEY_ESCAPE)
	if town.forest:
		ok(not town.forest.ripe("blueberries") and town.forest.caps.is_empty(), "nothing to pick in the snow")


func bench() -> void:
	l.minute = 21 * 60 + 30
	l.money = 25
	l.paint_sky()
	var b: Vector2 = town.benches()[0]
	w.place(Vector3(b.x, town.floor_at(b.x, b.y) + 0.1, b.y) + Vector3(1.0, 0, 1.0), 0.0)
	await wait(0.4)
	ok((await prompt()) == "feast:nap", "%d benches; by one of them at night: %s" % [town.benches().size(), str(l.offer())])
	var day: int = l.day
	await key(KEY_F)
	ok(h.page == "card" and l.day == day + 1 and l.money == 15, "the police: a new day, and 10 zł less")
	await press("Close")
	await wait(0.3)
	ok(not w.shut_in() and w.is_on_floor() and town.life.part_of_day() != "night", "out in the morning, by the prison tower")
	if h.page == "ask":
		await key(KEY_ESCAPE)


## One feast from beginning to end
func feast(id: String) -> void:
	var F: Node3D = town.feasts
	l.told["letter"] = true
	l.day = 1 + l.Year.DAYS.find_custom(func(q: Array) -> bool: return q[3] == id)
	l.minute = l.MORNING
	l.today.clear()
	await wait(0.5)
	ok(F.today() == id and not l.ideas().is_empty() and "Today" in l.ideas()[0][0][0], "%s: %s" % [l.Year.text(l.day)[0], l.ideas()[0][0][0]])
	if town.map == "east":                                      # (the second half of Easter Monday)
		l.told["feast"] = {"id": id, "day": l.day, "step": 1, "left": []}
	else:
		var who: String = F.info()["who"]
		await _go_to(who)
		ok((await prompt()) == "person:" + who, "beside %s" % who)
		await key(KEY_F)
		ok(h.page == "ask", "who needs a hand")
		await press("Way1")
	var steps: Array = F.info()["steps"]
	var guard := 0
	while not F.done_today() and guard < 60:
		guard += 1
		if Settings.has_arg("say"):
			print("     ", guard, " ", h.page, " ", F._now(), " ", F.target(), " at ", w.global_position)
		var n := int(F._now().get("step", 0))
		if h.page == "card":
			await press("Close")
			await wait(0.2)
			continue
		if h.page == "play":
			var g: Control = h._page
			if g.get("scene") != null:
				g.t = maxf(g.t, 70.0) if g.scene == "parade" and g.t > 6.0 else g.t
				if g.scene == "fireworks":
					g.press_()
					if g._lit and g.t > 2.0:
						g.t = 19.5
				if g.over and g.find_child("Bye", true, false):
					ok(true, "the parade: %d walked in it, and the page of the year" % g.actors.size())
					await press("Bye")
			elif not g.over:
				g.set_process(false)
				await solve_(g)
				g.set_process(true)
				ok(g.over, "%s: solved" % steps[n].get("script", ""))
				await press("Bye")
			await wait(0.3)
			continue
		var s: Dictionary = F.step()
		if s.is_empty():
			await wait(0.3)
			continue
		if s["do"] == "ride" and town.map == "centre":
			ok(F.target()[0][0] == "Take the bus", "and now the bus to the ranch")
			_end_early = true
			return
		if s["do"] == "ride":
			await _go_to("ruta")
			await key(KEY_F)
			await press("Close")
			await walk_to(town.ranch._at(town.ranch.GATE, 72.5), 0.8)
			await walk_to(town.ranch._at(town.ranch.GATE, 67.0), 0.8)
			await walk_to(town.ranch.horse.global_position, 2.0)
			await key(KEY_F)
			await _ride_it()
			ok(F.done_today(), "round the fields in %d s" % int(town.ranch.clock))
			continue
		if s["do"] in ["dusk"] or s["do"] == "show" and not s.has("at"):
			await wait(0.4)
			continue
		if s["do"] == "riddle":
			var q: String = s["pairs"][int(F.left()[0])][1]
			if guard == 1:
				await _go_to("zofia")
				await key(KEY_F)
				ok(F.left().size() == 4, "the wrong person says no")
				await press("Way2")                                    # (and has all their usual things to do)
				await wait(0.2)
				ok(F.left().size() == 4, "but talks to you as ever: %s" % h.page)
				h.close()
				await wait(0.2)
			await _go_to(q)
			await key(KEY_F)
			await wait(0.3)
			continue
		var t: Array = F.target()
		if t.is_empty():
			ok(false, "nowhere to go at step %d" % n)
			return
		var before := str(l.told["feast"])
		await walk_to(t[1], 1.9)
		var p: String = await prompt()
		ok(p.begins_with("feast:") or p.begins_with("person:"), "step %d (%s): %s" % [n + 1, s["do"], str(l.offer())]) if not (p.begins_with("feast:") or p.begins_with("person:")) else null
		await key(KEY_F)
		await wait(0.3)
		if h.page == "" and before == str(l.told["feast"]) and not F.done_today():
			ok(false, "F did nothing at step %d: %s, at %s" % [n + 1, str(l.offer()), str(w.global_position)])
			return
	for i in 8:
		if h.page == "card":
			await press("Close")
		await wait(0.2)
	ok(F.done_today() and F.done(id) == 1, "%s is done, at %s; in the basket: %s" % [id, l.clock(), str(l.bag)])
	ok(F.info()["food"].all(func(k: String) -> bool: return l.has(k)), "with what it brings")


var _end_early := false
func _go_to(who: String) -> void:
	var f: Node3D = l.folk[who]
	await walk_to(f.global_position, 2.2)

