extends "res://tests/play4.gd"
## Free days, save points, months, the map that tells more and zooms, the neighbours' wishes (--test=play16 --profile=t_play16_x --part=days|points|map|wishes|places|again, no window), with real keys and clicks

const Mem := preload("res://scripts/memories.gd")
const Wishes := preload("res://scripts/data/wishes.gd")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	w = town.walker
	l = town.life
	h = town.hud
	w.set_process_unhandled_input(true)
	if not Engine.has_meta("again"):
		Profile.data["points"] = []
		Profile.data["life"] = {"day": int(Settings.arg("day", "4")), "money": 60, "told": {"letter": true, "rules": true}}
		l._load()
	h.refresh()
	while not town.ways.ready_:
		await wait(0.1)
	await wait(0.8)
	match Settings.arg("part"):
		"days": await days()
		"points":
			if Engine.has_meta("again"):
				await again()
			else:
				await points()
				return
		"map": await map_()
		"wishes": await wishes()
		"places": await places()
	_end()


func sleep_() -> void:
	l.minute = 1290.0
	l._bed_asks()
	await wait(0.2)


func morning_() -> void:
	var t := 0.0
	while h.page == "night" and t < 8.0:
		await wait(0.2)
		t += 0.2
	if h.page == "ask":
		await key(KEY_ESCAPE)


## 20 February: free days until 20 March, one after another; then on
func days() -> void:
	var Y: GDScript = l.Year
	ok(Y.text(l.day)[0] == "Saturday, 20 February" and Y.room_for(l.day) == 27, "%s, room for %d free days" % [Y.text(l.day)[0], Y.room_for(l.day)])
	var n := 0
	for i in 40:
		await sleep_()
		if h.page != "ask":
			break
		n += 1
		await press("Way2")
		await morning_()
		if i == 0:
			ok(Y.text(l.day)[0] == "Sunday, 21 February" and l.day == 5 and Y.spare(l.day) == 1 and Y.feast(l.day) == "", "a free day: %s" % Y.text(l.day)[0])
			ok(town.season == "winter", "and still winter")
			l.save()
			ok(Profile.data["life"]["cal"] == [5, 4, 1], "it's in the save: %s" % str(Profile.data["life"]["cal"]))
			l._load()
			ok(Y.text(l.day)[0] == "Sunday, 21 February", "and comes back out of it")
	ok(n == 27, "%d free days before the 20th" % n)
	await morning_()
	ok(Y.text(l.day)[0] == "Saturday, 20 March" and Y.feast(l.day) == "marzanna", "then it goes on: %s" % Y.text(l.day)[0])
	await sleep_()                                                 # (a feast that's still waiting: are you sure? and then: which tomorrow?)
	ok(h.page == "ask", "Marzanna's still waiting: sleep anyway?")
	await press("Way2")
	await wait(0.2)
	ok(h.page == "ask", "and tomorrow?")
	await press("Way1")
	await morning_()
	ok(Y.feast(l.day) == "easter", "on to Holy Saturday")
	await sleep_()
	await press("Way2")
	await wait(0.2)
	await press("Way2")
	await morning_()
	ok(Y.text(l.day)[0] == "Sunday, 28 March", "one day fits in between: %s" % Y.text(l.day)[0])
	l.told["feast"] = {}
	await sleep_()
	await wait(0.4)
	ok(h.page == "night", "no more room: straight on")
	await morning_()
	ok(Y.feast(l.day) == "horses", "Easter Monday")
	for m in range(1, 13):                                          # every month, from here
		var d: int = l.day
		l.jump(m)
		await morning_()
		ok(l.day == d + 1 and int(Y.at(l.day)[0]) == m and Y.spare(l.day) == 0 and town.season == Y.at(l.day)[2], "month %d: %s, %s" % [m, Y.text(l.day)[0], town.season])
	ok(Mem.points().size() == Mem.AUTO, "%d save points by themselves, never more" % Mem.points().size())
	ok(preload("res://scripts/year_end.gd").how_far(l).size() == 2, "the year isn't over: %s" % str(preload("res://scripts/year_end.gd").how_far(l)))
	while Y.slot(l.day) < 29:
		l.next_day()
	ok(Y.feast(l.day) == "newyear" and Y.room_for(l.day) == 5, "New Year's Eve, five free days after it")
	l.told["year"] = "seen"
	l.next_day(true)
	ok(Y.text(l.day)[0] == "Saturday, 1 January", "New Year's Day: %s" % Y.text(l.day)[0])
	for i in 4:
		l.next_day(true)
	ok(Y.room_for(l.day) == 0, "then the parade")
	l.next_day()
	ok(Y.feast(l.day) == "parade" and Y.room_for(l.day) > 0, "6 January, and room after it")
	l.next_day()
	ok(Y.text(l.day)[0] == "Friday, 1 January" and Y.round_(l.day) == 1, "and round again")


## Save by hand, throw away, go back (the town loads again: "again" looks at the rest)
func points() -> void:
	l.home.assign(["ryebread", "milk"])
	l.save()
	await key(KEY_ESCAPE)
	ok(h.page == "menu", "the menu")
	for b: Button in h._page.find_children("*", "Button", true, false):
		if b.text in ["Kalendarz i zapisy gry", "Calendar and save points"]:
			b.pressed.emit()
			break
	await wait(0.2)
	ok(h.page == "calendar", "the calendar")
	await press("Save")
	await wait(0.2)
	ok(Mem.points().size() == 1 and h.page == "calendar", "saved")
	for i in 5:
		await press("Save")
		await wait(0.1)
	ok(Mem.points().size() == 6, "six of them")
	await press("Save")
	await wait(0.1)
	ok(Mem.points().size() == 6 and h._page.find_child("Full", true, false) != null, "and no more than six")
	var ids: Array = Mem.points().map(func(q: Dictionary) -> int: return int(q["id"]))
	for id: int in ids.slice(0, 5):
		await press("Forget%d" % id)
		await wait(0.1)
	ok(Mem.points().size() == 1, "five thrown away")
	h.close()
	l.home.append("butter")
	l.money = 99
	l.jump(6)
	await morning_()
	ok(int(l.Year.at(l.day)[0]) == 6 and l.home.size() == 3 and l.money == 99, "June, with everything I have")
	h.open("calendar")
	await wait(0.2)
	await press("Point%d" % ids[5])
	await wait(0.2)
	ok(h.page == "ask", "really go back?")
	print("     (the town loads again)")
	Engine.set_meta("again", bad)
	await press("Way1")


func again() -> void:
	bad += int(Engine.get_meta("again"))
	ok(l.home.size() == 2 and l.money == 60 and l.Year.text(l.day)[0] == "Saturday, 20 February", "back in February: %d foods, %d zł" % [l.home.size(), l.money])
	ok(Mem.points().any(func(q: Dictionary) -> bool: return q["life"].get("money", 0) == 99), "and June's kept, too")
	var fresh := Mem.turn({}, 9)                                     # a new game that begins in September
	Profile.data["life"] = fresh
	l._load()
	ok(l.Year.text(l.day)[0] == "Wednesday, 1 September" and l.money == 20 and l.day == 1, "a new game in September: %s" % l.Year.text(l.day)[0])
	Profile.data["points"] = [{"id": "x"}, 7, {"why": 3, "life": {}}, {"why": ["a", "b"], "life": {"cal": "no", "day": "seven", "photos": 5}}]          # somebody's been at the file
	ok(Mem.points().size() == 1 and Mem.pictures().is_empty(), "nonsense in the file does no harm")
	h.open("calendar")
	await wait(0.2)
	ok(h.page == "calendar", "and the page still opens")
	h.close()


func mouse(p: Vector2, b := MOUSE_BUTTON_LEFT) -> void:
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = b
		e.pressed = down
		e.position = p
		e.global_position = p
		get_viewport().push_input(e, true)
		await get_tree().process_frame


func map_() -> void:
	await key(KEY_M)
	var m: Control = h._page
	ok(h.page == "map", "M: the map")
	var worst := 0.0
	for state in 2:                                                  # nobody met and nowhere been; then everybody and everywhere
		if state == 1:
			l.told["met"] = l.People.LIST.keys()
			for q: Array in m.Places.LIST:
				l.been.append(q[1][0])
			for who: String in l.People.FRIENDS:
				l.stars[who] = 3
			for q: Array in m._pins:
				if q[6] == "new":
					q[6] = "been"
		for i in m._pins.size():
			m.choose(i)
			await get_tree().process_frame
			await get_tree().process_frame
			var q: Array = m._pins[i]
			var said: Array = m.about(q)
			worst = maxf(worst, m._box.size.y)
			if m._box.position.y < 90.0 or m._box.position.y + m._box.size.y > 892.0 or m._box.size.x > 800.0:
				ok(false, "%s doesn't fit: %s, %s" % [q[1][0], m._box.position, m._box.size])
			if str(said[0][0]) == "" or str(said[0][1]) == "" or (said[1] as Array).any(func(o: Array) -> bool: return str(o[0]) == "" or str(o[1]) == ""):
				ok(false, "%s: something's missing: %s" % [q[1][0], str(said)])
			if state == 1 and q[6] in ["been", "person"] and (said[1] as Array).is_empty():
				ok(false, "%s has nothing to tell" % q[1][0])
	ok(true, "%d pins, the tallest description %d high" % [m._pins.size(), worst])
	m.choose(-1)
	await wait(0.1)
	await mouse(m._spots[0])
	ok(m._on == 0, "a click on the Rynek")
	await mouse(Vector2(300, 300), MOUSE_BUTTON_WHEEL_UP)
	await wait(0.1)
	ok(m._big != null and m._big.step == 1, "the wheel: one map, big")
	for i in 5:
		await mouse(Vector2(300, 300), MOUSE_BUTTON_WHEEL_UP)
	ok(m._big.step == m.ZOOMS.size() - 1, "as near as it gets")
	for i in 9:
		await mouse(Vector2(300, 300), MOUSE_BUTTON_WHEEL_DOWN)
	await wait(0.1)
	ok(m._big == null, "and all four again")
	await key(KEY_EQUAL)
	await wait(0.1)
	ok(m._big != null, "the + key")
	m._big.middle = Vector2.ZERO
	m._big.zoom(2, m._big.size * 0.5)
	var hit := -1
	for i in m._pins.size():
		if m._big.at_[i] != Vector2.INF and Rect2(60, 60, 600, 600).has_point(m._big.at_[i]):
			hit = i
			break
	await mouse(m._big.at_[hit] + m._big.position)
	ok(m._on == hit, "a click on the big map: %s" % m._pins[hit][1][0])
	var apart := INF
	for i in m._big.at_.size():
		for j in range(i + 1, m._big.at_.size()):
			if m._big.at_[i] != Vector2.INF and m._big.at_[j] != Vector2.INF:
				apart = minf(apart, m._big.at_[i].distance_to(m._big.at_[j]))
	ok(apart > 26.0, "no pin on another: %.0f apart at least" % apart)
	var was: Vector2 = m._big.middle
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = Vector2(400, 300)
	m._big._gui_input(e)
	var mv := InputEventMouseMotion.new()
	mv.position = Vector2(300, 300)
	mv.relative = Vector2(-100, 0)
	m._big._gui_input(mv)
	ok(m._big.middle.x > was.x + 20.0, "drag it along")
	await key(KEY_MINUS)
	await key(KEY_MINUS)
	await key(KEY_MINUS)
	await wait(0.1)
	m.choose(-1)
	await wait(0.1)
	await press("Show_person")
	ok(m._hide.has("person"), "people left out")
	await key(KEY_M)
	ok(h.page == "", "M closes it")
	l.told["met"] = []
	l.stars.clear()
	await to_person("zofia")
	await key(KEY_F)
	await wait(0.2)
	ok("zofia" in l.told["met"], "met Pani Zofia")


## Every wish there is, from the first F to the thank-you, in its own season
func wishes() -> void:
	var part := int(Settings.arg("of", "0"))
	l.been.assign(preload("res://scripts/data/places.gd").LIST.map(func(q: Array) -> String: return q[1][0]))          # (a new place on the way would pay, too)
	var ids: Array = Wishes.LIST.keys()
	for n in ids.size():
		if n % 4 != part:
			continue
		var id: String = ids[n]
		var q: Dictionary = Wishes.LIST[id]
		var month: int = {"winter": 2, "spring": 4, "summer": 7, "autumn": 10}[q["season"]]
		l.jump(month)
		await morning_()
		var guard := 0
		while (not id in town.errands.today() or l.Year.feast(l.day) != "") and guard < 14:          # (its turn comes)
			l.next_day(true)
			guard += 1
		ok(id in town.errands.today(), "%s: its day comes after %d" % [id, guard])
		await wait(0.9)
		l.bag.clear()
		l.money = 60
		w.place(l.folk[q["who"]].global_position - l.folk[q["who"]].global_basis.z * 1.6 + Vector3.UP * 0.2, 0.0)
		await wait(0.4)
		await to_person(q["who"])
		await key(KEY_F)
		await wait(0.2)
		if h.page != "ask":
			ok(false, "%s: nobody asked (%s)" % [id, h.page])
			continue
		await press("Way1")
		await wait(0.3)
		var E: Node3D = town.errands
		ok(E.now().get("id", "") == id and not E.target().is_empty() and E.status() != "", "%s: I've said yes (%s)" % [id, E.status()])
		match str(q["do"]):
			"collect":
				ok(E.spots.size() == int(q["n"]), "%s: %d of %d lie about" % [id, E.spots.size(), q["n"]])
				var t := 0
				while not E.now().is_empty() and t < 14:
					t += 1
					var to: Array = E.target()
					await walk_to(to[1], 1.3, 40.0)
					var o: Array = l.offer()
					var k: Key = KEY_F if not o.is_empty() and str(o[0]).begins_with("errand:") else KEY_E
					await key(k)
					await wait(0.25)
			"bring":
				l.bag.append(q["food"])
				await to_person(q["who"])
				await key(KEY_F)
			"take":
				w.place(l.folk[q["to"]].global_position - l.folk[q["to"]].global_basis.z * 1.6 + Vector3.UP * 0.2, 0.0)
				await wait(0.4)
				await to_person(q["to"])
				await key(KEY_F)
		await wait(0.3)
		ok(E.now().is_empty() and id in E.done() and l.money - 60 >= int(q["pay"]) and l.money - 60 <= int(q["pay"]) + 6 and E.spots.is_empty(), "%s: done, + %d zł" % [id, l.money - 60])
		await shut()
	ok(int(l.told["helped"]) >= 6, "%d people helped" % l.told["helped"])


## Is there room for everything everywhere, on many days?
func places() -> void:
	var few := 0
	for id: String in Wishes.LIST:
		var q: Dictionary = Wishes.LIST[id]
		if q["do"] != "collect":
			continue
		var least := 99
		for s in 12:
			var p: Array = town.errands.places(q["who"], int(q["n"]), hash(id) + s, q["item"] == "snail")
			least = mini(least, p.size())
			for a: Vector3 in p:
				if town.ways.route(l.folk[q["who"]].global_position, a).is_empty():
					few += 1
		ok(least == int(q["n"]), "%s: room for %d of %d" % [id, least, q["n"]])
	ok(few == 0, "a way to every one of them")
	for month in range(1, 13):
		ok(Wishes.of(month).size() == 6, "six wishes in month %d" % month)
	for who: String in ["zofia", "kazik"]:
		ok(l.folk[who].visible, "%s is there" % who)
