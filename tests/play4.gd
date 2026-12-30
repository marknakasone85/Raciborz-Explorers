extends "res://tests/play3.gd"
## Step four, the pools, with the real keys (--test=play4 --profile=t_play4_x --part=slides|swim|surf|pads|edges|visit, no window)

func ready_rules() -> void:
	l.told["rules"] = true


## What a level needs: somebody who plays it well, and somebody who only bangs on the keys
func slides() -> void:
	ready_rules()
	w.place(Vector3(-20.6, 4.0, -680.0), 0.0)
	await wait(0.3)
	for lv: int in [1, 2, 3]:
		await to_person("nela")
		await key(KEY_F)
		ok(h.page == "ask", "Nela asks which")
		await press("Way%d" % lv)
		var g: Control = h._page
		await key(KEY_SPACE)
		ok(g.me["v"] == 0.0 and g.phase == "light", "red: I'm not let go")
		while g.phase == "light":
			await get_tree().process_frame
		await wait(0.2)
		await key(KEY_SPACE)
		var t := 0.0
		while not g.over and t < 60.0:
			g.lean = g._best(g.me)
			await get_tree().process_frame
			t += 1.0 / 60.0
		ok(g.over and int(l.stars.get("nela", 0)) == lv, "slide %d: mine %.1f s, Nela's %.1f s (%s), top %.1f m, fastest %.0f km/h" % [lv, g.me["t"], g.her["t"], g.her["done"], g.top, g.fastest * 3.6])
		await press("Bye")
		ok(not w.frozen and w.cam.current and w.fits(w.global_position), "standing at the bottom")
		await shut()
		ok(not w._wall_between(w.global_position + Vector3.UP, w.global_position + Vector3(-3, 1, 0)), "with room to walk off")
	ok("wafers" in l.bag, "wafers from Nela")
	for lv: int in [1, 2, 3, 4] if not Settings.has_arg("watch") else [4]:                                    # hands off, never pushing
		town.lido.game("slide", lv)
		var g: Control = h._page
		var t := 0.0
		while not g.over and t < 90.0:
			await get_tree().process_frame
			t += 1.0 / 60.0
		ok(g.over, "slide %d with no hands: %.1f s, top %.1f, Nela %s" % [lv, g.me["t"], g.top, g.her["done"]])
		await press("Bye")
		await shut()
	town.lido.game("slide", 4)                                      # once more, straight after: with the new one's camera
	var first: Control = h._page
	first.finish(["x", "x"], ["x", "x"], true, "", 0)
	await press("Again")
	await wait(0.3)
	ok(h._page != first and h.page == "play" and h._page.cam.current and w.frozen, "once more: its own camera, and I'm not standing about")
	await key(KEY_ESCAPE)
	await wait(0.2)
	ok(w.cam.current and not w.frozen, "and back to my own eyes")
	town.lido.game("slide", 2)
	await wait(1.0)
	await key(KEY_ESCAPE)
	ok(h.page == "" and not w.frozen and w.cam.current, "Esc: out of it")


func swim() -> void:
	ready_rules()
	w.place(Vector3(-19.4, 4.0, -668.0), 0.0)
	await wait(0.3)
	for lv: int in [1, 2, 3]:
		await to_person("tomek")
		await key(KEY_F)
		await press("Way%d" % lv)
		var g: Control = h._page
		var t := 0.0
		while not g.over and t < 120.0:
			await get_tree().process_frame
			t += 1.0 / 60.0
			var n := roundi(g.clock / g.beat())
			if g.clock > 0.0 and n != g._beat_n and g.clock > n * g.beat() + 0.03:
				await key(KEY_A if n % 2 == 0 else KEY_D)
			if g.breath < 35.0:
				await key(KEY_SPACE)
		ok(int(l.stars.get("tomek", 0)) == lv, "race %d: %.1f s, %d lengths left for %s" % [lv, g.clock, g.other_legs, g.NAMES[lv]])
		await press("Bye")
		ok(not w.frozen and w.global_position.y > 3.8, "out of the water")
		await shut()
	ok("kompot" in l.bag, "kompot")
	if Settings.has_arg("watch"):
		return
	town.lido.game("swim", 1)                                       # somebody who presses anything
	var g: Control = h._page
	var i := 0
	while not g.over and i < 60 * 120:
		await get_tree().process_frame
		i += 1
		if i % 13 == 0:
			g.stroke(i / 13 % 2)
	ok(g.over, "banging away: %.1f s, first: %s" % [g.clock, g.other_legs > 0])


func surf() -> void:
	ready_rules()
	w.place(Vector3(-38.0, 4.0, -724.0), 0.0)
	await wait(0.3)
	for lv: int in [1, 2, 3]:
		for again in 4:
			await to_person("igor")
			await key(KEY_F)
			await press("Way%d" % lv)
			var g: Control = h._page
			while not g.over:
				await get_tree().process_frame
				var to := Vector2(0.0, 0.45)
				var best := 9.0
				for q: Array in g.items:                             # to the nearest star, round the balls
					if q[0] != "ball" and q[2] > g.v - 0.05 and absf(q[1] - g.u) + (q[2] - g.v) < best:
						best = absf(q[1] - g.u) + (q[2] - g.v)
						to = Vector2(q[1], 0.40)
				var a := Vector2(clampf((to.x - g.u) * 5.0 - g.vu, -1, 1), clampf((to.y - g.v) * 5.0, -1, 1))
				for q: Array in g.items:
					if q[0] == "ball" and absf(q[1] - g.u) < 0.26 and q[2] - g.v < 0.28 and q[2] > g.v - 0.08:
						a.x = -1.0 if q[1] > g.u or g.u > 0.7 else 1.0
				if lv == 3 and g.spins < 2 and g.clock > 4.0 and g.h <= 0.0 and g.down <= 0.0 and g.clock < 34.0 and not g.items.any(func(q: Array) -> bool: return q[0] == "ball" and absf(q[1] - g.u) < 0.4 and absf(q[2] - g.v) < 0.4):
					g.jump()
				if g.h > 0.0:
					a.x = 1.0 if g.spin < 5.9 else 0.0
				g.hand = a
			print("ok       wave %d: %d points, %d turns" % [lv, g.points, g.spins])
			await press("Bye")
			await shut()
			if int(l.stars.get("igor", 0)) >= lv:
				break
		ok(int(l.stars.get("igor", 0)) == lv, "%d stars with Igor" % lv)
	ok(w.fits(w.global_position) and not w.frozen, "back on dry land")


func pads() -> void:
	ready_rules()
	var L: Node3D = town.lido
	for lv: int in [1, 2, 3]:
		w.place(Vector3(-19.4, 4.0, -651.6), PI * 0.5)
		await wait(0.3)
		await to_person("hania")
		await key(KEY_F)
		await press("Way%d" % lv)
		if lv == 1:                                                    # just the last pad, from the other bank: that's no crossing
			w.place(L.pads[L.PADS - 1][0].position + Vector3.UP * 0.3, PI * 0.5)
			await wait(0.3)
			w.place(Vector3(-48.6, 4.0, L.PADS_Z), PI * 0.5)
			await wait(0.3)
			ok(L.task == 1 and L.far == 0, "the last pad alone doesn't count")
		for again in 6:
			await walk_to(Vector3(-20.6, 0, L.PADS_Z), 0.3)
			for i in L.PADS + 1:
				var p: Vector3 = L.pads[i][0].position if i < L.PADS else Vector3(-48.6, 4, w.global_position.z)
				var t := 0.0
				var up := false
				while t < 3.0 and not L.wet(w.global_position):
					if i < L.PADS:
						p = L.pads[i][0].position
					var d := Vector3(p.x - w.global_position.x, 0, p.z - w.global_position.z)
					if d.length() < 0.30 and w.is_on_floor():
						break
					w.drive = d.normalized() * minf(3.2, d.length() * 6.0)
					if not up and w.is_on_floor() and t > 0.05:
						up = true
						w.velocity.y = 5.6
					t += 1.0 / 60.0
					await get_tree().physics_frame
				w.drive = Vector3.INF
				if L.wet(w.global_position):
					break
			await wait(0.3)
			if L.task == 0:
				break
			if L.wet(w.global_position):
				print("     splash at %.1f" % w.global_position.x)
				await out_of_water(Vector3(1, 0, 0))
		await shut()
		ok(int(l.stars.get("hania", 0)) == lv, "pads %d: %d stars" % [lv, int(l.stars.get("hania", 0))])
	ok("cherries" in l.bag, "cherries in a jar")


func out_of_water(way: Vector3) -> bool:
	var t := 0.0
	while town.lido.wet(w.global_position) and t < 30.0:
		w.drive = way.normalized() * 3.2
		t += 1.0 / 60.0
		await get_tree().physics_frame
	w.drive = Vector3.INF
	await wait(0.4)
	return not town.lido.wet(w.global_position) and w.global_position.y > 3.7


## In anywhere, out in every direction (nobody may get stuck in the water)
func edges() -> void:
	ready_rules()
	var L: Node3D = town.lido
	var n := 0
	var only := Settings.arg("of")                                  # (one pool, so that three can go side by side)
	for id: String in ["big", "lanes", "rec"] if only == "" else [only]:
		var r: Rect2 = L.POOLS[id][0]
		for c: Vector2 in [Vector2(0.12, 0.12), Vector2(0.88, 0.12), Vector2(0.5, 0.5), Vector2(0.12, 0.88), Vector2(0.88, 0.88)]:
			for i in 8:
				var p: Vector2 = r.position + r.size * c
				if id == "big" and p.distance_to(Vector2(-36.5, -659.5)) < 3.4:
					p += Vector2(4.5, 0)
				w.place(Vector3(p.x, 4.4, p.y), 0.0)
				await wait(0.5)
				if not L.wet(w.global_position):
					print("     not in at %.1f, %.1f: y %.2f" % [p.x, p.y, w.global_position.y])
				var d := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 8.0 + 0.1)
				var out: bool = await out_of_water(d)
				if not out:                                             # (round what's in the way, as anybody would)
					out = await out_of_water(d.rotated(Vector3.UP, 1.2))
				if out and w.fits(w.global_position):
					n += 1
				else:
					ok(false, "%s from %.0f, %.0f to %.1f: at %.1f, %.2f, %.1f" % [id, p.x, p.y, TAU * i / 8.0, w.global_position.x, w.global_position.y, w.global_position.z])
	ok(n == (120 if only == "" else 40), "out of the water %d times" % n)
	if only in ["lanes", "rec"]:
		return
	for q: Array in [["the ring", Vector3(-36.5, 6.2, -659.5)], ["a slide's floor", Vector3(-50, 6.0, -690)], ["under the Boomerang", Vector3(-56, 6.0, -708)], ["the castle", Vector3(-73, 9.5, -691)], ["the paddling pool", Vector3(-60, 4.4, -676)]]:
		w.place(q[1], 0.0)
		await wait(1.6)
		var free := false
		for i in 12:
			w.place(w.global_position, 0.0)
			var from := w.global_position
			w.drive = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 12.0) * 3.2
			await wait(1.6)
			free = free or from.distance_to(w.global_position) > 3.0
			w.drive = Vector3.INF
			if free:
				break
		ok(free or not w.way_out().is_equal_approx(w.global_position), "%s: %s (at %.1f, %.1f, %.1f)" % [q[0], "I can walk off" if free else "only the menu's way out", w.global_position.x, w.global_position.y, w.global_position.z])


## A child comes by bus, walks in, meets everybody, eats, takes a picture
func visit() -> void:
	var B: Node3D = town.bus
	w.place(B.front(B.nearest(town.head["stops"], -6, 44)) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await key(KEY_F)
	await press("To_Baseny H2Ostróg")
	await wait(0.6)
	await key(KEY_SPACE)
	await wait(0.4)
	ok(w.global_position.distance_to(Vector3(68, w.global_position.y, -626.5)) < 5.0 and w.is_on_floor(), "off the bus at the pools")
	await walk_to(Vector3(-12, 0, -645.6), 1.4)
	ok(town.lido.inside(w.global_position), "through the gate, on foot")
	l._look_round()
	await wait(0.3)
	await to_person("tomek")
	await key(KEY_F)
	ok(h.page == "card" and l.told.has("rules"), "first the three rules")
	await key(KEY_F)
	await wait(0.2)
	ok(h.page == "ask", "then the race")
	await key(KEY_ESCAPE)
	for who: String in ["hania", "nela", "igor"]:
		await to_person(who)
	await walk_to(Vector3(town.lido.KIOSK.x, 0, town.lido.KIOSK.y + 2.6), 0.8)
	ok((await prompt()) == "lido:kiosk", "the kiosk")
	var had: int = l.money
	await key(KEY_F)
	await press("Way1")
	ok(l.money == had - 4, "an ice cream")
	await walk_to(Vector3(town.lido.FOOT.x + 1.0, 0, town.lido.FOOT.y), 0.8)
	ok((await prompt()) == "lido:up", "the way up: %s" % str(l.offer()))
	ok("The H2Ostróg pools" in l.been, "a new place on the map")
	await key(KEY_M)
	ok(h.page == "map", "and the map opens")
	await key(KEY_ESCAPE)


## Every card of instructions: they fit on the screen, they come once, and they lead on into the game
func how() -> void:
	l.told.erase("how_all")
	ready_rules()
	for id: String in h.How.LIST:
		h.how(id, Callable(), true)
		await get_tree().process_frame
		await get_tree().process_frame
		var c: Control = h._page.get_child(0)
		ok(h.page == "how" and c.size.y < 880.0 and c.size.x < 1500.0, "%s: %d x %d" % [id, c.size.x, c.size.y])
		await key(KEY_F)
		ok(h.page == "", "F closes it")
	for who: String in l.People.FRIENDS:
		ok(h.How.OF.has(who), "%s has instructions" % who)
	l.told = {"letter": true, "rules": true}
	town.lido.game("surf", 1)
	ok(h.page == "how", "first how it goes")
	await press("Start")
	ok(h.page == "play" and h._page.level == 1, "then the game itself")
	await key(KEY_ESCAPE)
	town.lido.game("surf", 1)
	ok(h.page == "play", "the second time straight in")
	await key(KEY_ESCAPE)
	town.lido.game("surf", 3)
	ok(h.page == "how", "but a new level says what's new")
	await key(KEY_SPACE)
	ok(h.page == "play" and h._page.level == 3, "Space: go")
	await key(KEY_ESCAPE)
	w.place(l.folk["hania"].global_position + Vector3(1.6, 0.2, 0), 0.0)
	await wait(0.3)
	await key(KEY_F)
	await press("Way1")
	ok(h.page == "how" and town.lido.task == 0, "the lily pads: how")
	await press("Start")
	ok(town.lido.task == 1 and h.page == "", "and off")
	h.open("friends")
	await press("How_nela")
	ok(h.page == "how", "the ? on the friends' page")
	for i in 3:
		await press("Start")
	ok(h.page == "", "three cards, one after another")
