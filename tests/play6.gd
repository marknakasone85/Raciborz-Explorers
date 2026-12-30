extends "res://tests/play5.gd"
## Step six, with real keys and clicks (--test=play6 --profile=t_play6_x --part=museum|solve|quakes|restaurant|geo; --map=east: bison)

## Every new puzzle, made many times: can it be solved, and does solving it win?
func solve() -> void:
	for lv: int in [1, 2, 3]:
		for k in 12:
			var g: Control = await puzzle("signs", lv)
			while not g.over:
				g.put(g.word[g.at_()] if g.at_() >= 0 else "A")
				g.step(0.3)
			if not (g.word.replace(" ", "").length() >= 3 and g.over):
				ok(false, "signs %d" % lv)
			h.close()
			await get_tree().process_frame
		ok(true, "signs, level %d" % lv)
		var pieces := []
		for k in 8:
			var g: Control = await puzzle("vase", lv)
			pieces.append(g.pieces.size())
			for i in g.pieces.size():
				var q: Array = g.pieces[i]
				var top := true                                  # (you must be able to pick up every one of them)
				g.click(q[2], false)
				var got: int = g.hand
				if got < 0:
					top = false
					break
				while g.pieces[got][3] != 0:
					g.click(g.pieces[got][2], true)
				g.click(g.pieces[got][1], false)
			for q: Array in g.pieces.filter(func(z: Array) -> bool: return not z[4]):
				g.click(q[2], false)
				while g.hand >= 0 and g.pieces[g.hand][3] != 0:
					g.turn()
				if g.hand >= 0:
					g.click(g.pieces[g.hand][1], false)
			for t in 100:
				g.step(0.05)
			if not g.over:
				ok(false, "vase %d: %d of %d in place" % [lv, g.pieces.filter(func(z: Array) -> bool: return z[4]).size(), g.pieces.size()])
			h.close()
			await get_tree().process_frame
		ok(true, "vase, level %d: %s pieces" % [lv, pieces])
	for lv: int in [2, 3]:
		var g: Control = await puzzle("jugs", lv)
		var most := 0
		while not g.over:
			if g._done_t < 0.0:
				var w: Array = g.way()
				most = maxi(most, w.size())
				g.pour(w[0][0], w[0][1])
			g.step(0.4)
		ok(g.over, "buckets, level %d: %d moves at most" % [lv, most])
		h.close()
		await get_tree().process_frame


func quakes() -> void:
	for lv: int in [1, 2, 3]:
		for k in 10:
			var g: Control = await puzzle("quake", lv)
			var worst := 0
			while not g.over:
				if g.picked < 0:
					if lv < 3:
						g.answer(g.answers.find(g.kind if lv == 1 else g.gap * 8))
					else:                                         # like somebody who thinks: from the middle, towards what fits better
						var p := Vector2(400, 300) if g.guesses.is_empty() else (g.guesses[-1] as Vector2)
						var best := p
						var err := func(q: Vector2) -> float: return g.stations.reduce(func(a: float, s: Array) -> float: return a + absf(q.distance_to(s[1]) * g.KM - s[2]), 0.0)
						for i in 200:
							var q := p + Vector2.from_angle(i * 2.4) * (4.0 + i * 1.1)
							if err.call(q) < err.call(best):
								best = q
						g.guess(best)
						worst = maxi(worst, g.guesses.size())
				g.step(0.5)
			if g.right < g.rounds():
				ok(false, "quake %d: %d of %d, %d guesses" % [lv, g.right, g.rounds(), worst])
			h.close()
			await get_tree().process_frame
		ok(true, "quake, level %d" % lv)


func _best_order(g: Control) -> void:
	g.order = [[1, 1, 0, 0, 0, 1, 0, 0, 0], [0, 0, 0, 0, 0, 3, 0, 0, 0], [0, 0, 0, 0, 1, 1, 0, 2, 0]][g.rule]


## In the restaurant: to the counter, and all three levels with clicks
func restaurant() -> void:
	var c: Vector3 = town.rooms._counter("restaurant")
	w.place(town.start_place() + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await walk_to(c, 1.5)
	ok((await prompt()) == "restaurant", "at the counter: %s" % str(l.offer()))
	for lv: int in [1, 2, 3]:
		if h.page == "":
			await key(KEY_F)
		await press("Way%d" % lv)
		await get_tree().process_frame
		var g: Control = h._page
		await get_tree().process_frame
		var t := 0
		while not g.over and t < 3000:
			t += 1
			if g.picked < 0:
				match lv:
					1: await tap(g, g._spot(g.ways.find_custom(func(q: Array) -> bool: return q[1])).get_center())
					2:
						_best_order(g)
						ok(g.cost() <= g.budget and g.order_ok(), "%s for %d of %d zł" % [g.wish[0], g.cost(), g.budget])
						await tap(g, g._spot(0).get_center())
					3: await tap(g, g._spot(0 if g.said_sum == g.total() else 1).get_center())
			await get_tree().process_frame
		ok(g.over and int(l.stars.get("dorota", 0)) == lv, "level %d" % lv)
		await press("Bye")
		await shut()


## In by the real door, round everything, both puzzles once with clicks, and out again
func museum() -> void:
	var M: Node3D = town.museum
	w.place(Vector3(-207, town.floor_at(-207, -122) + 0.2, -122), 0.0)
	await wait(0.3)
	await walk_to(M.at(0, 0, -2.2), 0.7)
	ok(M.holds(w.global_position), "through the door, %.2f above the floor" % (w.global_position.y - M.F))
	await to_person("klara")
	await key(KEY_F)
	await wait(0.2)
	for id: String in M.looks.keys() + M.games.keys():
		var p: Vector2 = (M.looks[id] if M.looks.has(id) else M.games[id])[0]
		await walk_to(M.at(p.x, 0, p.y + (1.75 if id == "look_lady" else 0.0)) if id != "look_lady" else M.at(p.x + 1.75, 0, p.y), 0.8)
		ok((await prompt()) == "museum:" + id, "%s: %s" % [id, str(l.offer())])
		await key(KEY_F)
		await get_tree().process_frame
		if M.looks.has(id):
			ok(h.page == "card", "something to read")
			await press("Close")
			continue
		await press("Way1")
		await get_tree().process_frame
		var g: Control = h._page
		await get_tree().process_frame
		var t := 0
		while not g.over and t < 4000:
			t += 1
			if g._done_t < 0.0:
				if id == "signs":
					await tap(g, g._letter(g.LETTERS.find(g.word[g.at_()])))
				else:
					var q: Array = g.pieces.filter(func(z: Array) -> bool: return not z[4])
					if not q.is_empty():
						await tap(g, q[0][2])
						if g.hand >= 0:
							await tap(g, g.pieces[g.hand][1])
			await get_tree().process_frame
		ok(g.over and M.done(id) == 1, "%s solved" % id)
		await press("Bye")
		await shut()
	ok(int(l.stars.get("klara", 0)) == 1, "a star from Pani Klara, %d zł" % l.money)
	await walk_to(M.at(0, 0, 4.5), 0.9)
	ok(not M.holds(w.global_position), "and out again")


## Up the steps, jump on the plate, read a quake
func geo() -> void:
	var O: Node3D = town.geo
	w.place(town.bus.front(town.Sowa.STOP) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await walk_to(O.at(O.DOOR, 0, 2.6), 0.7)
	ok(O.holds(w.global_position), "up the steps and in")
	for id: String in O.looks:
		var p: Vector2 = O.looks[id][0]
		await walk_to(O.at(p.x, 0, p.y), 0.8)
		ok((await prompt()) == "geo:" + id, "%s: %s" % [id, str(l.offer())])
		if id == "look_live":
			var was: float = O._peak
			await key(KEY_SPACE)
			await wait(1.2)
			ok(O._peak > 0.8, "a jump shows on the screen: %.2f, then %.2f" % [was, O._peak])
		await key(KEY_F)
		await get_tree().process_frame
		await press("Close")
	await to_person("jerzy")
	await key(KEY_F)
	await press("Way1")
	await get_tree().process_frame
	var g: Control = h._page
	await get_tree().process_frame
	var t := 0
	while not g.over and t < 4000:
		t += 1
		if g.picked < 0:
			await tap(g, g._spot(g.answers.find(g.kind)).get_center())
		await get_tree().process_frame
	ok(int(l.stars.get("jerzy", 0)) == 1, "a star from Pan Jerzy")
	await press("Bye")
	await shut()
	await walk_to(O.at(O.DOOR, 0, 7.5), 0.9)
	ok(not O.holds(w.global_position), "and out again")


## From the stop to the farm, hay into three racks, the herd comes, two kinds of buckets
func bison() -> void:
	var B: Node3D = town.bison
	w.place(town.bus.front(B.STOP) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	ok(w.is_on_floor() and (await prompt()) == "bus:page", "at the stop")
	await to_person("grzegorz")
	await key(KEY_F)
	await press("Way1")
	await get_tree().process_frame
	ok(B.task == 1 and B.status() != "", "hay: " + B.status())
	for i in 3:
		await walk_to(B._at(B._hay_at()), 1.6)
		ok((await prompt()) == "bison:hay", "at the shed: %s" % str(l.offer()))
		await key(KEY_F)
		var r: int = B._next()
		await walk_to(B._at(B.RACKS[r] + Vector2(1.6, 0)), 1.0)
		ok((await prompt()) == "bison:rack%d" % r, "at rack %d" % (r + 1))
		await key(KEY_F)
		await wait(0.5)
	ok(B.task == 0 and h.page == "card" and int(l.stars["grzegorz"]) == 1, "three racks, a star")
	await press("Close")
	await wait(14.0)
	ok(B.herd.any(func(a: Node3D) -> bool: return B.RACKS.any(func(q: Vector2) -> bool: return Vector2(a.global_position.x, a.global_position.z).distance_to(q) < 6.0)), "somebody's come to eat")
	ok(B.herd.all(func(a: Node3D) -> bool: return B.PEN.has_point(Vector2(a.global_position.x, a.global_position.z))), "all six inside the fence")
	ok(l.seen.has("bison"), "in the animal book")
	for lv: int in [2, 3]:
		await to_person("grzegorz")
		await key(KEY_F)
		await press("Way%d" % lv)
		await get_tree().process_frame
		var g: Control = h._page
		await get_tree().process_frame
		var t := 0
		while not g.over and t < 5000:
			t += 1
			if g._done_t < 0.0:
				var m: Array = g.way()
				await tap(g, Vector2(110, 200) if m[0][0] < 0 else g._spot(m[0][0]))
				await tap(g, Vector2(g.wide - 110, 470) if m[0][1] < 0 else g._spot(m[0][1]))
			await get_tree().process_frame
		ok(int(l.stars["grzegorz"]) == lv, "buckets, level %d" % lv)
		await press("Bye")
		await shut()


## Fishing, played by somebody who watches the float: every bait, every phase
func fishy() -> void:
	var G: Node3D = town.gear
	l.money = 500
	for id: String in ["rod", "box", "net", "spoon", "twister"]:
		G.buy(id)
	ok(G.taken() == 4 and G.with_me("spoon") and G.with_me("net"), "four places full: %d" % G.taken())
	G.buy("camera")
	ok(G.owned("camera") and not G.with_me("camera"), "no room: the camera waits at home")
	ok(not G.move("camera"), "and won't fit")
	ok(G.move("rod") and G.move("camera") and G.with_me("camera") and not G.with_me("rod"), "the rod stays, the camera comes")
	G.move("camera")
	G.move("rod")
	var lost := 0
	var kept := 0
	for w_: String in ["canal", "oder"]:
		var g: Control = load("res://scripts/fish_game.gd").new()
		g.water = w_
		h.play(g, true)
		await get_tree().process_frame
		g.set_process(false)
		for n in 150:
			if g.stage == "look":
				break
			var b: Array = g.baits()
			g.click(g._bait_at(n % b.size()), false)
			var f: Array = g.shoal.filter(func(q: Array) -> bool: return b[n % b.size()] in g.Fish.LIST[q[0]]["bait"])
			if f.is_empty():
				continue
			var q: Array = f[n % f.size()]
			var x: float = q[1].x if not g.Fish.LIST[q[0]].has("weeds") else g.weeds[0]
			g.click(Vector2(clampf(x, 240, 940), lerpf(g.TOP, g.FLOOR, 0.10 + 0.40 * g.Fish.LIST[q[0]]["deep"])), false)
			var t := 0
			var e := InputEventKey.new()
			e.physical_keycode = KEY_SPACE
			while g.stage in ["wait", "reel", "net"] and t < 9000:
				t += 1
				if g.stage == "wait" and g.under > 0.0 and g.under < 1.0:
					g.strike()
				elif g.stage == "reel":
					e.pressed = not g.pulls and g.strain < 0.8
					Input.parse_input_event(e.duplicate())
					Input.flush_buffered_events()
				elif g.stage == "net" and absf(sin(g.swing)) < 0.25:
					g.scoop()
				g.step(1.0 / 60.0)
				if g.stage == "wait" and g._wait > 8.8:
					break
			e.pressed = false
			Input.parse_input_event(e.duplicate())
			if g.stage == "look":
				var full: bool = town.fishing.bucket().size() >= 5
				var may: bool = g.Fish.ok(g.catch_[0], g.catch_[1])
				var had: int = town.fishing.bucket().size()
				g.keep(true)
				if town.fishing.bucket().size() != had + int(may and not full):
					ok(false, "kept wrongly: %s" % str(g.catch_))
				kept += int(may and not full)
				if full:
					l.told["fish"] = []
			elif t < 8999:
				lost += 1
		h.close()
		await get_tree().process_frame
	print("     %s, %d kept, %d got away or didn't bite" % [town.fishing.kinds(), kept, lost])
	ok(town.fishing.kinds().size() == 10 and int(l.stars.get("zenek", 0)) == 3, "all ten kinds, three stars")
	l.money = 0
	l.told["fish"] = [["carp", 60], ["roach", 20]]
	var v: int = town.fishing.value()
	town.fishing.talk("halina")
	await press("Way1")
	ok(l.money == v and town.fishing.bucket().is_empty(), "sold for %d" % v)


## The whole way in the town: buy the camera, the jetty on the Oder, the stall, the stove, the milk bar
func market() -> void:
	l.money = 60
	w.place(town.start_place() + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await walk_to(l.shop_at("photo"), 0.8)
	ok((await prompt()) == "photos", "Pan Edek's counter")
	await key(KEY_F)
	await press("Way1")
	ok(h.page == "gearshop", "what he sells")
	await press("Gear_camera")
	ok(town.gear.with_me("camera") and l.money >= 36 and l.money < 45, "a camera of my own, %d zł left" % l.money)
	await key(KEY_ESCAPE)
	await to_person("gienek")
	await key(KEY_F)
	await wait(0.2)
	await walk_to(town.fishing.end(), 0.9)
	ok(absf(w.global_position.y - town.fishing.deck) < 0.1 and (await prompt()) == "fish:go", "on the jetty: %s" % str(l.offer()))
	await key(KEY_F)
	ok(h.page == "", "no rod: they tell me where to get one")
	town.gear._all()["rod"] = "back"
	town.gear._all()["box"] = "back"
	await key(KEY_F)
	ok(h.page == "play", "fishing")
	await press("Leave")
	l.told["fish"] = [["carp", 50], ["perch", 30]]
	await to_person("halina")
	ok((await prompt()) == "person:halina", "at the stall")
	await key(KEY_F)
	await press("Way2")
	await walk_to(town.flat.to_global(town.flat.at(0.0, 0.0, town.flat.deep - 1.5)), 0.6)
	ok((await prompt()) == "fish:fry", "at my stove: %s" % str(l.offer()))
	await key(KEY_F)
	ok(h.page == "card" and int(l.told["fried"]) > 0, "fried: worth %s" % str(l.told["fried"]))
	await press("Close")
	await wait(2.6)
	var c: Vector3 = town.flat.to_global(town.gear._spot() + Vector3(-town.flat.s * 0.8, 0, 0))
	await walk_to(c, 0.6)
	ok((await prompt()) == "gear:chest", "my chest: %s" % str(l.offer()))
	await key(KEY_F)
	ok(h.page == "chest", "what will I take?")
	await press("Gear_camera")
	ok(not town.gear.with_me("camera"), "the camera stays at home")
	await key(KEY_ESCAPE)
	var m: int = l.money
	await walk_to(l.shop_at("milkbar"), 0.8)
	await key(KEY_F)
	await press("Fried")
	ok(l.money > m, "the milk bar pays: %d zł" % l.money)
	await key(KEY_ESCAPE)


## Cat food, two meals, off to the shelter
func cats() -> void:
	l.money = 30
	w.place(town.start_place() + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await walk_to(l.shop_at("deli"), 0.8)
	await key(KEY_F)
	for i in 3:
		await press("CatFood")
	ok(int(l.pocket.get("catfood", 0)) == 3 and l.money < 30, "three tins")
	await key(KEY_ESCAPE)
	await to_person("wanda")
	await key(KEY_F)
	await wait(0.2)
	var C: Node3D = town.critters
	ok(C.colony.size() == 5, "five cats round the hospital")
	for m in 2:
		var cat: Node3D = C.colony[0][0]
		await walk_to(cat.global_position, 1.8)
		var second: bool = (await prompt()) != "critters:feedcat" and not l.other().is_empty() and l.other()[0] == "critters:feedcat"          # (somebody's in the way: then it's E)
		ok(l.offer()[0] == "critters:feedcat" or second, "meal %d: %s, %s" % [m + 1, str(l.offer()), str(l.other())])
		await key(KEY_E if second else KEY_F)
		await wait(3.5)
	ok(C.friend != null and C.friend.has_meta("cat"), "it trusts me")
	await to_person("magda")
	await wait(1.0)
	await key(KEY_F)
	await wait(0.3)
	ok(C.saved_cats() == 1 and int(l.stars.get("wanda", 0)) == 1 and C.colony.size() == 4, "one's safe, a star, %d zł" % l.money)


## Out east: from the stop to the village shop, buy, down to the jetty
func lake() -> void:
	l.money = 40
	w.place(town.bus.front(town.fishing.STOP) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	ok(w.is_on_floor() and (await prompt()) == "bus:page", "at the stop")
	await to_person("zenek")
	await key(KEY_F)
	await press("Way1")
	for id: String in ["rod", "box", "net"]:
		await press("Gear_" + id)
	ok(town.gear.with_me("rod") and town.gear.with_me("box") and town.gear.with_me("net") and l.money < 12, "rod, box, net: %d zł left" % l.money)
	await key(KEY_ESCAPE)
	await walk_to(town.fishing.end(), 0.9)
	ok((await prompt()) == "fish:go", "at the end of the jetty: %s, I am at %s, the end at %s" % [str(l.offer()), str(w.global_position), str(town.fishing.end())])
	await key(KEY_F)
	ok(h.page == "play" and h._page.water == "canal", "in the canal")
	await press("Leave")
	await key(KEY_B)
	ok(h.page == "bag", "what's on my back")
	await key(KEY_ESCAPE)


## The four street games, each level played well many times: can they be won, and are they fair?
func street() -> void:
	for lv: int in [1, 2, 3]:
		for k in 6:
			var g: Control = await puzzle("cups", lv)
			while not g.over:
				if g.stage == "ask":
					g.pick(g.ball)
				g.step(0.05)
			ok(g.right == 3, "cups %d" % lv) if g.right != 3 else null
			h.close()
			await get_tree().process_frame
			g = await puzzle("nim", lv)
			var t := 0
			while not g.over and t < 500:
				t += 1
				if g.yours:
					g.take(maxi(1, g.best(g.left)))
				g.step(0.5)
			if not g.over or g.left > 0 or g.yours == false:
				ok(false, "matchsticks %d: played right, and still not won" % lv)
			h.close()
			await get_tree().process_frame
			g = await puzzle("fib", lv)
			while not g.over:
				if g.picked < 0:
					g.answer(g.lines.find_custom(func(q: Array) -> bool: return q[1]))
				g.step(0.5)
			if g.right != 4:
				ok(false, "fib %d" % lv)
			h.close()
			await get_tree().process_frame
		var pts: Array = []
		for k in 8:
			var g: Control = await puzzle("caps", lv)
			while not g.over:
				var want: float = (g.target - g.START).angle()
				if g.stage == "aim" and absf(g.angle() - want) < 0.035:
					g.press_()
				elif g.stage == "power" and absf(g.force - g.force_for(g.START.distance_to(g.target))) < 0.03:
					g.press_()
				g.step(1.0 / 60.0)
			pts.append(g.points)
			h.close()
			await get_tree().process_frame
		var need := 8
		ok(pts.filter(func(p: int) -> bool: return p >= need).size() >= 6, "level %d: caps by somebody careful: %s, %d needed" % [lv, pts, need])


## A whole story: three games with Pan Heniek, the church, the next morning
func friends() -> void:
	var W: Node3D = town.wanderers
	w.place(Vector3(-38, town.floor_at(-38, 640) + 0.2, 640), 0.0)
	await wait(0.4)
	for id: String in ["heniek", "zbyszek", "lucyna"]:
		await to_person(id)
		ok((await prompt()) == "person:" + id, "beside %s" % id)
	await to_person("heniek")
	for lv: int in [1, 2, 3]:
		await key(KEY_F)
		await press("Way1")
		await get_tree().process_frame
		var g: Control = h._page
		await get_tree().process_frame
		ok(g.level == lv, "his game, level %d" % lv)
		while not g.over:
			if g.stage == "ask":
				await tap(g, Vector2(g.cups[g.ball], 400))
			await get_tree().process_frame
		await press("Bye")
		await shut()
		ok(W.state("heniek") == lv, "%d hearts" % lv)
	await key(KEY_F)
	await press("Way1")
	ok(h.page == "card" and W.state("heniek") == 4 and int(l.stars.get("street", 0)) == 1, "he'll go to the church, + a star")
	await press("Close")
	await wait(0.3)
	var f: Node3D = l.folk["heniek"]
	ok(f.global_position.distance_to(Vector3(W.CHURCH.x, f.global_position.y, W.CHURCH.y)) < 4.0, "he's by the church")
	await to_person("rudi")
	await to_person("maria")
	ok((await prompt()) == "person:maria", "beside Sister Maria")
	await key(KEY_F)
	await wait(0.2)
	await to_person("heniek")
	await key(KEY_F)
	await wait(0.2)
	l.day += 1
	await wait(0.5)
	ok(W.state("heniek") == 5, "next morning he's a new man")
	await to_person("heniek")
	ok(Vector2(w.global_position.x, w.global_position.z).distance_to(W.WHO["heniek"]["then"]) < 5.0 and (await prompt()) == "person:heniek", "in Park Roth, with the roses")
	await key(KEY_F)
	await wait(0.2)


func _steer(to: Vector3) -> void:                                   # towards there
	var d := to - w.global_position
	var want := atan2(-d.x, -d.z)
	w.auto = Vector2(clampf(angle_difference(w.rotation.y, want) * 2.5, -1.0, 1.0), 1.0 if absf(angle_difference(w.rotation.y, want)) < 1.2 else 0.45)


func _to(p: Vector3, near_: float, secs := 25.0) -> bool:
	var t := 0.0
	while Vector2(p.x - w.global_position.x, p.z - w.global_position.z).length() > near_ and t < secs:
		_steer(p)
		await get_tree().physics_frame
		t += 1.0 / 60.0
	return t < secs


func _hop() -> void:
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SPACE
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().physics_frame
	await get_tree().physics_frame
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)


func _ride_it() -> void:
	var N: Node3D = town.ranch
	var guard := 0
	while N.task > 0 and guard < 60:
		guard += 1
		var i: int = N.at
		var q: Array = N.course[i]
		if q[0] == "barrel":
			var a := atan2(w.global_position.z - q[1].z, w.global_position.x - q[1].x)
			for s in 14:
				if N.at != i or N.task == 0:
					break
				a += TAU / 9.0
				await _to(q[1] + Vector3(cos(a), 0, sin(a)) * 3.6, 1.5, 6.0)
		else:
			var side := signf((w.global_position - q[1]).dot(q[2]))
			var run := 7.5
			for r: float in [7.5, 6.0, 4.5]:                         # (as long a run as the rail allows)
				var p: Vector3 = q[1] + q[2] * side * r
				if N.R.grow(-1.6).has_point(Vector2(p.x, p.z)):
					run = r
					break
				var o: Vector3 = q[1] - q[2] * side * r
				if N.R.grow(-1.6).has_point(Vector2(o.x, o.z)) and r > 6.0:
					side = -side
					break
			await _to(q[1] + q[2] * side * run, 1.4)
			var t := 0.0
			var hopped := false
			while N.at == i and N.task > 0 and t < 5.0:
				_steer(q[1] - q[2] * side * 4.0)
				var far: float = absf((w.global_position - q[1]).dot(q[2]))
				if not hopped and q[0] in ["jump", "bales", "water"] and far < maxf(1.2, absf(w.speed) * 0.27):
					hopped = true
					_hop()
				await get_tree().physics_frame
				t += 1.0 / 60.0
	w.auto = Vector2.INF


func ranch() -> void:
	var N: Node3D = town.ranch
	w.place(town.bus.front(town.bison.STOP) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	await to_person("ruta")
	await key(KEY_F)
	await press("Way1")
	ok(N.task == 1 and N.course.size() == 4, "the barrel race: " + N.status())
	await walk_to(N._at(N.GATE, 72.5), 0.8)
	await walk_to(N._at(N.GATE, 67.0), 0.8)
	await walk_to(N.horse.global_position, 2.0)
	ok((await prompt()) == "ranch:mount", "Kasztan: %s" % str(l.offer()))
	await key(KEY_F)
	ok(w.ride == "horse", "up I go")
	await _ride_it()
	ok(h.page == "card" and int(l.stars.get("ruta", 0)) == 1, "round the three barrels in %d s" % int(N.clock))
	await press("Close")
	for lv: int in [2, 3]:
		if w.ride == "horse":
			await key(KEY_F)
			ok(w.ride == "" and N.horse.visible and not w.shut_in(), "off again")
		N.talk("ruta")
		await press("Way%d" % lv)
		await get_tree().process_frame
		var g: Control = h._page
		await get_tree().process_frame
		ok(g.has_method("enough"), "the page to lay out a track")
		g.track.clear()
		var want: Array = [["jump", 2, 4, 0], ["bales", 5, 4, 0], ["barrel", 7, 3, 0], ["poles", 5, 1, 0], ["water", 3, 1, 0], ["jump", 1, 2, 1]] if lv == 2 else [["jump", 2, 4, 0], ["water", 4, 4, 0], ["bales", 6, 4, 0], ["barrel", 7, 2, 0], ["jump", 5, 1, 0], ["poles", 3, 1, 0], ["water", 1, 2, 1], ["poles", 3, 3, 0], ["jump", 5, 3, 0]]
		for q: Array in want:
			await tap(g, g._tool(g.THINGS.keys().find(q[0])).get_center())
			await tap(g, g.mid(q))
			if q[3] == 1:
				await tap(g, g.mid(q))
		ok(g.enough() and g.track == want, "%d things on it, %d jumps" % [g.track.size(), g.jumps()])
		await tap(g, g._ride().get_center())
		ok(N.task == lv and h.page == "", "out to the arena")
		await walk_to(N.horse.global_position, 2.0)
		await key(KEY_F)
		w.place(N.cell(0, 5) + Vector3.UP * 0.1, -PI * 0.5)
		await _ride_it()
		ok(h.page == "card" and int(l.stars.get("ruta", 0)) == lv, "level %d: %d s of %d, %d knocked down" % [lv, int(N.clock), int(N.par()), N.downs])
		await press("Close")
		await shut()
		if N.task > 0:
			N.task = 0
	await key(KEY_F)
	await walk_to(N._at(N.GATE, 67.0), 0.8)
	await walk_to(N._at(N.GATE, 73.0), 0.8)
	ok(not N.R.has_point(Vector2(w.global_position.x, w.global_position.z)), "out by the gate")
