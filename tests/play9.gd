extends "res://tests/play8.gd"
## Step nine (--test=play9 --profile=t_9_x --part=facts|notes|words|dance|quiz|homes|signs|plot|aloft): the houses, their games, the history signs, the stamp book, your own plot, the balloon


## Is everything there: pictures, answers, letters, and does every stamp have a way to get it?
func facts() -> void:
	var S: Node3D = town.stars
	for id: String in S.Data.LIST:
		var q: Array = S.Data.LIST[id]
		if S.place_name(id)[1] == id and not id in ["Obora", "Park Roth"]:
			ok(false, "no such place: %s" % id)
		if q.size() != 3 or q[2].size() != 4 or not ResourceLoader.exists("res://scripts/stamp.gd") or not FileAccess.file_exists(preload("res://scripts/stamp.gd").file(id)):
			ok(false, "%s: something's missing" % id)
	for q: Array in S.Data.LIST.values().map(func(z: Array) -> Array: return [z[1], z[2]]) + S.Data.MORE:
		var a: Array = q[1].map(func(z: Array) -> String: return z[1])
		if a.size() != 4 or a.any(func(z: String) -> bool: return a.count(z) > 1 or z == ""):
			ok(false, "answers: %s" % str(a))
	var W: Array = preload("res://scripts/letters_game.gd").WORDS
	for w: Array in W:
		var hole: String = (w[1] as String).substr(w[2], w[3])
		if hole.length() != int(w[3]) or hole in w[4]:
			ok(false, "%s: the hole's wrong" % w[1])
	ok(S.Data.LIST.size() == 22 and S.all_stamps().size() == 38, "%d signs, %d stamps, %d words" % [S.Data.LIST.size(), S.all_stamps().size(), W.size()])
	ok(not S.full() and S.have() == 0, "an empty book")
	for id: String in S.Data.LIST:
		var had: Array = S.stamps()
		had.append(id)
		l.told["stamps"] = had
	for who: String in ["sky", "iga", "fryderyk", "feasts", "ruta", "alicja", "klara", "krysia", "roza", "walenty", "grzegorz", "book", "antoni"]:
		l.stars[who] = 1
	l.told["maluch"] = true
	l.told["read_book"] = true
	town.wardrobe._all()["own"] = ["hussar"]
	ok(S.full(), "and a full one: %d" % S.have())
	var m: int = l.money
	for i in 60:
		await wait(0.7)
		S._t = 0.0
		if h.page == "ask":
			break
	ok(h.page == "ask" and l.money == m + 100 and l.told.has("balloon"), "the mayor: + 100 zł, and the balloon")
	await press("Way1")
	ok(h.page == "play", "up we go")
	await key(KEY_SPACE)
	await wait(0.3)
	ok(h.page == "" and not w.frozen, "and down again")
	await key(KEY_J)
	ok(h.page == "history", "J: the stamp book")
	await press("Balloon")
	ok(h.page == "play", "and up once more, from the book")


func notes() -> void:
	for lv: int in [1, 2, 3]:
		var g: Control = await open_game("piano", lv)
		var t := 0
		var wrong := false
		while not g.over and t < 60 * 200:
			t += 1
			if g.stage == "play" and t % 12 == 0:
				if not wrong and g.part == 1:
					wrong = true
					g.press((g.line[g.at_] + 1) % 8)
				else:
					g.press(g.line[g.at_])
			g.step(1.0 / 60.0)
		ok(g.over and g.part >= g.parts() and g.hearts == 3, "piano, level %d: %d notes at the end, one mistake forgiven, %d s" % [lv, g.line.size(), t / 60])
		await shut_(g)
	var g: Control = await open_game("piano", 1)
	for t in 60 * 60:
		if g.over:
			break
		if g.stage == "play" and t % 10 == 0:
			g.press((g.line[g.at_] + 3) % 8)
		g.step(1.0 / 60.0)
	ok(g.over and g.hearts == 0 and int(l.stars["fryderyk"]) == 3, "four wrong ones and it's over; three stars from before")
	await shut_(g)


func words() -> void:
	for many: int in [6, 3]:                                       # six tips: the star waits; three are all right
		var g: Control = await open_game("letters", 1)
		var n := 0
		var guard := 0
		while not g.over and guard < 900:
			guard += 1
			if g.shown < 0:
				if n < many:
					n += 1
					g._tip()
				else:
					g.choose(g.picks.find(g.word().substr(g.list[g.at_][2], g.list[g.at_][3])))
			g.step(0.2)
		ok(g.over and int(l.stars.get("alicja", 0)) == int(many == 3), "%d tips: %d stars" % [many, int(l.stars.get("alicja", 0))])
		await shut_(g)
	for lv: int in [1, 2, 3]:
		for n in 12:
			var g: Control = await open_game("letters", lv)
			var guard := 0
			while not g.over and guard < 900:
				guard += 1
				if g.shown < 0:
					if lv < 3:
						if g.picks.size() != lv + 1 or g.picks.any(func(s: String) -> bool: return g.picks.count(s) > 1):
							ok(false, "%s: %s" % [g.word(), str(g.picks)])
						g.choose(g.picks.find(g.word().substr(g.list[g.at_][2], g.list[g.at_][3])))
					else:
						for i in g.tiles.size():
							if g.tiles[i][1] < 0 and g.tiles[i][0] == g.word()[g.put_()]:
								g.take(i)
								break
				g.step(0.2)
			if not g.over or g.right != g.list.size():
				ok(false, "letters, level %d: %d of %d" % [lv, g.right, g.list.size()])
			await shut_(g)
	ok(int(l.stars["alicja"]) == 3, "36 lessons, every word right")


## Does the dance always mean one flower, and that one?
func dance() -> void:
	for lv: int in [1, 2, 3]:
		for n in 20:
			var g: Control = await open_game("bees", lv)
			var guard := 0
			while not g.over and guard < 400:
				guard += 1
				if g.shown < 0:
					var means: Array = range(g.flowers.size()).filter(func(i: int) -> bool: return absf(wrapf(g.flowers[i][0] - (g.suns + g.lean), -PI, PI)) < 0.01 and (lv < 3 or g.flowers[i][1] == g.far))
					if means.size() != 1 or means[0] != g.target:
						ok(false, "level %d: she means %s, not %d" % [lv, str(means), g.target])
					for i in g.flowers.size():
						for j in i:
							if g.spot(i).distance_to(g.spot(j)) < 80.0:
								ok(false, "two flowers on top of each other")
					g.click(g.spot(means[0]), false)
				g.step(0.3)
			if not g.over or g.good != 5:
				ok(false, "bees, level %d: %d of 5" % [lv, g.good])
			await shut_(g)
	ok(int(l.stars["stach"]) == 3, "60 dances read")


func quiz() -> void:
	for lv: int in [1, 2, 3]:
		for n in 15:
			var g: Control = await open_game("town_quiz", lv)
			if g.list.size() != 5 or range(5).any(func(i: int) -> bool: return range(i).any(func(j: int) -> bool: return g.list[i][0][0] == g.list[j][0][0])):
				ok(false, "level %d: %d questions, or one twice" % [lv, g.list.size()])
			var guard := 0
			while not g.over and guard < 400:
				guard += 1
				if g.shown < 0:
					g.answer(g.order.find(0))
				g.step(0.3)
			if not g.over or g.right != 5:
				ok(false, "quiz, level %d: %d" % [lv, g.right])
			await shut_(g)
	var g: Control = await open_game("town_quiz", 3)
	for i in 900:
		g.step(0.2)
		if g.over:
			break
	ok(g.over and g.right == 0 and int(l.stars["teofil"]) == 3, "saying nothing loses, and it ends")
	await shut_(g)


## In through every door, to whoever lives there, and out again
func homes() -> void:
	for q: Array in [["alicja", "letters"], ["fryderyk", "piano"], ["stach", "bees"], ["teofil", "quiz"]]:
		await to_person(q[0])
		var room: String = town.rooms.inside(w.global_position + Vector3.UP * 0.5)
		ok(room.begins_with("house_") and town.rooms.name_of(room) != "" and absf(w.global_position.y - town.floor_at(w.global_position.x, w.global_position.z)) < 0.3 and not w.shut_in(), "%s, in %s" % [q[0], room])
		ok((await prompt()) == "person:" + q[0], str(l.offer()))
		await key(KEY_F)
		ok(h.page == "ask", "which one?")
		await press("Way1")
		ok(h.page == "play", q[1])
		await wait(0.4)
		h._page.tip()
		await press("Leave")
		for n: Node3D in town.houses:
			if n.kind == room:
				for id: String in n.looks:
					await _straight(n.at(n.looks[id][0].x, 0.0, n.looks[id][0].y), id, 1.2)
					ok((await prompt()) == "%s:%s" % [room, id] or (await prompt()).begins_with("person:"), str(l.offer()))
				w.place(l.folk[q[0]].global_position + Vector3(0, 0.1, 0) - l.folk[q[0]].global_basis.z * 1.6, 0.0)
				await wait(0.3)
				var o: Array = n.doorway(w.global_position.y)
				await walk_to(o[0], 0.8)
				ok(town.rooms.inside(w.global_position + Vector3.UP * 0.5) == "", "out of the door again")


## Every sign on this map can be reached and read
func signs() -> void:
	var S: Node3D = town.stars
	var n := 0
	var far := 0.0
	for id: String in S.at_:
		var p: Vector3 = S.at_[id]
		var way: Array = town.ways.route(town.start_place() if town.map == "centre" else town.bus.front(town.bus.OWN), p)
		if way.is_empty():
			ok(false, "%s: no way there" % id)
			continue
		var i := maxi(0, way.size() - 3)
		while i > 0 and not w.fits(way[i] + Vector3.UP * 0.1):
			i -= 1
		w.place(way[i] + Vector3.UP * 0.2, 0.0)
		await wait(0.2)
		await walk_to(p, 1.4)
		if (await prompt()) != "star:" + id:
			ok(false, "%s: %s at %s, the sign at %s" % [id, str(l.offer()), str(w.global_position), str(p)])
			continue
		await key(KEY_F)
		ok(h.page == "card", "%s: read, stamped" % id)
		await shut()
		n += 1
	ok(S.stamps().size() == n and n == S.at_.size() and (n > 15 or town.map == "east"), "%d signs, %d stamps" % [n, S.stamps().size()])


## A year on the plot: sow in March, water, pick, sell; and nothing in the snow
func plot() -> void:
	var G: Node3D = town.garden
	l.day = 1
	G.show_beds()
	l.money = 60
	await to_person("antoni")
	await key(KEY_F)
	ok(h._speech != null, "he says it's all asleep")
	await shut()
	w.place(G._y(G.bed_at(5)) + Vector3(0, 0.3, 1.3), 0.0)
	await wait(0.3)
	ok((await prompt()) != "garden:sow5", "nothing to sow in January: %s" % str(l.offer()))
	l.day = 5
	await walk_to(G._y(G.AT + Vector2(0, 4.6)), 0.6)
	await walk_to(G._y(G.bed_at(5) + Vector2(0, 1.2)), 0.5)
	ok((await prompt()) == "garden:sow5", "March: %s" % str(l.offer()))
	await key(KEY_F)
	ok(h.page == "seeds", "seeds (%s, %s)" % [h.page, str(l._here)])
	ok(not G.sow("pumpkin") and G.bed(5)[0] == "", "not pumpkins, it's too early")
	await press("Seed_radish")
	ok(G.bed(5)[0] == "radish" and l.money >= 59 and l.money < 70, "radishes sown (%d zł)" % l.money)
	await key(KEY_F)
	ok(G.bed(5)[1] == 0, "the can's empty")
	await walk_to(G._y(G.barrel()), 1.2)
	ok((await prompt()) == "garden:fill", "the barrel: %s" % str(l.offer()))
	await key(KEY_F)
	await wait(1.2)
	for d in 2:
		await walk_to(G._y(G.bed_at(5) + Vector2(0, 1.2)), 0.5)
		ok((await prompt()) == "garden:water5", str(l.offer()))
		await key(KEY_F)
		ok(G.bed(5)[1] == d + 1 and (await prompt()) != "garden:water5", "watered, once a day")
		if d == 0:
			l.day += 1
			G.show_beds()
	ok((await prompt()) == "garden:pick5", "ripe: %s" % str(l.offer()))
	await key(KEY_F)
	ok(G.bed(5)[0] == "" and G.crops()["radish"] == 1, "a crate of radishes")
	G.crops()["radish"] = 3
	G.crops()["carrot"] = 1
	l.today.clear()
	await to_person("bronia")
	var m: int = l.money
	var got: Array = []
	for i in 3:
		await key(KEY_F)
		await press("Way1")
		got.append(l.money - m)
		m = l.money
	ok(got[0] == 6 and got[1] < got[0] and got[2] < got[1] and G.crops()["radish"] == 0, "sold for %s zł" % str(got))
	for id: String in G.Data.LIST:                                      # each of them can be had in one year
		var days := 0
		var first := 0
		for d in range(1, 31):
			l.day = d
			if first == 0 and G.can_sow(id):
				first = d
			if first > 0 and G.growing():
				days += 1
		if days < int(G.Data.LIST[id]["days"]) + 1:
			ok(false, "%s: only %d days, needs %d" % [id, days, G.Data.LIST[id]["days"]])
		for g: float in [0.0, 0.3, 0.6, 1.0]:
			var k: RefCounted = preload("res://scripts/kit.gd").new()
			G.plant(k, id, g)
			var n := Node3D.new()
			k.put(n)
			n.free()
	G._all()["beds"][2] = ["carrot", 1, 0]
	l.day = 24
	G.show_beds()
	ok(G.bed(2)[0] == "", "dug over in November")


func aloft() -> void:
	l.told["balloon"] = true
	town.stars.fly()
	await wait(0.4)
	var g: Control = h._page
	var low := 999.0
	var seen_ := {}
	g.set_process(false)
	while g.t < g.LONG - 0.3:
		g._go(0.25)
		var p: Vector3 = g.craft.global_position
		var c := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, p + Vector3.UP * 0.5 + (g._at(minf(1.0, g.t / g.LONG + 0.02)) - g._at(g.t / g.LONG)).limit_length(6.0), 1)
		if not w.get_world_3d().direct_space_state.intersect_ray(c).is_empty() and p.y - town.height(p.x, p.z) > 4.0:
			ok(false, "into something at %s" % str(p))
			break
		if g.t > 14.0 and g.t < g.LONG - 14.0:
			low = minf(low, p.y - town.height(p.x, p.z))
		if g.said != "":
			seen_[g.said] = true
	ok(low > 40.0 and seen_.size() >= 8, "never lower than %.0f m on the way, over %d places: %s" % [low, seen_.size(), str(seen_.keys())])
	g.set_process(true)
	await wait(1.0)
	ok(h.page == "" and not w.frozen and w.cam.current, "landed by itself")


## Pictures of the pages where the words matter (a window: tests/game.pl 60 --path . --resolution 1600x900 --position 3200,2200 -- --test=play9 --part=looks) -> shots/look_w_*.jpg
func looks() -> void:
	for q: Array in [["order", 2], ["stars", 2], ["cards", 2], ["fish", 1], ["flood", 3], ["pierogi", 1], ["letters", 1]]:
		var g: Control = await open_game(q[0], q[1])
		match q[0]:
			"order": g.answer(0)
			"stars":
				while g.which != "swan":
					g._new("swan")
				for i in 3:
					g.click(g.stars[g.path[g.at_]][0], false)
			"cards":
				g.pile.append([1, 0])
				g.take = 2
			"pierogi":
				g.stage = 1
				g.now = g.need - 1
				g._shut_t = 0.1
				g.step(0.2)
			"letters":
				for i in 4:
					g._tip()
					g.step(2.0)
				g._tip()
		if q[0] != "pierogi":
			g.set_process(true)
		await wait(0.5)
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_w_%s.jpg" % q[0], 0.85)
		await shut_(g)
	for id: String in ["cook", "egg", "makao2"]:
		h.how(id, Callable(), true)
		await wait(0.6)
		get_viewport().get_texture().get_image().save_jpg("res://shots/look_w_how_%s.jpg" % id, 0.85)
		h.close()
	ok(true, "pictures in shots/")
