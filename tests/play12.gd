extends "res://tests/play10.gd"
## The monument's crane, the stained glass and the ten surprises (--test=play12 --profile=t_12_x --part=crane|glass|bridge|finds|ways, no window)

func crane() -> void:
	for lv: int in [1, 2, 3]:
		town.sights.play("crane", lv)
		await wait(0.2)
		var g: Control = h._page
		ok(not town.sights.statue.visible and g.parts.size() == [0, 6, 9, 12][lv], "level %d: %d pieces on the lawn" % [lv, g.parts.size()])
		var n := 0
		while not g.over and n < 60 * 240:
			n += 1
			if g.going == "" and g._won_t < 0.0:
				var to := 0.0
				if g.load_ < 0:
					var i := -1
					for j in g.parts.size():
						if not g.parts[j]["done"] and g.ready_for(j) and i < 0:
							i = j
					if i >= 0:
						to = float(g.parts[i]["lie"].x)
				else:
					to = g.mid(g.load_)
				var off: float = to - g.hook                                 # (a patient hand: over the place, then wait until it hangs still)
				g.hands = clampf(off * 1.2 - g.pace * 0.3, -1.0, 1.0) if absf(off) > 0.06 or absf(g.pace) > 0.1 else 0.0
				if absf(off) < 0.08 and absf(to - g.load_x()) < 0.2 and absf(g.pace) < 0.15 and absf(g.spin) < 0.3:
					await key(KEY_SPACE)
			await get_tree().process_frame
		ok(g.over and int(l.stars.get("wiola", 0)) == lv, "level %d: it's standing, after %d s, %d mistakes" % [lv, n / 60, g.LIVES[lv] - g.lives])
		await shut_cards()
		ok(town.sights.statue.visible and l.folk["wiola"].visible and w.cam.current and not w.frozen, "and I'm back on my feet beside it")
	town.sights.play("crane", 1)
	await wait(0.2)
	town.sights.play("crane", 2)                                             # once more, one after another
	await wait(0.3)
	ok(not town.sights.statue.visible and h._page.cam.current and not l.folk["wiola"].visible, "once more: an empty lawn again")
	var g: Control = h._page                                                   # the wrong piece first: it says so, and seven times is enough
	var n := 0
	while not g.over and n < 60 * 200:
		n += 1
		if g.going == "" and g._won_t > -2.0:
			if g.load_ < 0:
				for j in g.parts.size():
					if g.parts[j]["rank"] == 60:
						g.hook = float(g.parts[j]["lie"].x)
			else:
				g.hook = g.mid(g.load_)
			g.angle = 0.0
			g.spin = 0.0
			g.pace = 0.0
			await key(KEY_SPACE)
		await get_tree().process_frame
	ok(g.over and g.lives == 0, "always the arms first: Pani Wiola says no")
	h.close()
	await wait(0.2)
	ok(town.sights.statue.visible, "the monument's back")


func glass() -> void:
	for lv: int in [1, 2, 3]:
		for i in 6:
			town.sights.play("glass", lv)
			await get_tree().process_frame
			var g: Control = h._page
			var many: int = g.tray.size()
			var bad_ := 0
			for q: Array in g.tray:                                             # every piece can be seen and taken, and none's a splinter
				bad_ += int(not Rect2(690, -20, 380, 650).has_point(q[2]) or absf(g._area(g.cells[q[0]]["poly"])) < 0.006)
			while not g.tray.is_empty() and bad_ < 3:
				var before: int = g.tray.size()
				var k: int = randi() % before
				var q: Array = g.tray[k]
				g.click(q[2], false)                                             # (whichever lies on top there)
				if g.hand < 0:
					g.hand = k
				if int(g.tray[g.hand][1]) != 0:
					g.click(g.tray[g.hand][2], true)
				g.click(g.WIN.position + (g.cells[g.tray[g.hand][0]]["mid"] as Vector2) * g.WIN.size, false)
				if g.tray.size() == before:
					bad_ += 1
			for s in 40:
				g.step(0.1)
			if bad_ > 0 or not g.over:
				ok(false, "window %d.%d: %d went wrong, %d left" % [lv, i, bad_, g.tray.size()])
			if i == 0:
				ok(true, "window %d: %d pieces" % [lv, many])
			h.close()
			await get_tree().process_frame
		ok(int(l.stars.get("weronika", 0)) == lv, "level %d: six windows, all whole" % lv)
		await shut_cards()
	town.sights.play("glass", 1)
	await wait(0.2)
	var g: Control = h._page
	g.hand = 0
	var wrong: int = (int(g.tray[0][0]) + 1) % g.cells.size()
	while g.cells[wrong]["set"]:
		wrong = (wrong + 1) % g.cells.size()
	g.click(g.WIN.position + (g.cells[wrong]["mid"] as Vector2) * g.WIN.size, false)
	ok(g.fails == 1 and g.hand == 0, "the wrong place: it stays in my hand")
	h.close()


## Pan Leszek's matches: nothing at all falls, squares fold, the tip's bridge holds, and so does one of a child's own
func bridge() -> void:
	for lv: int in [1, 2, 3]:
		town.sights.play("bridge", lv)
		await wait(0.2)
		var g: Control = h._page
		var run := func() -> bool:
			await press("Go")
			var n := 0
			while g.driving >= 0.0 and not g.over and n < 60 * 20:
				n += 1
				await get_tree().process_frame
			return g.over
		ok(not await run.call() and not g.over, "level %d: nothing built, it falls" % lv)
		for x in range(1, g.n):
			g.join(Vector2i(x, 0), Vector2i(x, -1))
		for x in range(1, g.n - 1):
			g.join(Vector2i(x, -1), Vector2i(x + 1, -1))
		ok(not await run.call(), "only squares: it folds")
		g.again()
		var a: Array = g.answer()
		ok(a.size() <= g.MOST[lv], "%d matches of %d" % [a.size(), g.MOST[lv]])
		g.click(g.at(a[0][0]), false)                                          # with the mouse: two balls, and the match is there; on the match: it's gone
		g.click(g.at(a[0][1]), false)
		ok(g.sticks.size() == 1, "a match")
		g.click(g.at(a[0][0]).lerp(g.at(a[0][1]), 0.5), false)
		ok(g.sticks.is_empty(), "and off again")
		for q: Array in a.slice(0, a.size() - 1):
			g.join(q[0], q[1])
		var short: bool = await run.call()
		if not short:
			g.tip()
			ok(await run.call(), "one missing, a tip, and it holds")
		else:
			ok(true, "it holds with one missing, too")
		var strongest := 0.0
		for i in 60:
			g.weigh(g.n * i / 59.0)
			strongest = maxf(strongest, absf(g.force[g.worst()]))
		ok(strongest < g.STRONG[lv] * 0.97, "%.2f of %.2f" % [strongest, g.STRONG[lv]])
		ok(int(l.stars.get("leszek", 0)) == lv, "level %d won" % lv)
		await shut_cards()
	town.sights.play("bridge", 3)
	await wait(0.2)
	var g: Control = h._page
	for i in 30:
		g.join(Vector2i(i % 6, 0), Vector2i(i % 6 + 1, -1 if i < 6 else 1))
	ok(g.sticks.size() <= g.MOST[3] and not g.is_ball(Vector2i(2, 1)), "nothing under the road, and never more than the box holds")
	h.close()


func finds() -> void:
	var F: Node3D = town.finds
	for id: String in F.ALL:
		var p: Vector3 = F.where(id)
		var stood := false
		for i in 16:
			var q := p + Vector3(sin(TAU * i / 16.0), 0, cos(TAU * i / 16.0)) * 1.5
			q.y = town.floor_at(q.x, q.z)
			if w.fits(q) and not stood:
				w.place(q + Vector3.UP * 0.1, 0.0)
				look(p)
				stood = true
		await wait(0.4)
		l._look_round()
		ok(stood and str(l.offer()[0]) == "finds:" + id, "%s: %s" % [id, str(l.offer())])
		if id == "goal":                                                       # five kicks, at the side where the bear isn't
			var goals := 0
			for i in 10:
				var x := 1.0 if F._keeper.position.x < 0.0 else -1.0
				look(F._goal * Vector3(x, 0, 0))
				w._pitch = -0.08
				w.cam.rotation.x = -0.08
				await key(KEY_F)
				await wait(3.2)
				goals = int(l.told.get("goals", 0))
			ok(goals >= 3, "%d goals in 10" % goals)
		elif id == "mural":
			for i in 5:
				await key(KEY_F)
				await wait(2.3)
			ok(int(l.told["mural"]) == 4, "the wall's painted")
		elif id == "chalk":
			for i in 6:
				await key(KEY_F)
				await wait(2.0)
			ok(int(l.told["chalk"]) == 0, "six pictures, and the rain")
		else:
			await key(KEY_F)
			await wait(6.5 if id == "beater" else 2.0)
		if h.page != "":
			await shut_cards()
		ok(id in F.have() and w.cam.current and not w.frozen and not F._busy and absf(w.cam.rotation.z) < 0.01 and w.fits(w.global_position), "%s: found, %d of 10" % [id, F.have().size()])
	await shut_cards()
	ok(int(l.stars.get("finds", 0)) == 3, "all ten: three stars")
	var seen_ := {}
	for d in 5:                                                                # the gnome's somewhere else every day, and always somewhere you can get to
		l.day = 14 + d
		await wait(0.1)
		var p: Vector3 = F.where("gnome")
		seen_[str(p.round())] = true
		var r: Array = town.ways.route(town.start_place(), p)
		ok(r.size() > 2 and Vector2(r[-1].x - p.x, r[-1].z - p.z).length() < 3.0, "the gnome, day %d: at %.0f, %.0f" % [l.day, p.x, p.z])
	ok(seen_.size() == 5, "five different places")


func ways() -> void:
	var F: Node3D = town.finds
	for id: String in F.ALL:
		var p: Vector3 = F.where(id)
		var r: Array = town.ways.route(town.start_place(), p)
		var gap := 99.0 if r.size() < 2 else Vector2(r[-1].x - p.x, r[-1].z - p.z).length()
		ok(r.size() > 2 and gap < 3.0, "a way to %s (to within %.1f m)" % [id, gap])
	for who: String in ["wiola", "weronika", "leszek"]:
		var p: Vector3 = l.folk[who].global_position
		var r: Array = town.ways.route(town.start_place(), p)
		ok(r.size() > 2 and Vector2(r[-1].x - p.x, r[-1].z - p.z).length() < 3.0, "a way to %s" % who)
	l.told["letter"] = true
	l.loaves = 5
	l.day = 15
	var got: Array = l.ideas().map(func(q: Array) -> String: return q[0][0])
	ok(true, "What now? on day 15: %s" % str(got))
