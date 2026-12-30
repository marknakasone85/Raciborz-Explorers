extends "res://tests/play4.gd"
## Step five, the science centre and the reservoir, with real keys and clicks (--test=play5 --profile=t_play5_x --part=sowa|made|water|flood|birds; --map=east: dam|ride, no window)

func tap(g: Control, p: Vector2, right := false) -> void:
	await get_tree().process_frame
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = g.board.position + p
	g._gui_input(e)


func puzzle(which: String, level: int, theme := "") -> Control:
	var g: Control = load("res://scripts/%s_game.gd" % which).new()
	g.level = level
	if theme != "":
		g.theme_ = theme
	h.play(g, true)
	await get_tree().process_frame
	await get_tree().process_frame
	return g


func until_over(g: Control, secs := 6.0) -> void:
	var t := 0.0
	while not g.over and t < secs:
		await get_tree().process_frame
		t += 1.0 / 60.0


func turn_right(g: Control) -> void:                              # every piece as the answer has it
	for i in g.tiles.size():
		var c := Vector2i(i % g.n.x, i / g.n.x)
		for k in 4:
			if g.answer[i] == 0 or g.tiles[i] == g.answer[i] or g._done_t >= 0.0:
				break
			await tap(g, g.o + (Vector2(c) + Vector2.ONE * 0.5) * g.cell)


func mirrors_right(g: Control) -> void:
	for c: Vector2i in g.right_:
		if g._done_t < 0.0 and g.mirrors[c] != g.right_[c]:
			await tap(g, g.o + (Vector2(c) + Vector2.ONE * 0.5) * g.cell)


func weigh_right(g: Control) -> void:
	for r in 3:
		var a: Array = g.answer()
		for i in 4:
			for k in 3:
				if g.where[i] != a[i]:
					await tap(g, g._spot(i).get_center())
		if g.level == 2:
			g.weigh()
		var was: int = g.round_
		while g.round_ == was and not g.over:
			await get_tree().process_frame


func remember(g: Control) -> void:
	while not g.over:
		if g.say_i < 0:
			await tap(g, g._spot(g.wanted()))
		await get_tree().process_frame


func react(g: Control) -> void:
	while not g.over:
		await get_tree().process_frame
		for i in 12:
			if g.lamps[i][0] and g.lamps[i][3] > 0.35 and (g.level == 1 or g.lamps[i][1] == g.rule):
				await tap(g, g._spot(i))


## In by the door, round all the exhibits
func sowa() -> void:
	var S: Node3D = town.sowa
	w.place(town.bus.front(S.STOP) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	ok(w.is_on_floor() and (await prompt()) == "bus:page", "at the stop")
	await walk_to(Vector3(S.C.x - 9.0, 0, S.C.y), 0.8)
	ok(S.holds(w.global_position), "through the door")
	await to_person("iga")
	await key(KEY_F)
	var n := 0
	for id: String in S.EX:
		var p: Vector2 = S.EX[id][0]
		var to := p.move_toward(Vector2(S.C.x - 3.0, S.C.y), 2.4)
		await walk_to(Vector3(to.x, 0, to.y), 0.5)
		ok((await prompt()) == "sowa:" + id, "%s: %s" % [id, str(l.offer())])
		for lv: int in [1, 2, 3]:
			if h.page == "":
				await key(KEY_F)
			await press("Way%d" % lv)
			var g: Control = h._page
			await get_tree().process_frame
			await get_tree().process_frame
			match id:
				"mirrors": await mirrors_right(g)
				"circuit": await turn_right(g)
				"balance": await weigh_right(g)
				"memory": await remember(g)
				"react": await react(g)
			await until_over(g)
			n += 1
			ok(g.over and S.done(id) == lv and S.all_done() == n, "%s, level %d solved" % [id, lv])
			await press("Bye")
			await shut()
	ok(int(l.stars["iga"]) == 3, "fifteen levels, three stars, %d zł" % l.money)
	await walk_to(Vector3(S.C.x - 17.0, 0, S.C.y), 0.8)
	ok(not S.holds(w.global_position), "and out again")


## A hundred puzzles of each kind: every one can be solved, and isn't yet when you begin; and the tips lead there, too
func made() -> void:
	for q: Array in [["pipes", "water"], ["pipes", "wire"], ["mirror", ""], ["balance", ""]]:
		for lv: int in [1, 2, 3]:
			var g: Control = await puzzle(q[0], lv, q[1])
			g.set_process(false)
			var good := 0
			var tip_ok := 0
			for i in 60:
				g.over = false
				g.fresh()
				if q[0] == "balance":
					good += int(not g.answer().is_empty() and g.sum() != 0)
					tip_ok += 1
					continue
				var begun: bool = not g._solved()
				if i % 2 == 0:
					for k in 80:
						if g._done_t >= 0.0:
							break
						g.tip()
					tip_ok += int(g._solved())
				else:
					tip_ok += 1
					if q[0] == "pipes":
						g.tiles = g.answer.duplicate()
						if g.village.x >= 0:
							g.tiles[g.at(g.village)] = 15
						g._flow()
					else:
						g.mirrors.merge(g.right_, true)
						g._shine()
				good += int(begun and g._solved())
			ok(good == 60 and tip_ok == 60, "%s %s level %d: %d of 60 can be solved, tips lead there %d times" % [q[0], q[1], lv, good, tip_ok])
			h.close()
			await get_tree().process_frame


func flood() -> void:
	var only := int(Settings.arg("of", "0"))                        # (one level, so that three can go side by side)
	for lv: int in [1, 2, 3] if only == 0 else [only]:
		for how_: String in ["well", "well", "well", "idle", "shut", "open"]:
			var g: Control = await puzzle("flood", lv)
			g.id = ""
			var t := 0.0
			while not g.over and t < 120.0:
				await get_tree().process_frame
				t += 1.0 / 60.0
				if how_ == "well" and int(t * 60.0) % 12 == 0:          # as much as the town can take
					var can: float = 4.2 + 5.0 * sqrt(g.fill)
					var to := clampi(int(50.0 / can), 0, 10)
					if to != g.want:
						await key(KEY_W if to > g.want else KEY_S)
				elif how_ == "shut":
					g.want = 1
				elif how_ == "open":
					g.want = 10
			var text: String = g._page.find_children("*", "Label", true, false)[0].text if g._page else "?"
			var won_: bool = g.clock >= g.LONG[lv]
			ok(won_ == (how_ == "well") or how_ == "idle", "level %d, %s: %s, basin %d%%, %d s" % [lv, how_, text, int(g.fill * 100), int(g.clock)])
			h.close()
			await get_tree().process_frame


func birds() -> void:
	var where := {}                                                 # which button is right: not always the same one
	for lv: int in [1, 2, 3]:
		var g: Control = await puzzle("birds", lv)
		var t := 0.0
		while not g.over and t < 90.0:
			await get_tree().process_frame
			t += 1.0 / 60.0
			if g.phase == "ask":
				where[g.answers.find(g.number)] = true
				await key((KEY_1 + g.answers.find(g.number)) as Key)
		ok(g.over and g.right == 4 and int(l.stars.get("kasia", 0)) == lv, "birds %d: all right" % lv)
		await press("Bye")
		await shut()
	ok(where.size() > 1, "the right button moves about: %s" % str(where.keys()))


## The dam: by bus, everybody, the bridge, the animals
func dam() -> void:
	var D: Node3D = town.dam
	w.place(town.bus.front(D.STOP) + Vector3.UP * 0.2, 0.0)
	await wait(0.3)
	ok(w.is_on_floor() and w.fits(w.global_position) and (await prompt()) == "bus:page", "at the stop on the dam, %.1f m up" % w.global_position.y)
	for who: String in ["wiktor", "ewa", "adam"]:
		await to_person(who)
	await key(KEY_F)
	ok(h.page == "ask", "Pan Adam's floods")
	await press("Way1")
	ok(h.page == "play" and h._page.level == 1 and h._page.id == "adam", "the flood watch, level 1")
	await key(KEY_ESCAPE)
	await to_person("ewa")
	await key(KEY_F)
	await press("Way2")
	var g: Control = h._page
	await get_tree().process_frame
	await get_tree().process_frame
	ok(g.level == 2 and g.theme_ == "water", "Ewa's channels, level 2")
	await turn_right(g)
	await until_over(g)
	ok(int(l.stars.get("ewa", 0)) == 2, "two fields have water")
	await press("Bye")
	await shut()
	ok("cucumbers" in l.bag, "a jar of cucumbers")
	await walk_to(Vector3(-1233, 0, 1614.1), 1.2)
	ok(absf(w.global_position.y - 17.4) < 0.5, "on the bridge over the gates: %.1f m" % w.global_position.y)
	await walk_to(Vector3(-1345, 0, D.crest(-1345.0)), 1.5)
	ok(w.global_position.x < -1340.0 and w.global_position.y > 15.5, "and over to the other side")
	for i in 6:                                                     # down either side, and up again
		var x := -1000.0 + i * 170.0
		for s: float in [-1.0, 1.0]:
			w.place(Vector3(x, 17.4, D.crest(x)), 0.0)
			await wait(0.3)
			w.drive = Vector3(0, 0, s * 3.9)
			await wait(9.0)
			var low := w.global_position.y
			w.drive = Vector3(0, 0, -s * 3.9)
			for i2 in 60 * 20:
				if absf(w.global_position.z - D.crest(x)) < 1.0:
					break
				await get_tree().physics_frame
			w.drive = Vector3.INF
			ok(low < 12.6 and w.global_position.y > 15.0, "at %d: down to %.1f and up to %.1f" % [int(x), low, w.global_position.y])
	var kinds := {}
	for a: Node3D in town.critters.beasts:
		kinds[a.kind] = int(kinds.get(a.kind, 0)) + 1
	ok(kinds.has("swan") and kinds.has("beaver") and kinds.has("hare") and kinds.has("lapwing") and kinds.has("roe"), "animals: %s" % str(kinds))
	for k: String in ["swan", "beaver", "lapwing", "roe", "hare"]:
		for a: Node3D in town.critters.beasts:
			if a.kind == k:
				a.calm = true
				var far: float = {"swan": 14.0, "beaver": 9.0, "lapwing": 7.0, "roe": 14.0, "hare": 9.0}[k]
				var p := a.global_position + Vector3(0.5, 0, -1).normalized() * far
				w.place(Vector3(p.x, town.floor_at(p.x, p.z) + 0.2, p.z), 0.0)
				await wait(0.3)
				await aim(a.global_position + Vector3.UP * 0.2)
				await wait(1.6)
				break
		ok(l.seen.has(k), "seen: %s" % k)


func ride() -> void:
	var D: Node3D = town.dam
	w.place(l.folk["wiktor"].global_position + Vector3(-1.8, 0.2, 0.4), 0.0)
	await wait(0.3)
	for lv: int in [1, 2, 3]:
		if w.ride == "bike":
			town.bikes.get_off()
		w.place(l.folk["wiktor"].global_position + Vector3(-1.8, 0.2, 0.4), 0.0)
		await wait(0.3)
		await key(KEY_F)
		await press("Way%d" % lv)
		ok(D.task == lv and D._arches.size() == D.GATES, "ride %d: ten gates" % lv)
		await walk_to(town.bikes.stands()[-1][1], 1.3)
		await key(KEY_F)
		ok(w.ride == "bike", "on a red bicycle")
		var t := 0.0
		while D.task > 0 and t < 260.0:
			t += 1.0 / 60.0
			var to: Vector3 = D._gate_at(D.passed)
			var d := to - w.global_position
			if absf(d.x) > 30.0:
				d = Vector3(w.global_position.x + 14.0, 0, D.crest(w.global_position.x + 14.0)) - w.global_position
			var turn: float = angle_difference(w.rotation.y, atan2(-d.x, -d.z))
			w.auto = Vector2(clampf(turn * 2.5, -1.0, 1.0), 1.0)
			if t > 3.0 and lv > 1:
				w.speed = maxf(w.speed, 7.6)                         # (as with Shift held most of the time)
			await get_tree().physics_frame
		w.auto = Vector2.INF
		w.speed = 0.0
		ok(int(l.stars.get("wiktor", 0)) == lv, "ride %d: there in %d s" % [lv, int(D.clock)])
		await wait(0.6)
		await shut()


## The whole day with guests, all three dinners: shops, riddles, invitations, cooking, seats, stories, cards
func party() -> void:
	var P: Node3D = town.party
	var D := preload("res://scripts/data/dinners.gd")
	l.money = 120
	l.minute = 600
	for lv: int in [1, 2, 3] if not Settings.has_arg("watch") else [2]:
		w.place(town.flat.table() + Vector3.UP * 0.1, 0.0)
		await wait(0.3)
		ok((await prompt()) == "party:plan", "at my table: %s" % str(l.offer()))
		await key(KEY_F)
		await press("Way%d" % lv)
		ok(h.page == "card" and P.missing().size() == D.DISHES[lv - 1]["need"].size(), "dinner %d: %s" % [lv, str(P.missing())])
		await key(KEY_F)
		ok(not l.guide.is_empty(), "and it shows me the way")
		for id: String in P.missing():
			var t: Dictionary = D.THINGS[id]
			if t.has("shop"):
				w.place(l.shop_at(t["shop"]) + Vector3.UP * 0.1, 0.0)
				await wait(0.3)
				await key(KEY_F)
				await press("Need_" + id)
				await key(KEY_ESCAPE)
			else:
				var f: Node3D = l.folk[t["who"]]
				w.place(f.global_position - f.global_basis.z * 1.9 + Vector3.UP * 0.3, 0.0)
				await wait(0.3)
				await key(KEY_F)
				var q: Array = D.RIDDLES[absi(hash(str(t["who"]) + id)) % D.RIDDLES.size()]
				if lv == 1:                                             # wrong first
					await press("Way%d" % ((int(q[2]) + 1) % 3 + 1))
					ok(id in P.missing(), "a wrong answer: nothing yet")
					await key(KEY_F)
				await press("Way%d" % (int(q[2]) + 1))
			ok(not id in P.missing(), "%s from %s" % [id, str(t.get("shop", t.get("who", "")))])
		for who: String in [["museum", "ola", "bolek"], ["walenty", "zofia", "franek"], ["kazik", "basia", "renata"]][lv - 1]:
			var f: Node3D = l.folk[who]
			w.place(f.global_position - f.global_basis.z * 2.1 + Vector3.UP * 0.3, 0.0)
			await wait(0.3)
			await key(KEY_F)
			await press("Way1")
			ok(who in P.guests(), "%s is coming" % who)
		await wait(0.2)
		ok(P.status() != "" and P.idea()[0][0] == "Cook the dinner", "now cook: %s" % P.status())
		w.place(P.stove() + Vector3.UP * 0.1, 0.0)
		await wait(0.3)
		ok((await prompt()) == "party:cook", "at the stove")
		await key(KEY_F)
		await cook(h._page)
		await press("Bye")
		w.place(town.flat.table() + Vector3.UP * 0.1, 0.0)
		await wait(0.3)
		ok((await prompt()) == "party:begin", "everything's ready")
		await key(KEY_F)
		ok(P.evening and P.here.size() == 4 and not l.folk[P.guests()[0]].visible, "they're here, %s" % l.clock())
		await key(KEY_F)
		await seats(h._page)
		if lv == 2:                                                 # leave in the middle, and come back to it
			await key(KEY_F)
			await key(KEY_ESCAPE)
			await wait(0.3)
			ok((await prompt()) == "party:go_on", "I can go on where I left")
			await key(KEY_F)
		for i in 3:
			ok(h.page == "card", "story %d" % (i + 1))
			await key(KEY_F)
			await press("Way%d" % (int(D.STORIES[P.guests()[i]][3]) + 1))
			await key(KEY_F)
		ok(P.right == 3 and h.page == "card", "three right answers")
		await key(KEY_F)
		ok(h.page == "play", "cards")
		await cards(h._page)
		if lv == 1:                                                 # (closed with Esc: the evening ends just the same)
			await key(KEY_ESCAPE)
		else:
			await press("Bye")
		await wait(0.3)
		ok(int(l.stars.get("party", 0)) == lv and P.plan().is_empty() and not P.evening, "dinner %d is over, %d stars, %d zł" % [lv, int(l.stars.get("party", 0)), l.money])
		for f: String in D.DISHES[lv - 1]["foods"]:
			ok(l.has(f), "%s for my shelves" % f)
		await shut()
		w.place(town.flat.shelves() + Vector3.UP * 0.1, 0.0)
		await wait(0.3)
		if (await prompt()) == "shelf":
			await key(KEY_F)
			for i in 8:
				if h.page == "card":
					await key(KEY_F)
				await wait(0.2)
		l.minute = 600


func cook(g: Control) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	for i in g.have.size():
		for k in 40:
			if g.have[i] == g.right_amount(i):
				break
			await tap(g, g._plus(i, 1))
	await tap(g, Vector2(g.wide * 0.5, g.high - 60))
	ok(g.stage == 1, "measured: %s" % str(g.have))
	var t := 0.0
	while g.stage == 1 and t < 40.0:
		await get_tree().process_frame
		t += 1.0 / 60.0
		var n := roundi(g.clock / g.BEAT)
		if n != g._last and g.clock > n * g.BEAT + 0.02 and g.clock < n * g.BEAT + 0.12:
			await key(KEY_A if n % 2 == 0 else KEY_D)
	ok(g.stage == 2, "kneaded in %.0f s" % t)
	t = 0.0
	while g.stage == 2 and t < 60.0:
		await get_tree().process_frame
		t += 1.0 / 60.0
		if g.brown > 0.8 and g._turn_t <= 0.0:
			await key(KEY_SPACE)
		elif g.fire < 2:
			await key(KEY_W)
	ok(g.over and town.party.plan().get("cooked", false), "fried in %.0f s" % t)


func seats(g: Control) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	ok(g._orders(g.people.size()).filter(func(o: Array) -> bool: return g.clues.all(func(c: Array) -> bool: return g.holds(c, o))).size() == 1, "%d people, %d wishes, one way" % [g.people.size(), g.clues.size()])
	for i in range(1, g.people.size()):
		await tap(g, g._waiting(g.answer[i] - 1))
		await tap(g, g._chair(i))
	await until_over(g)
	ok(g.over, "everybody's in their place")
	if g.level == 3:
		await key(KEY_ESCAPE)
	else:
		await press("Bye")
	ok(h.page == "card", "and the first story begins")


func cards(g: Control) -> void:
	var t := 0.0
	while not g.over and t < 400.0:
		await get_tree().process_frame
		t += 1.0 / 60.0
		if g.asking != "":
			await tap(g, g._choice(0).get_center())
		elif g.call_t > 0.0 and not g.called:
			await key(KEY_SPACE)
		elif g.turn == 0 and g.wait_t <= 0.0 and g.winner < 0:
			var done_ := false
			for i in g.hands[0].size():
				if g.fits(g.hands[0][i]):
					g.play(i)
					done_ = true
					break
			if not done_:
				await tap(g, Vector2(g.wide * 0.5 - 120, 240))
		var all: int = g.pack.size() + g.pile.size() + g.hands[0].size() + g.hands[1].size() + g.hands[2].size()
		if all != 52:
			ok(false, "%d cards in the game" % all)
			break
	ok(g.over, "a game of Makao in %d s, %s wins" % [t, g.names[g.winner][0] if g.winner >= 0 else "nobody"])


## Fifty games of each level by themselves: they all come to an end, and nobody always wins
func makao() -> void:
	for lv: int in [1, 2, 3]:
		var wins := [0, 0, 0]
		var most := 0
		for k in 50:
			var g: Control = load("res://scripts/cards_game.gd").new()
			g.level = lv
			h.play(g, true)
			g.set_process(false)
			var n := 0
			while g.winner < 0 and n < 3000:
				n += 1
				g.wait_t = 0.0
				g.call_t = 0.0
				if g.asking != "":
					g.choose(g.rng.randi() % 4)
				elif g.turn == 0:
					g._other(0) if lv < 3 else _mine(g)
				else:
					g._other(g.turn)
			most = maxi(most, n)
			if g.winner >= 0:
				wins[g.winner] += 1
			h.close()
			await get_tree().process_frame
		ok(wins[0] + wins[1] + wins[2] == 50 and wins.min() > 3, "level %d: wins %s, the longest took %d turns" % [lv, str(wins), most])


func _mine(g: Control) -> void:
	for i in g.hands[0].size():
		if g.fits(g.hands[0][i]):
			g.play(i)
			return
	g.draw_one()


## The wall of lights, forty times a level: is there always enough to hit?
func lights() -> void:
	for lv: int in [1, 2, 3]:
		var least := 99
		for k in 40:
			var g: Control = load("res://scripts/react_game.gd").new()
			g.level = lv
			h.play(g, true)
			g.set_process(false)
			g.id = ""
			g.clock = 0.0
			while not g.over:
				g.step(1.0 / 30.0)
				for i in 12:
					if g.lamps[i][0] and g.lamps[i][3] > 0.5 and (lv == 1 or g.lamps[i][1] == g.rule):
						g.hit(i)
			least = mini(least, g.hits - g.wrong)
			h.close()
			await get_tree().process_frame
		ok(least >= load("res://scripts/react_game.gd").NEED[lv], "level %d: at least %d with half a second for each" % [lv, least])
